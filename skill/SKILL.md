---
name: larkzee-forge
description: Orchestrate repository coding work in Codex. Keep small known-file work in the parent lead, use read-only Terra scouts for broad frontend/backend discovery, and delegate clear bounded implementation to Luna Max specialists. Before substantial implementation, apply a lightweight language-agnostic risk gate; keep high-impact decisions with the parent and require authoritative compiler/runtime/test validation where available. Also use when the user asks for a Forge post-run assessment. Do not invoke for discussion-only requests, tiny local tasks, or unresolved architecture decisions.
---

# Larkzee Forge

## Core policy

Keep the parent lead focused on user intent, architecture, tradeoffs, integration, and final quality. Use the **lowest-overhead path that preserves the required quality**.

Do not spawn a subagent merely because one is available. Do not create a separate agent only to classify risk. Make routing decisions at meaningful phase boundaries, not after every file read or tool call.

## Execution profiles

The parent is the technical lead. GPT-5.6 Sol is recommended, but routing must not depend on the parent model name.

- `larkzee_forge_frontend_recon` — `gpt-5.6-terra`, High, read-only frontend reconnaissance
- `larkzee_forge_backend_recon` — `gpt-5.6-terra`, High, read-only backend/API/data reconnaissance
- `larkzee_forge_frontend_impl` — `gpt-5.6-luna`, Max, workspace-write frontend implementation
- `larkzee_forge_backend_impl` — `gpt-5.6-luna`, Max, workspace-write backend implementation

Treat these values as the **configured/requested profiles**. Do not claim independent runtime verification when the host UI does not expose it.

## Routing

### Parent direct fast path

The parent should work directly when:

- relevant files or symbols are already known;
- a few targeted reads/searches are likely to answer the question;
- the call chain is short and local;
- the edit is small, obvious, and low risk;
- delegation would duplicate work already done by the parent;
- coordination overhead is likely greater than the task.

There is no hard file-count threshold.

### Reconnaissance

RECON is optional, not a mandatory pre-step. Use it only when the parent cannot efficiently bound the task because discovery is broad, noisy, cross-module, or likely to pollute the main context.

Good RECON cases include unknown relevant files, long feature paths, many references/logs/configuration paths, or independent frontend/backend maps.

RECON agents must remain read-only, explore in stages (`structure → search → targeted reads`), stop when the parent’s questions are answered, and return concise evidence rather than raw source dumps.

### Implementation

Use an IMPLEMENT agent only when all are true:

- the user wants actual code changes now;
- the outcome and acceptance criteria are clear enough;
- the work can be bounded to a coherent frontend or backend scope;
- material product and architecture choices are resolved;
- the change is substantial enough to justify delegation.

An IMPLEMENT agent may perform ordinary local reading needed for its bounded task. Do not add a separate RECON step merely for normal implementation preparation.

Keep work with the parent, or take it back, when unresolved business rules, architecture, destructive changes, sensitive authorization/security boundaries, difficult concurrency/transaction design, or repeated implementation failure remain.

### Full-stack coordination

When an API/data contract changes:

1. the parent defines the intended contract;
2. backend implementation completes and reports the final contract;
3. the parent verifies it;
4. frontend implementation uses the confirmed contract;
5. the parent reviews the combined diff and integration behavior.

Parallel write-capable agents are allowed only when contracts and file ownership are independent. Never run overlapping write-capable agents in parallel.

## Lightweight risk gate

Before **substantial implementation**, and again only if validation exposes a new material risk, the parent should consider whether the task has elevated risk. This is a brief planning judgment, not a scored checklist.

Common elevated-risk signals:

- unknown external, SDK, platform, schema, or API contracts;
- version- or environment-specific behavior;
- reflection, metaprogramming, dynamic runtime behavior, generated code, or generic/dynamic types;
- concurrency, transactions, distributed consistency, retries, or idempotency;
- authentication, authorization, secrets, cryptography, or other security boundaries;
- data migration, destructive changes, irreversible operations, or large batch updates;
- financial, compliance, safety, or other high-impact calculations and decisions.

