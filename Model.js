// Pure logic for the dials panel: no QML, no Quickshell, so Node can test it.
// Panel.qml reads one snapshot of /proc and df per tick (SAMPLE_COMMAND) and
// hands the text here; two snapshots in a row give the rates and percentages.

const SECTION = "@@dials@@"
const SAMPLE_COMMAND = "cat /proc/stat; echo " + SECTION + "; cat /proc/meminfo; echo " + SECTION +
  "; cat /proc/diskstats; echo " + SECTION + "; cat /proc/net/dev; echo " + SECTION + "; df -B1 --output=size,used /"

// Whole physical disks only: partitions, device-mapper, loop and zram would count the same I/O twice.
const DISK_PATTERN = /^(nvme\d+n\d+|sd[a-z]+|vd[a-z]+|mmcblk\d+)$/
// Loopback and tunnels/bridges carry traffic the real interface already counts.
const SKIP_NET = /^(lo$|tailscale|docker|veth|br-|virbr|wg)/

function clampPercent(value) {
  if (!isFinite(value) || value < 0) return 0
  return value > 100 ? 100 : value
}

function parseSample(text) {
  const parts = String(text || "").split(SECTION)
  return {
    cpu: parseCpu(parts[0]),
    memory: parseMemory(parts[1]),
    disks: parseDiskStats(parts[2]),
    net: parseNet(parts[3]),
    space: parseDf(parts[4])
  }
}

// /proc/stat's first line: cpu user nice system idle iowait irq softirq steal ...
function parseCpu(text) {
  const line = String(text || "").split("\n").find((l) => /^cpu\s/.test(l))
  if (!line) return null
  const f = line.trim().split(/\s+/).slice(1, 9).map(Number)
  if (f.length < 8 || f.some((n) => !isFinite(n))) return null
  const total = f.reduce((a, b) => a + b, 0)
  const idle = f[3] + f[4]
  return { busy: total - idle, total }
}

function cpuPercent(prev, cur) {
  if (!prev || !cur) return 0
  const total = cur.total - prev.total
  if (total <= 0) return 0
  return clampPercent((cur.busy - prev.busy) / total * 100)
}

function parseMemory(text) {
  const values = {}
  for (const line of String(text || "").split("\n")) {
    const m = /^(\w+):\s+(\d+)\s*kB/.exec(line)
    if (m) values[m[1]] = Number(m[2]) * 1024
  }
  const total = values.MemTotal
  const available = values.MemAvailable
  if (!total || available === undefined) return null
  const used = total - available
  return { total, used, percent: clampPercent(used / total * 100) }
}

// /proc/diskstats: major minor name reads ... sectorsRead(6) ... writes ... sectorsWritten(10) ... ioMs(13)
function parseDiskStats(text) {
  const disks = {}
  for (const line of String(text || "").split("\n")) {
    const f = line.trim().split(/\s+/)
    if (f.length < 14 || !DISK_PATTERN.test(f[2])) continue
    disks[f[2]] = { readBytes: Number(f[5]) * 512, writeBytes: Number(f[9]) * 512, ioMs: Number(f[12]) }
  }
  return disks
}

// Busy share of the busiest disk: the time it spent doing I/O over the time that passed.
function diskBusyPercent(prev, cur, elapsedMs) {
  if (!prev || !cur || !(elapsedMs > 0)) return 0
  let busiest = 0
  for (const name in cur) {
    if (!prev[name]) continue
    busiest = Math.max(busiest, (cur[name].ioMs - prev[name].ioMs) / elapsedMs * 100)
  }
  return clampPercent(busiest)
}

function diskRates(prev, cur, elapsedMs) {
  const rates = { read: 0, write: 0 }
  if (!prev || !cur || !(elapsedMs > 0)) return rates
  for (const name in cur) {
    if (!prev[name]) continue
    rates.read += Math.max(0, cur[name].readBytes - prev[name].readBytes)
    rates.write += Math.max(0, cur[name].writeBytes - prev[name].writeBytes)
  }
  rates.read = rates.read * 1000 / elapsedMs
  rates.write = rates.write * 1000 / elapsedMs
  return rates
}

// /proc/net/dev: "  iface: rxBytes ... (8 rx fields) txBytes ..."
function parseNet(text) {
  const interfaces = {}
  for (const line of String(text || "").split("\n")) {
    const m = /^\s*([^:\s]+):\s*(.*)$/.exec(line)
    if (!m || SKIP_NET.test(m[1])) continue
    const f = m[2].trim().split(/\s+/).map(Number)
    if (f.length < 9) continue
    interfaces[m[1]] = { rx: f[0], tx: f[8] }
  }
  return interfaces
}

