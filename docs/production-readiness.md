# Production readiness

Status per engineering practice in [AGENTS.md](../AGENTS.md). Last updated 2026-12-12.

| Practice | In place | Open | Owner |
|---|---|---|---|
| Source control | Git, public GitHub remote, `.gitignore`, gitleaks over full history in CI; rulesets on `main` and `develop` (PRs only, required check, no force push or deletion, no bypass) | none | Nathan |
| CI/CD | `checks.yml` (make test + gitleaks, pinned SHAs, read-only token, timeout), Dependabot for actions; first green run 2026-12-12 on PR #1 | none | Nathan / agent |
| Infrastructure | N/A, nothing hosted; tested on Omarchy 4.6.1 with Hyprland 0.57.2 (recorded in the README) | none | agent |
| Testing | Node tests on `Model.js` (including a run against the real `/proc`), text checks on `Panel.qml`, headless QML tests on `components/`, qmllint, all in `make test` | Smoke test, 2026-12-12, one monitor, seen by the agent under the `io.github.namlet.system-dials` id: step 1 (after the sizing fix), step 2, step 3's live values (CPU 2%, memory 25%, network 491 KB/s, disk 55%) and step 5 (no sampling while closed). Not yet run: step 3 under load, step 4, step 6, and anything on two monitors | Nathan / agent |
| Security | Plain-text sinks; fixed command strings only; reads `/proc` and runs `df`/`lspci`, nothing else; polling only while the panel is open, reason in AGENTS.md | none | Nathan |
| Observability | Shell journal (`journalctl --user -t omarchy-shell`) | none | n/a |
| Disaster recovery | N/A, no stored data | none | n/a |
| Marketplace listing | Not submitted, by Nathan's decision (2026-12-12) | Decide whether to list | Nathan |
| Documentation | README (install/usage/configure/update/remove, screenshot), AGENTS.md, `preview.png` rendered from made-up readings | none | Nathan |