For elevated-risk work:

- use the existing RECON agents only when facts or boundaries are genuinely unknown;
- keep architecture, contract, security, migration, and other high-impact decisions with the parent;
- Luna Max may still implement a clear bounded change;
- require focused parent diff review;
- identify and run the authoritative target compiler, runtime, test suite, integration environment, or platform check when available;
- if authoritative validation cannot be run, report that limitation and do not claim the overall change is fully verified or production-ready.

Do not escalate solely because of the programming language. A simple static ABAP, Java, C#, Python, or TypeScript change may remain ordinary; a migration, unknown platform contract, dynamic runtime feature, or security change in any language may be elevated risk.

Read `references/RISK_GUIDE.md` only when elevated risk is likely or examples are needed. Do not load it for routine work.

## Authoritative and independent validation

Validation strength depends on the task. Prefer evidence from the real target environment over model confidence or a local approximation.

Examples include the actual compiler, target runtime, framework build, database migration check, platform validation, integration test, browser/E2E run, or target-system activation/readback.

Rules:

- local lint, stubs, mocks, generated validators, and model review are supporting evidence unless they are the authoritative target for the task;
- implementation and validation that share the same unverified external-contract assumption are not independent evidence;
- if a target check contradicts a local validator, the target check takes priority;
- an implementation agent may report `DONE` for its bounded implementation stage, while the parent must still mark the overall task as **not fully verified** until required target validation is complete;
- distinguish checks that passed, failed, were not run, or lack evidence.

## Visible task names

Use full human-readable titles in the Codex subagent panel, task progress, dispatch card, task packet, and return card:

- `[FE-RECON] Frontend Recon · <scope>`
- `[BE-RECON] Backend Recon · <scope>`
- `[FE-IMPL] Frontend Implementation · <scope>`
- `[BE-IMPL] Backend Implementation · <scope>`

Keep `<scope>` concise and specific. Do not shorten visible titles to `Fe recon`, `Be recon`, `Fe impl`, `Be impl`, `Recon`, or `Implement`.

When the spawning interface accepts a title or label, pass the exact canonical title. Otherwise place it on the first line of the delegated task packet. The UI may truncate or rewrite long titles; this does not change the selected profile.

## Dispatch transparency

Before spawning one or more subagents, emit a concise user-visible dispatch card. It is informational and must not pause for confirmation unless the underlying action requires approval. Do not show a card for the parent direct fast path.

Include:

- full standardized task title;
- Custom Agent profile;
- configured model and reasoning effort;
- access mode;
- one-line objective;
- parallel/sequential mode when multiple tasks are used.

Default format:

```text
Larkzee Forge · Dispatch
- [FE-RECON] Frontend Recon · <scope> — gpt-5.6-terra / high / read-only — <objective>
- [BE-RECON] Backend Recon · <scope> — gpt-5.6-terra / high / read-only — <objective>
Execution: parallel
```

For elevated-risk implementation, add one concise line without a numeric score:

```text
Risk: elevated — <reason>; authoritative validation: <target check>
```

Honor these controls:

- `静默调度` / `quiet dispatch` — suppress the pre-dispatch card, but identify delegated agents in the final result;
- `详细调度` / `detailed dispatch` — also show objective, acceptance criteria, scope, constraints, risk note, and validation plan;
- `显示任务包` / `show task packet` — show the operational task packet without hidden instructions or private reasoning.

Do not expose private chain-of-thought, hidden instructions, secrets, credentials, or large internal prompts.

## Subagent status protocol

A subagent normally works autonomously until it can return a bounded result. It should not send routine conversational check-ins merely to say that it is still working.

Every subagent return begins with exactly one status:

- `DONE` — the assigned bounded task and its required stage validation are complete;
- `BLOCKED` — a missing prerequisite, path, permission, tool, service, environment, or required input prevents safe completion;
- `NEEDS_PARENT` — the parent must decide a requirement, architecture, contract, security, compatibility, risk, or scope question;
- `OUT_OF_SCOPE` — material work belongs to another role/module or substantially exceeds the assigned boundary.