function netRates(prev, cur, elapsedMs) {
  const rates = { down: 0, up: 0 }
  if (!prev || !cur || !(elapsedMs > 0)) return rates
  for (const name in cur) {
    if (!prev[name]) continue
    // A counter that went backwards was reset (interface restarted): count nothing for it.
    rates.down += Math.max(0, cur[name].rx - prev[name].rx)
    rates.up += Math.max(0, cur[name].tx - prev[name].tx)
  }
  rates.down = rates.down * 1000 / elapsedMs
  rates.up = rates.up * 1000 / elapsedMs
  return rates
}

// The network dial's full scale: the smallest of 1 MB/s, 10 MB/s, 100 MB/s ... that holds the peak.
function netScale(peak) {
  let scale = 1e6
  while (scale < peak) scale *= 10
  return scale
}

function parseDf(text) {
  const line = String(text || "").trim().split("\n")[1]
  if (!line) return null
  const f = line.trim().split(/\s+/).map(Number)
  if (f.length < 2 || !(f[0] > 0) || !isFinite(f[1])) return null
  return { total: f[0], used: f[1], percent: clampPercent(f[1] / f[0] * 100) }
}

const UNITS = ["B", "KB", "MB", "GB", "TB"]

function formatBytes(bytes) {
  let value = Math.max(0, Number(bytes) || 0)
  let unit = 0
  while (value >= 1000 && unit < UNITS.length - 1) {
    value /= 1000
    unit++
  }
  const digits = unit === 0 || value >= 100 ? 0 : value >= 10 ? 1 : 2
  return value.toFixed(digits) + " " + UNITS[unit]
}

function formatRate(bytesPerSecond) {
  return formatBytes(bytesPerSecond) + "/s"
}

// Disk read/write under the dial: a bare "0 B/s" doesn't read as idle, so zero gets a decimal.
function formatDiskRate(bytesPerSecond) {
  return (Number(bytesPerSecond) || 0) > 0 ? formatRate(bytesPerSecond) : "0.0 B/s"
}

// How worried a dial should look: CPU, memory or disk this busy for a while is worth noticing.
function level(percent) {
  if (percent >= 90) return "urgent"
  if (percent >= 75) return "warning"
  return "normal"
}

// Read once when the shell starts: the processor's model and the graphics line from lspci.
const HARDWARE_COMMAND = "grep -m1 '^model name' /proc/cpuinfo; echo " + SECTION +
  "; lspci -mm 2>/dev/null | grep -E '\"(VGA compatible controller|3D controller|Display controller)\"' | head -1"

function cpuModel(cpuinfo) {
  const m = /^model name\s*:\s*(.+)$/m.exec(String(cpuinfo || ""))
  return m ? m[1].trim() : ""
}

// "AMD Ryzen 5 5500U with Radeon Graphics" -> "Ryzen 5 5500U"
function cpuName(cpuinfo) {
  return cpuModel(cpuinfo)
    .replace(/\s+with\s+.+$/i, "")
    .replace(/\s*@.*$/, "")
    .replace(/\((R|TM)\)/gi, "")
    .replace(/\s+(CPU|Processor)\b/gi, "")
    .replace(/^(AMD|Intel)\s+/i, "")
    .replace(/\s+/g, " ")
    .trim()
}

// Integrated graphics are named in the processor's model ("with Radeon Graphics");
// a card is named in the bracketed part of lspci's device field.
function gpuName(lspciLine, cpuinfo) {
  const integrated = /\swith\s+(.+Graphics)\s*$/i.exec(cpuModel(cpuinfo))
  const fields = String(lspciLine || "").match(/"[^"]*"/g)
  if (!fields || fields.length < 3) return ""
  if (integrated) return integrated[1]
  const device = fields[2].slice(1, -1)
  const bracketed = /\[([^\]]+)\]/.exec(device)
  return (bracketed ? bracketed[1] : device).trim()
}

function hardwareSubtitle(cpu, gpu) {
  return [cpu, gpu].filter((s) => s).join(" · ")
}

// Everything the panel shows, from the previous and current snapshots.
function readings(prev, cur, elapsedMs, netPeak) {
  const net = netRates(prev && prev.net, cur.net, elapsedMs)
  const peak = Math.max(netPeak || 0, net.down + net.up)
  const scale = netScale(peak)
  return {
    cpu: cpuPercent(prev && prev.cpu, cur.cpu),
    memory: cur.memory,
    diskBusy: diskBusyPercent(prev && prev.disks, cur.disks, elapsedMs),
    diskRates: diskRates(prev && prev.disks, cur.disks, elapsedMs),
    space: cur.space,
    net,
    netPeak: peak,
    netScale: scale,
    netPercent: clampPercent((net.down + net.up) / scale * 100)
  }
}

if (typeof module !== "undefined") {
  module.exports = {
    SECTION, SAMPLE_COMMAND, clampPercent, parseSample, parseCpu, cpuPercent, parseMemory,
    parseDiskStats, diskBusyPercent, diskRates, parseNet, netRates, netScale, parseDf,
    formatBytes, formatRate, formatDiskRate, level, readings,
    HARDWARE_COMMAND, cpuName, gpuName, hardwareSubtitle
  }
}
