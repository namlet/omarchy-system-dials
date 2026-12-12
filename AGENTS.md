# AGENTS.md

Guidance for anyone, human or agent, working in this repo.

**System Dials** is an Omarchy shell plugin (`io.github.namlet.system-dials`): a bar
button that opens a "System Performance" panel. Under the title it names the processor
and graphics; below that, dials for CPU, memory, disk activity and network, and a bar
for how full the disk is.

It is built to the marketplace's submission rules and Omarchy's plugin conventions
so it could be listed on [plugins.omarchy.org](https://plugins.omarchy.org), but it
is **not submitted** (Nathan's decision, 2026-12-12). It runs inside the user's desktop
shell, with no server, database or deploy, so the engineering practices below say which
parts apply.

## Principles

1. **Ask clarifying questions before building.** If a request is ambiguous, lay out
   the readings and ask. Never pick one silently.
2. **Minimum viable implementation.** If 20 lines solve it, don't write 200. No
   speculative features, no abstractions for single-use code.
3. **Touch only what was requested.** No drive-by refactors or reformatting.
4. **Define "done" before starting.** Turn the task into checks you can verify.
5. **Always tests.** No change merges without tests. Bug fixes start with a failing test.
6. **Build the practice, not the artifact.** A check allowed to fail, or a doc that
   describes nothing, is worse than none because it hides the gap. If something can't
   be done properly yet, record it as open in `docs/production-readiness.md`.
7. **Take Omarchy facts from Omarchy**: the installed source under
   `/usr/share/omarchy/shell/` and the upstream docs, never from memory. The shell's
   APIs change between releases.

Features and scope are decided case by case with Nathan. Don't build speculatively.
New dependencies, new plugin kinds or new top-level directories need his OK first.

## Layout

| Path | What |
|------|------|
| `manifest.json` | Plugin manifest at the repo root. `id` is permanent once published. |
| `Panel.qml` | Entry point: thin shell adapter (bar button, `KeyboardPanel`, the sampling `Process` and `Timer`). Sizes itself from its button (`implicitWidth/Height`), or the bar gives it no room. No logic worth testing lives here. |
| `Model.js` | All logic as pure functions: parsing `/proc` and `df`, rates and percentages, the network scale, warning levels, hardware names. Ends in the guarded `module.exports` block so both QML and Node load it. |
| `components/` | Drawing in plain QtQuick, no `qs.*` or Quickshell imports, so it loads headless: `PanelHeader`, `DialsView`, `Gauge`, `FillBar`. Text arrives translated. |
| `tools/preview.qml` | The panel with made-up readings: `make preview` (or `PNG=out.png`). Makes `preview.png`. |
| `i18n/*.json` | Flat string catalogs, one per Omarchy language code. `en.json` is the fallback. |
| `tests/*.test.js` | `node --test` unit tests for `Model.js`, one run against this machine's real `/proc`, and text checks on `Panel.qml`, which can't load outside the shell. |
| `tests/tst_*.qml` | Headless `qmltestrunner` tests for `components/`. |
| `README.md`, `LICENSE` | Required at the root by the marketplace. |
| `preview.png` | Screenshot for the README (and a future listing), rendered by `make preview` from made-up readings. |

No symlinks anywhere in the tree: `omarchy plugin validate` rejects them.

## Omarchy plugin rules

From the shell docs and the marketplace's SUBMISSION.md and SECURITY.md:

- **Untrusted text.** The only outside text is the processor and graphics names from
  `/proc/cpuinfo` and `lspci`. Every `Text` sets `textFormat: Text.PlainText`
  (`tst_PanelHeader` checks markup stays text). No value reaches a command line:
  both commands are fixed strings in `Model.js`.
- **Polling, with a reason.** CPU load, memory, disk and network have no change events,
  and a rate needs two readings a known time apart. So while the panel is **open**,
  a 1-second `Timer` starts one short `Process` (`Model.SAMPLE_COMMAND`: `cat` of four
  `/proc` files and `df` of `/`). It never overlaps itself, and nothing runs while the
  panel is closed. The hardware names are read once, by one `Process` at startup.
- **Theme and motion.** Colors from `bar.*` or `Commons.Color` (always through the
  `qs.Commons as Commons` alias, since Qt 6.12's own `Color` can shadow it), sizes from
  `Style.*`, durations through `Style.duration()`. Use the `qs.Ui` kit
  (`BarIconButton`, `KeyboardPanel`, `PanelKeyCatcher`) rather than our own surfaces.
- **Translations.** Every user-facing string goes through `strings.t()`, read inside a
  binding, with whole sentences and `%1` placeholders.
- **Never** start a second Quickshell process, overwrite user config without explicit
  consent, use `sudo`/`pkexec`, pipe downloads into a shell, or ship binaries.
- **Glyphs.** Write Nerd Font glyphs as `"\u{F029A}"` escapes, not raw characters.

## Branches and commits

`main` ← `develop` ← `feature/*`. Branch off `develop` and open a pull request back
into it. GitHub enforces this with two rulesets, "Protect develop" and "Protect main":
pull requests only, the `make test (Arch Linux)` check passing, no force pushes or
deletion, and no bypass, admins included. Releases merge `develop` into `main` and are
tagged there (`v0.1.0`), with `manifest.json`'s `version` bumped in the same PR.
Commits are small, lowercase imperative, no prefixes. No secrets in the repo, ever.

## Engineering practices

- **Source control.** Git, `.gitignore`, PRs only on `main` and `develop` (rulesets),
  gitleaks over the full history in CI.
- **CI/CD.** `.github/workflows/checks.yml` runs `make test` and gitleaks on every push
  and PR, in an Arch container so Qt and Node match what users get. Actions pinned to
  commit SHAs, `permissions: contents: read`, a job timeout. Dependabot keeps the pins
  current. Delivery is the git repo itself, so a release is a tag on `main`.
- **Infrastructure.** Not applicable: nothing is hosted. The runtime is the Omarchy
  shell; the README records the Omarchy version tested.
- **Testing.** Logic in `Model.js` with Node tests, drawing in `components/` with
  headless `qmltestrunner` tests, both in CI. `Panel.qml` gets the **manual smoke test**
  below before every release.
- **Security.** The rules above. No network access, no files written, no elevated
  privileges, no dependencies beyond what Omarchy ships (`df`, `lspci`).
- **Observability.** The shell logs to the journal: `journalctl --user -t omarchy-shell`.
- **Disaster recovery.** Not applicable: the plugin stores no data.
- **Documentation.** README has Install, Usage, Configure, Update and Remove sections,
  plus Development. Docs change in the same PR as the code.

`docs/production-readiness.md` records, per practice, what is in place and what is open.

## Manual smoke test

Run against the live shell before every release, and after any change to `Panel.qml`.
With the checkout linked in and enabled
(`ln -s "$PWD" ~/.config/omarchy/plugins/io.github.namlet.system-dials`,
`omarchy plugin enable io.github.namlet.system-dials`). The shell doesn't watch files
behind the link, so run `omarchy restart shell` after every edit:

1. The gauge icon sits inside the bar, not above it, and a click opens the panel.
2. The header shows the gauge, "System Performance", and this machine's processor
   and graphics.
3. Within two seconds the dials show live values; running `stress` or a download moves
   CPU and network; memory and disk space match `free -h` and `df -h /`.
4. Escape closes the panel, Tab moves to the next bar panel.
5. With the panel closed, no `sh -c cat /proc/stat ...` processes appear (`pgrep -af proc/stat`).
6. Disable, re-enable, `omarchy restart shell`: no errors in `journalctl --user -t omarchy-shell`.

## On every change

Tests added or updated and passing (`make test`), `make validate` clean, no secrets in
the diff, README and this file updated in the same PR, and the status file updated if
a gap opened or closed.
