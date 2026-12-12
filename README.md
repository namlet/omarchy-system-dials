# System Dials

Omarchy bar icon that opens a "System Performance" panel: the processor and graphics underneath the title, then CPU, memory, disk activity and network dials, and a bar showing how full the disk is.

- **CPU, Memory, Disk activity:** percent. They turn the theme's warning color at 75% and urgent at 90%.
- **Disk activity:** how much of the time the busiest disk was busy, with read and write rates.
- **Network:** total rate in the middle, down and up underneath. The arc fills against a scale that grows with the fastest rate seen (1, 10, 100 MB/s...). Loopback and tunnels (Tailscale, Docker) are left out so traffic isn't counted twice.
- **Disk space:** the root filesystem, from `df`.

Readings are taken once a second, and only while the panel is open.

## Development

    make test                     # node + headless QML tests + lint
    make preview PNG=out.png      # render the panel with made-up readings
    omarchy plugin validate .

## Install

The repo lives in `~/Projects/omarchy-system-dials`, linked into the shell's plugins folder:

    ln -s ~/Projects/omarchy-system-dials ~/.config/omarchy/plugins/namlet.dials
    omarchy plugin enable namlet.dials

The shell doesn't watch files behind the link, so run `omarchy restart shell` after editing.
