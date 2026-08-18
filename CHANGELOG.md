# Changelog

## 1.0.2

- Added explicit subagent states: `DONE`, `BLOCKED`, `NEEDS_PARENT`, and `OUT_OF_SCOPE`.
- Added same-thread steering for resolvable blockers and parent-owned decisions.
- Standardized visible titles as `[FE-RECON] Frontend Recon · <scope>`, `[BE-RECON] Backend Recon · <scope>`, `[FE-IMPL] Frontend Implementation · <scope>`, and `[BE-IMPL] Backend Implementation · <scope>`.
- Prevented short visible labels such as `Fe recon` and `Be recon` where Codex accepts a task title.
- Documented that subagents normally work autonomously and return at completion or an escalation boundary.
- Expanded routing tests and dispatch documentation for naming, status handling, and scope escalation.

## 1.0.1

- Added user-visible dispatch cards before subagent execution.
- Added return-status cards after delegated tasks finish.
- Added standardized `[FE-RECON]`, `[BE-RECON]`, `[FE-IMPL]`, and `[BE-IMPL]` task labels.
- Added concise, detailed, task-packet, and quiet visibility modes.
- Added configured-profile identity headers to subagent returns.
- Added dispatch visibility documentation and test cases.

## 1.0.0

- Initial public release of **Larkzee Forge**.
- Sol-led routing for direct work, read-only reconnaissance, frontend implementation, and backend implementation.
- Terra High reconnaissance profiles and Luna Max implementation profiles.
- Diff review, validation, uncommitted-change protection, backups, update, uninstall, and legacy migration support.
