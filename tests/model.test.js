const { test } = require("node:test")
const assert = require("node:assert/strict")
const { execFileSync } = require("node:child_process")
const Model = require("../Model.js")

const STAT = (user, idle) => `cpu  ${user} 0 0 ${idle} 0 0 0 0 0 0\ncpu0 1 2 3 4 5 6 7 8 0 0\n`

test("cpu percent is the busy share of the time between two samples", () => {
  const a = Model.parseCpu(STAT(100, 900))
  const b = Model.parseCpu(STAT(175, 925))
  assert.equal(Model.cpuPercent(a, b), 75)
})

test("cpu percent is 0 without a previous sample or when time did not move", () => {
  const a = Model.parseCpu(STAT(100, 900))
  assert.equal(Model.cpuPercent(null, a), 0)
  assert.equal(Model.cpuPercent(a, a), 0)
  assert.equal(Model.parseCpu("garbage"), null)
})

test("memory used is total minus available", () => {
  const m = Model.parseMemory("MemTotal:       1000 kB\nMemFree:         100 kB\nMemAvailable:    250 kB\n")
  assert.equal(m.total, 1000 * 1024)
  assert.equal(m.used, 750 * 1024)
  assert.equal(m.percent, 75)
  assert.equal(Model.parseMemory("MemTotal: 1000 kB\n"), null)
})

const DISKSTATS = (ioMs, sectors) => [
  ` 259       0 nvme0n1 10 0 ${sectors} 0 10 0 ${sectors} 0 0 ${ioMs} 0 0 0 0 0 0 0`,
  ` 259       1 nvme0n1p1 10 0 999 0 10 0 999 0 0 999 0 0 0 0 0 0 0`,
  ` 254       0 dm-0 10 0 999 0 10 0 999 0 0 999 0 0 0 0 0 0 0`,
  ` 252       0 zram0 10 0 999 0 10 0 999 0 0 999 0 0 0 0 0 0 0`
].join("\n")

test("disk activity counts whole disks only, as busy time over elapsed time", () => {
  const a = Model.parseDiskStats(DISKSTATS(1000, 0))
  const b = Model.parseDiskStats(DISKSTATS(1400, 2000))
  assert.deepEqual(Object.keys(b), ["nvme0n1"])
  assert.equal(Model.diskBusyPercent(a, b, 1000), 40)
  assert.deepEqual(Model.diskRates(a, b, 1000), { read: 2000 * 512, write: 2000 * 512 })
})

test("disk activity never passes 100 and needs elapsed time", () => {
  const a = Model.parseDiskStats(DISKSTATS(0, 0))
  const b = Model.parseDiskStats(DISKSTATS(5000, 0))
  assert.equal(Model.diskBusyPercent(a, b, 1000), 100)
  assert.equal(Model.diskBusyPercent(a, b, 0), 0)
})

const NETDEV = (rx, tx) => [
  "Inter-|   Receive                                                |  Transmit",
  " face |bytes    packets errs drop fifo frame compressed multicast|bytes    packets errs drop fifo colls carrier compressed",
  `    lo: 5000 1 0 0 0 0 0 0 5000 1 0 0 0 0 0 0`,
  `wlp4s0: ${rx} 1 0 0 0 0 0 0 ${tx} 1 0 0 0 0 0 0`,
  `tailscale0: ${rx} 1 0 0 0 0 0 0 ${tx} 1 0 0 0 0 0 0`
].join("\n")

test("network rates leave out loopback and tunnels that double count", () => {
  const a = Model.parseNet(NETDEV(1000, 100))
  const b = Model.parseNet(NETDEV(3000, 600))
  assert.deepEqual(Object.keys(b), ["wlp4s0"])
  assert.deepEqual(Model.netRates(a, b, 2000), { down: 1000, up: 250 })
})

test("a network counter that went backwards counts as no traffic", () => {
  const a = Model.parseNet(NETDEV(9000, 9000))
  const b = Model.parseNet(NETDEV(10, 10))
  assert.deepEqual(Model.netRates(a, b, 1000), { down: 0, up: 0 })
})

test("network scale is the smallest power-of-ten MB/s that holds the peak", () => {
  assert.equal(Model.netScale(0), 1e6)
  assert.equal(Model.netScale(1e6), 1e6)
  assert.equal(Model.netScale(1.5e6), 1e7)
  assert.equal(Model.netScale(42e6), 1e8)
})

test("disk space comes from df's size and used columns", () => {
  const s = Model.parseDf("   1B-blocks         Used\n1000 250\n")
  assert.deepEqual(s, { total: 1000, used: 250, percent: 25 })
  assert.equal(Model.parseDf(""), null)
})

test("bytes are shown in decimal units with sensible precision", () => {
  assert.equal(Model.formatBytes(0), "0 B")
  assert.equal(Model.formatBytes(1234), "1.23 KB")
  assert.equal(Model.formatBytes(45.6e6), "45.6 MB")
  assert.equal(Model.formatBytes(214658818048), "215 GB")
  assert.equal(Model.formatRate(2.5e6), "2.50 MB/s")
})

test("dials turn warning at 75% and urgent at 90%", () => {
  assert.equal(Model.level(74.9), "normal")
  assert.equal(Model.level(75), "warning")
  assert.equal(Model.level(90), "urgent")
})

test("readings keep the network peak so the scale does not jump back down", () => {
  const cur = Model.parseSample([STAT(1, 1), "", "", NETDEV(0, 0), ""].join(Model.SECTION))
  const r = Model.readings(null, cur, 1000, 50e6)
  assert.equal(r.netPeak, 50e6)
  assert.equal(r.netScale, 1e8)
  assert.equal(r.netPercent, 0)
})

test("the real sample command parses on this machine", () => {
  const run = () => Model.parseSample(execFileSync("sh", ["-c", Model.SAMPLE_COMMAND], { encoding: "utf8" }))
  const a = run()
  const b = run()
  assert.ok(a.cpu && a.cpu.total > 0, "cpu")
  assert.ok(a.memory && a.memory.percent > 0 && a.memory.percent <= 100, "memory")
  assert.ok(Object.keys(a.disks).length > 0, "at least one whole disk")
  assert.ok(Object.keys(a.net).length > 0, "at least one network interface")
  assert.ok(a.space && a.space.percent > 0 && a.space.percent <= 100, "disk space")
  const r = Model.readings(a, b, 1000, 0)
  for (const key of ["cpu", "diskBusy", "netPercent"]) assert.ok(r[key] >= 0 && r[key] <= 100, key)
})
