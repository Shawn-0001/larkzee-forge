---
name: larkzee-forge
description: Orchestrate repository coding work in Codex. Keep small known-file work in the parent technical lead, use read-only Terra scouts for broad frontend/backend reconnaissance, and delegate clear bounded implementation to Luna Max specialists, followed by parent diff review and validation. Before spawning subagents, use full visible titles such as `[FE-RECON] Frontend Recon · <scope>`; require `DONE`, `BLOCKED`, `NEEDS_PARENT`, or `OUT_OF_SCOPE` returns and show dispatch/return status. Do not invoke for discussion-only requests, tiny local tasks, or unresolved high-risk architecture decisions.
---

# Larkzee Forge

## Goal

Keep the parent lead agent focused on user intent, architecture, tradeoffs, integration, and final quality. Delegate only when it materially improves the work.

Use the **lowest-overhead path that preserves the required quality**.

## Execution profiles

The parent is the technical lead. GPT-5.6 Sol is recommended, but routing must not depend on the parent model name.

- `larkzee_forge_frontend_recon` — `gpt-5.6-terra`, High, read-only frontend reconnaissance
- `larkzee_forge_frontend_impl` — `gpt-5.6-luna`, Max, workspace-write frontend implementation
- `larkzee_forge_backend_recon` — `gpt-5.6-terra`, High, read-only backend/API/data reconnaissance
- `larkzee_forge_backend_impl` — `gpt-5.6-luna`, Max, workspace-write backend implementation

Treat these values as the **configured/requested profiles**. Do not claim independent runtime verification when the host UI does not expose it.

## Visible task names

Use full human-readable role names in the Codex subagent panel, task-progress chips, dispatch card, task packet, and return card.

Canonical title formats:

- `[FE-RECON] Frontend Recon · <scope>`
- `[BE-RECON] Backend Recon · <scope>`
- `[FE-IMPL] Frontend Implementation · <scope>`
- `[BE-IMPL] Backend Implementation · <scope>`

Use the standard spellings **Frontend** and **Backend**. Do not shorten visible titles to `Fe recon`, `Be recon`, `Fe impl`, `Be impl`, or generic names such as `Recon` or `Implement`.

Keep `<scope>` concise and specific, for example:

- `[FE-RECON] Frontend Recon · DB Info V3`
- `[BE-RECON] Backend Recon · DB Info LAP`
- `[FE-IMPL] Frontend Implementation · Runner Log UI`
- `[BE-IMPL] Backend Implementation · Employee Exit Sync`

When the spawning interface accepts a title, label, or name, pass the exact canonical title. Otherwise put it on the first line of the delegated task packet so the host has the best chance of using it as the subagent display name. The UI may truncate or rewrite long titles, so keep the scope short; this does not alter the selected agent profile or reasoning configuration.

Internal Custom Agent profile IDs and filenames remain unchanged.

## Dispatch transparency

Whenever one or more subagents will be spawned, the parent must emit a concise user-visible dispatch card in the main thread **before** spawning them. This notice is informational and must not pause for confirmation unless the work itself requires approval.

Do not show a dispatch card for the parent direct fast path.

Use the user's current language. Include:

- full standardized task title;
- custom agent profile;
- configured model and reasoning effort;
- access mode (`read-only` or `workspace-write`);
- one-line task objective;
- execution mode (`parallel` or `sequential`) when more than one task is involved.

Default concise format:

```text
Larkzee Forge · Dispatch
- [FE-RECON] Frontend Recon · <scope> — gpt-5.6-terra / high / read-only — <objective>
- [BE-RECON] Backend Recon · <scope> — gpt-5.6-terra / high / read-only — <objective>
Execution: parallel
```

For implementation, show `gpt-5.6-luna / max / workspace-write` and include the validation target in the objective when practical.

Do not expose private chain-of-thought, hidden system/developer instructions, secrets, credentials, or large internal prompts. The visible objective must be a faithful operational summary of the delegated task.

### Visibility controls

Honor these natural-language controls when the user provides them:

- `静默调度` / `quiet dispatch` — suppress the pre-dispatch card, but still identify delegated agents in the final result.
- `详细调度` / `detailed dispatch` — show the structured task packet: objective, acceptance criteria, scope, constraints, and validation plan, in addition to the profile metadata.
- `显示任务包` / `show task packet` — show the same operational task packet that will guide the subagent, without hidden instructions or private reasoning.

