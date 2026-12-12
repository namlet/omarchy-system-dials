# System Dials

An Omarchy shell plugin for checking how the machine is doing at a glance. A gauge
icon in the bar opens a **System Performance** panel: the processor and graphics under
the title, then dials for CPU, memory, disk activity and network, and a bar showing
how full the disk is.

![The System Performance panel: CPU, memory, disk activity and network dials, with disk space as a bar underneath](preview.png)

> **Status: early (0.1.0).** Tested on Omarchy 4.6.1 (Hyprland 0.57.2) with one monitor.

## Install

```bash
omarchy plugin add https://github.com/namlet/omarchy-system-dials --enable
```

The icon goes in the right section of the bar. Drag it, or move it from a terminal:

```bash
omarchy bar move io.github.namlet.system-dials --section left
```

## Usage

Click the gauge icon. Escape or a click outside closes the panel; Tab moves to the
next bar panel.

- **CPU, Memory:** percent in use. Memory counts what isn't available to programs.
- **Disk activity:** how much of the time the busiest disk was busy, with read and
  write speeds underneath.
- **Network:** total speed in the middle, download and upload underneath. The arc
  fills against a scale that grows with the fastest speed seen (1, 10, 100 MB/s, and
  so on). Loopback and tunnels (Tailscale, WireGuard, Docker) are left out, since
  their traffic already passes through a real interface.
- **Disk space:** the root filesystem.

CPU, memory, disk activity and disk space turn the theme's warning color at 75% and its
urgent color at 90%. Network never does: a busy connection isn't a problem.

### Hotkey

The plugin doesn't bind a key itself. Super + Ctrl + G is free in Omarchy's defaults.
Add this to `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + CTRL + G", "System Dials", "omarchy-shell shell toggle io.github.namlet.system-dials")
```

## Configure

There are no settings yet.

## Update

```bash
omarchy plugin update io.github.namlet.system-dials
omarchy restart shell
```

## Remove

```bash
omarchy plugin remove io.github.namlet.system-dials
```

## Privacy and permissions

While the panel is open, once a second it reads `/proc/stat`, `/proc/meminfo`,
`/proc/diskstats` and `/proc/net/dev`, and runs `df` on `/`. Nothing runs while it's
closed. At shell startup it reads the processor's name from `/proc/cpuinfo` and the
graphics from `lspci`. No network access, no files written, no external dependencies,
no elevated privileges.

## Development

Requires `nodejs`, `make` and `qt6-declarative` (all in the Arch repos).

```bash
make test       # Node tests for Model.js, headless QML tests for components/, lint
make validate   # omarchy plugin validate (needs an Omarchy install)
make preview    # the panel with made-up readings; PNG=out.png saves a picture
```

The entry point can only be exercised inside the running shell. See the manual smoke
test in [AGENTS.md](AGENTS.md), which also covers branches and contribution rules.

## License

[MIT](LICENSE)
