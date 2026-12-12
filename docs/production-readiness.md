# Production readiness

Status per engineering practice in [AGENTS.md](../AGENTS.md). Last updated 2026-12-12.

| Practice | In place | Open | Owner |
|---|---|---|---|
| Source control | Git, public GitHub remote, `.gitignore`, gitleaks over full history in CI; rulesets on `main` and `develop` (PRs only, required check, no force push or deletion, no bypass) | none | Nathan |
| CI/CD | `checks.yml` (make test + gitleaks, pinned SHAs, read-only token, timeout), Dependabot for actions; first green run 2026-12-12 on PR #1 | none | Nathan / agent |
| Infrastructure | N/A, nothing hosted; tested on Omarchy 4.6.1 with Hyprland 0.57.2 (recorded in the README) | none | agent |
| Testing | Node tests on `Model.js` (including a run against the real `/proc`), text checks on `Panel.qml`, headless QML tests on `components/`, qmllint, all in `make test` | Smoke test, 2026-12-12, one monitor, on `feature/visual-tweaks` (PRs #1 and #2), Omarchy 4.6.1. Steps 1 (icon in the bar, a click opens the panel) and 4 (Escape closes, Tab moves on) checked by Nathan; the rest by the agent: step 2, step 3 (memory 3.33 of 12.4 GB vs `free` 3.34 GB, disk 261 of 478 GB matches `df`; a CPU busy loop on every core took CPU to 100%, a large file read took disk activity to 55% at 984 MB/s read), step 5 (watching the shell's children: one sample a second while open, none while closed), step 6 (disable, enable, restart: no errors or warnings from the plugin in the journal). All six steps pass. Not tested: two monitors, as no second monitor is available | Nathan / agent |
| Security | Plain-text sinks; fixed command strings only; reads `/proc` and runs `df`/`lspci`, nothing else; polling only while the panel is open, reason in AGENTS.md | none | Nathan |
| Observability | Shell journal (`journalctl --user -t omarchy-shell`) | none | n/a |
| Disaster recovery | N/A, no stored data | none | n/a |
| Marketplace listing | Not submitted, by Nathan's decision (2026-12-12) | Decide whether to list | Nathan |
| Documentation | README (install/usage/configure/update/remove, screenshot), AGENTS.md, `preview.png` rendered from made-up readings | none | Nathan |
