# Changelog

## 1.0.3

- Added a lightweight, language-agnostic risk gate without adding new agents or a mechanical risk score.
- Kept the four-agent architecture: Terra High for broad read-only reconnaissance and Luna Max for bounded frontend/backend implementation.
- Added authoritative target-environment validation rules for compiler, runtime, platform, integration, migration, and E2E checks.
- Added an independent-validation rule so implementation and validators cannot confirm the same unverified external-contract assumption.
- Added optional risk examples for Java, .NET/C#, Python, JavaScript/TypeScript, SAP/ABAP, SQL, and database migrations without creating language-specific routing.
- Added a built-in, read-only Post-run Assessment trigger and a reusable review prompt for evaluating Luna, Terra, Sol, errors, root causes, validation, and routing efficiency.
- Added elevated-risk information to detailed dispatch while preserving the concise default flow.
- Expanded routing tests for risk handling, target validation, evidence quality, and post-run reviews.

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