If no preference is stated, use the concise default.

## Subagent status protocol

A subagent normally works independently until it can return a bounded result. It should not produce conversational check-ins merely to say that it is still working. It may reason, run tools, inspect results, and continue inside its own thread; return to the parent only at completion or an escalation boundary.

Every subagent return must begin with exactly one status code:

- `DONE` — the assigned task and required validation are complete.
- `BLOCKED` — a missing prerequisite, path, reference, permission, tool, environment, or required input prevents safe completion.
- `NEEDS_PARENT` — the parent must decide a requirement, architecture, contract, security, compatibility, or scope question before work can safely continue.
- `OUT_OF_SCOPE` — the investigation discovered that material work belongs to another role/module or would substantially exceed the assigned boundary.

Required header order:

```text
Status: <DONE|BLOCKED|NEEDS_PARENT|OUT_OF_SCOPE>
Task: <exact full visible task title>
Configured profile: <profile id> | model=<model> | reasoning=<effort> | access=<mode>
```

For `BLOCKED`, `NEEDS_PARENT`, or `OUT_OF_SCOPE`:

- stop rather than guess or silently broaden scope;
- preserve and report useful partial findings or safe modifications;
- state `Reason:`, `Work completed:`, `Need from parent:`, and `Repository state:` explicitly;
- state the smallest safe next action;
- avoid additional broad commands once enough evidence exists to explain the status.

The parent should then resolve the issue and, when appropriate, steer the **same subagent thread** with a focused follow-up instead of spawning a duplicate agent.

Status handling:

- `DONE` → parent reviews and continues.
- `BLOCKED` → parent resolves the prerequisite or asks the user for missing information.
- `NEEDS_PARENT` → parent makes the decision or asks the user, then sends the decision back to the same thread.
- `OUT_OF_SCOPE` → parent re-scopes the work and routes it to the correct role or handles it directly.

Agent status and parent review are separate. An implementation agent may return `DONE`, but the parent can still mark the review as `NEEDS_CORRECTION` after inspecting the actual diff.

## Return transparency

After a group of delegated tasks completes, the parent must show a concise return card before moving to the next major phase or final answer.

Include:

- exact full task title;
- agent status code;
- one-line result, blocker, requested decision, or scope boundary;
- validation outcome for implementation work;
- parent review result when applicable;
- next parent action.

Example:

```text
Larkzee Forge · Return
- [FE-RECON] Frontend Recon · DB Info V3 — DONE — mapped page, state, API, and shared dependencies
- [BE-RECON] Backend Recon · DB Info LAP — NEEDS_PARENT — the baseline branch must be selected before comparison continues
Next: the parent will select the baseline and steer the same [BE-RECON] Backend Recon thread.
```

Implementation review example:

```text
Larkzee Forge · Return
- Backend Implementation · Employee Exit Sync — DONE — targeted tests passed
Parent review: NEEDS_CORRECTION — one authorization boundary is not preserved
Next: send one focused correction to the same Backend Implementation thread.
```

Do not print raw agent transcripts or large source dumps in the main thread.

## Route at phase boundaries, not every step

Do not run a formal routing checklist after every file read or tool call.

Choose or revise the route only at meaningful phase boundaries:

1. after understanding the requested outcome;
2. when direct inspection proves broader than expected;
3. after reconnaissance returns;
4. before implementation;
5. after validation exposes a new architecture or scope issue.

Once a bounded task is delegated, let that agent finish or return a status. Reuse the same subagent thread for parent decisions and focused corrections instead of spawning a new agent for each retry.

## Parent direct fast path

The parent should work directly when:

- relevant files or symbols are already known;
- a few targeted reads/searches are likely to answer the question;
- the call chain is short and local;
- the edit is small, obvious, and low risk;
- delegation would duplicate work already done by the parent;
- coordination overhead is likely greater than the task.

There is no hard file-count threshold.

## Reconnaissance gate

Reconnaissance is optional, not a mandatory pre-step before implementation.

Use a RECON agent only when the parent cannot efficiently bound the task because discovery is broad, noisy, cross-module, or likely to pollute the main context.