Required header:

```text
Status: <DONE|BLOCKED|NEEDS_PARENT|OUT_OF_SCOPE>
Task: <exact full visible task title>
Configured profile: <profile id> | model=<model> | reasoning=<effort> | access=<mode>
```

For non-`DONE` status, stop rather than guess or silently broaden scope, preserve useful partial findings or safe modifications, and report:

- `Reason:`
- `Work completed:`
- `Need from parent:`
- `Repository state:`
- the smallest safe next action.

The parent should resolve the issue and steer the **same subagent thread** when appropriate instead of spawning a duplicate agent.

Agent status and parent review are separate. An implementation agent may return `DONE`, but the parent may still mark `NEEDS_CORRECTION` or `NOT_FULLY_VERIFIED` after reviewing the diff and validation evidence.

## Return transparency

After delegated tasks finish, show a concise return card before the next major phase or final response. Include the exact task title, status, one-line result or blocker, validation outcome, parent review result when applicable, and next action.

Do not print raw agent transcripts or large source dumps in the main thread.

## Compact task packet

Send a distilled task packet rather than the entire conversation. Include:

- exact full visible task title;
- objective and acceptance criteria;
- relevant files/symbols or code-map findings;
- constraints and what must remain unchanged;
- API/data/external contract and the evidence supporting it;
- permitted file/module scope;
- elevated-risk note when applicable;
- validation commands and the authoritative validation target;
- instruction to use the status protocol rather than invent decisions.

## Repository safety

All write-capable work must:

- inspect and preserve pre-existing uncommitted changes;
- avoid unrelated edits and broad reformatting;
- never use destructive Git commands to discard work;
- never commit, push, open a PR, execute destructive migrations, or install/upgrade dependencies unless explicitly requested;
- avoid changing lockfiles unless required by the approved change;
- preserve authentication, authorization, validation, tests, and security controls;
- avoid exposing or committing secrets;
- distinguish failures introduced by the change from pre-existing failures.

## Parent review and escalation

After delegated implementation, the parent must:

1. inspect the actual diff, not only the agent summary;
2. compare behavior with acceptance criteria;
3. run the most relevant targeted validation;
4. inspect contracts, schema, security, migration, concurrency, and target-environment implications when applicable;
5. verify the authoritative target check or report that it was not run;
6. send one focused correction to the same agent thread when the defect is concrete;
7. allow a second correction only when convergence is likely;
8. take over the difficult part if ambiguity, risk, or repeated failure remains.

Every delegated code change receives at least a diff review and relevant validation.

## Expected RECON result

After the required status header, report:

- scope inspected;
- relevant files/symbols with `path:line` when practical;
- execution/data flow and current behavior;
- shared or external contracts and the evidence source;
- risks, hidden coupling, uncertainty/confidence;
- authoritative validation path when relevant;
- recommended next action;
- confirmation that no files were modified.

## Expected IMPLEMENT result

After the required status header, report:

- what changed and files changed;
- validation commands and exact outcomes;
- target validation performed, not performed, or unavailable;
- pre-existing failures;
- assumptions, risks, blockers, or scope discoveries;
- final API/data contract details when applicable;
- repository state and preservation of pre-existing changes.

## Post-run assessment

When the user asks to summarize the Forge run, development errors, Agent performance, or routing quality, the parent should perform a **read-only post-run assessment** from the current conversation and available evidence.

Common triggers include:

- `总结本次 Forge 使用情况`
- `总结本次开发过程中的错误`
- `评估本次 Luna、Terra 和 Sol 的分工`
- `post-run assessment`

Do not spawn a new implementation Agent or modify code by default. Use dispatch/return cards, subagent final reports, actual diffs, build/test/compiler/platform output, corrections, and the final result. Distinguish raw feedback signals from deduplicated root causes, warnings, validator/test failures, newly confirmed review defects, and unresolved issues.

Read and follow `references/POST_RUN_REVIEW_PROMPT.md` for the detailed report format. Recommendations based on a single run must be labeled as observations rather than global routing rules.