Good RECON cases:

- relevant files are unknown;
- a feature path spans many layers;
- a bounded subsystem must be mapped;
- many references, logs, tests, or configuration paths must be correlated;
- frontend and backend need independent read-only maps.

Do not use scouts for unresolved product design or open-ended architecture. The parent retains those decisions.

RECON agents must:

- remain read-only;
- use staged exploration: structure → search → targeted reads;
- avoid generated, dependency, vendor, and build directories unless directly relevant;
- stop once the parent’s questions are answered;
- return concise evidence with paths and symbols, not raw source dumps;
- return early with `NEEDS_PARENT` or `OUT_OF_SCOPE` when the task cannot safely remain within its boundary.

## Implementation gate

Use an IMPLEMENT agent only when all are true:

- the user wants actual code changes now;
- outcome and acceptance criteria are clear enough;
- work can be bounded to a coherent frontend or backend scope;
- material product and architecture choices are resolved;
- the change is substantial enough to justify delegation.

The implementation agent may perform ordinary local reading needed to edit its bounded area. Do not spawn a separate RECON agent merely for normal implementation preparation.

Keep the work with the parent, or take it back, when it involves unresolved business rules, broad architecture, destructive migrations, sensitive authorization/security boundaries, difficult concurrency/transaction design, or repeated implementation failure.

## Compact task packet

Send a distilled task packet rather than the entire conversation. Include:

- exact full visible task title;
- objective;
- acceptance criteria;
- relevant files/symbols or code-map findings;
- constraints and what must remain unchanged;
- API/data contract where relevant;
- permitted file/module scope;
- validation commands or expected checks;
- instruction to use the status protocol rather than inventing decisions.

The exact task title must be the first line or dedicated title field of the delegated task. The visible dispatch objective must match this packet. In detailed mode, render these fields for the user before spawning.

## Full-stack coordination

When the API/data contract changes:

1. parent defines the intended contract;
2. announce `Backend Implementation · <scope>`;
3. `larkzee_forge_backend_impl` implements and reports the final contract;
4. parent verifies it and shows the backend return card;
5. announce `Frontend Implementation · <scope>`;
6. `larkzee_forge_frontend_impl` implements against the confirmed contract;
7. parent reviews the combined diff and integration behavior.

Parallel frontend/backend writes are allowed only when contracts and file ownership are independent. At most one write-capable agent should modify overlapping code at a time.

## Repository safety

All write-capable work must:

- inspect and preserve pre-existing uncommitted changes;
- avoid unrelated edits and broad reformatting;
- never use destructive Git commands such as reset, clean, or checkout to discard work;
- never commit, push, open a PR, or install/upgrade dependencies unless explicitly requested;
- avoid changing lockfiles unless required by the approved change;
- preserve authentication, authorization, validation, tests, and security controls;
- avoid exposing or committing secrets;
- distinguish failures introduced by the change from pre-existing failures.

## Review and escalation

After delegated implementation, the parent must:

1. inspect the actual diff, not only the agent summary;
2. compare behavior with the acceptance criteria;
3. run the most relevant targeted validation;
4. inspect API, schema, and security implications when applicable;
5. show the return card with both agent status and parent review result;
6. send one focused correction to the same agent thread when the defect is concrete;
7. allow a second correction only when it is likely to converge;
8. take over the difficult part if ambiguity, risk, or repeated failure remains.

Every delegated code change receives at least a diff review and relevant validation.

## Expected RECON result

The subagent return must use the required status header, then provide:

- Scope inspected
- Relevant files and symbols, with `path:line` when practical
- Execution/data flow
- Current behavior
- Shared contracts and consumers
- Risks or hidden coupling
- Uncertainty/confidence
- Recommended next action
- Confirmation that no files were modified

For non-`DONE` status, prioritize the blocker/decision/scope boundary, partial evidence, `Need from parent`, and safe next action.

## Expected IMPLEMENT result

The subagent return must use the required status header, then provide:

- What changed
- Files changed
- Validation commands and results
- Pre-existing failures observed
- Remaining assumptions, risks, or blockers
- Final API/data contract details when applicable

For non-`DONE` status, report any partial modifications precisely, stop before unsafe assumptions, and state `Need from parent` plus the safest next action.
