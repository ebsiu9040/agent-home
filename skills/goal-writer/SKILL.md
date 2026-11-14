---
name: goal-writer
description: Convert rough or vague task intent into review-ready Codex `/goal` prompts with measurable outcomes, repeatable verifiers, constraints, scope, iteration policy, and blocked stop conditions. Use when the user asks to write, improve, tighten, rewrite, or draft a `/goal` command for debugging, optimization, flaky tests, migrations, refactors, research, audits, or other multi-step work where Codex should keep pushing toward an evidence-checked finish line; return the prompt for the user to inspect and revise before they run it; do not use for simple one-off edits, explanations, or questions.
---

# Goal Writer

## Purpose

Turn unclear user intent into a review-ready Codex `/goal` command. Optimize for a durable, verifier-backed completion contract, not a longer prompt.

Do not run `/goal` and do not perform the underlying implementation task. This skill's primary output is the edited prompt text for the user to inspect, request revisions, or copy into `/goal` themselves. Only perform the underlying task if the user separately asks for implementation outside this skill.

## Workflow

1. Decide whether `/goal` is the right tool.
2. Extract or infer the goal contract.
3. Ask only for missing details that materially change the goal.
4. Draft a concise `/goal` command.
5. Return the draft for user review without executing it.
6. Check the draft against the quality bar before returning it.

## Use `/goal` Only When It Fits

Use `/goal` when the task has:

- A durable objective that may take several turns.
- A finish line that can be checked against concrete evidence.
- An uncertain path where Codex may need to inspect, try, measure, and iterate.

Good candidates include flaky test investigation, bug hunts requiring reproduction, performance tuning, benchmark-driven optimization, dependency migrations, multi-step refactors, audits, and research tasks with a final report.

Prefer a normal prompt when the user wants a one-off edit, a direct answer, a short explanation, a small code review, or a task with no reliable completion condition. If `/goal` is a poor fit, say so briefly and offer a normal prompt alternative.

## Verifier-First Framing

A strong `/goal` combines ongoing execution with a verifier. Define the outcome, the stopping condition, and the signal that shows whether Codex is getting closer.

Prefer verifiers that can be checked repeatedly:

- A test suite or focused test command.
- A benchmark or measured performance target.
- A bug reproduction that must stop reproducing.
- A validation matrix, checklist, report, or claim ledger.
- An end-to-end workflow that must keep passing.

If the user gives an ambitious goal without a verifier, add a reasonable verifier when safe to infer. If no reliable verifier can be inferred, ask for it or draft with an explicit assumption. Treat ambition without verification as incomplete.

## Quantitative Goals Without Targets

When the user wants something faster, smaller, fewer, or cheaper but gives no numeric target:

1. Do not invent an absolute target (e.g., "below 1.5s"); you cannot know the right number.
2. Do not block on a target the user probably does not have yet; ask only when an exact threshold is part of acceptance or compliance.
3. Use a user-supplied target or one justified by an existing requirement and measured baseline. Do not invent a default percentage. If neither exists, draft a bounded measurement-and-proposal goal first: establish a repeatable baseline and propose an evidence-backed target for review.
4. Name a concrete measurement method (benchmark command, DevTools, Lighthouse, profiler, bundle size tool, etc.).
5. State the measurement method and any unresolved acceptance target explicitly. Do not present a target-selection task as a completed performance improvement.

This pattern applies to performance, bundle size, memory usage, test duration, error rate, and similar quantitative optimization goals.

## Build the Goal Contract

A strong `/goal` should define these fields:

- Outcome: what must be true when the work is done.
- Verifier: the repeatable test, benchmark, reproduction, workflow, matrix, artifact, report, source evidence, or other proof that confirms progress and completion.
- Finish line: the exact condition that makes the task done, not just better.
- Constraints: behavior, APIs, tests, UX, data, security, performance, style, or files that must not regress.
- Boundaries: allowed files, modules, repos, tools, datasets, commands, or time/budget limits.
- Iteration policy: how Codex should choose the next action after each result.
- Blocked stop condition: when Codex should stop and what it should report.

Use this shape by default:

```text
/goal <desired end state>, verified by <specific evidence>, while preserving <constraints>. Use <allowed scope, inputs, tools, or boundaries>. Between iterations, <how Codex should inspect evidence, choose the next action, and record progress>. If blocked or no valid path remains, stop with <attempted paths, evidence gathered, blocker, and next input needed>.
```

Aim for 3-5 sentences. Cut filler words; each clause should earn its place. If the goal needs long instructions, tell the user to place details in a file and reference it from the `/goal`.

## Missing Details

Ask questions only when the answer affects correctness. Prefer at most three questions. If details are missing but safe to infer, draft the goal with explicit assumptions.

High-value questions:

- What evidence should prove success?
- Which tests, benchmarks, commands, reports, or artifacts should Codex use?
- What must not change or regress?
- What scope is allowed or forbidden?
- What should Codex do if the evidence is unavailable or inconclusive?

Avoid asking for details that Codex can reasonably infer from the user's prompt or from already attached context.

## Output Format

When enough information is available, return:

```text
Draft /goal for review:

/goal ...
```

Then include a short `Assumptions` list only if assumptions matter. Do not add implementation steps after the draft. The user may ask for revisions, approve the wording, or paste the command themselves.

When information is missing, return:

```text
I need these details before drafting a strong /goal:
1. ...
2. ...
3. ...
```

When `/goal` is not appropriate, return:

```text
This is better as a normal prompt because <reason>.

Suggested prompt:
...
```

If the user asks to revise the draft, output a new reviewed `/goal` draft instead of defending the previous wording.

## Quality Bar

Before returning the draft, verify:

- The goal says what "done" means.
- The goal names a repeatable verifier instead of relying on confidence or narrative.
- The verifier is appropriate for the task type: tests for correctness, benchmarks for speed, reproduction for bugs, matrices or reports for audits and research.
- The goal includes at least one constraint or explicitly says none were provided.
- The scope is narrow enough to audit but broad enough for Codex to choose a path.
- The iteration policy tells Codex what to do after partial progress or failure.
- The blocked stop condition prevents endless work and requires a useful report.
- The wording avoids vague goals like "make better", "improve performance", or "refactor this" without measurable evidence.
- For quantitative improvement goals, the prompt specifies how to establish a baseline and what magnitude of change counts as done.
- The prompt is 3-5 sentences. If longer, compress or move details to a referenced file.

## Examples

Weak:

```text
Make the app faster.
```

Review-ready output:

```text
Draft /goal for review:

/goal Establish a repeatable baseline for dashboard initial load time and propose a measurable improvement target supported by profiling evidence. Scope to dashboard code and data-loading paths; preserve current behavior and record the measurement conditions, observed variation, and bottlenecks. Completion means a baseline, an evidence-backed target, and a scoped implementation proposal are ready for review. If the baseline cannot be reproduced, report the measurements attempted and the blocker.

Assumptions:
- Target: not yet supplied; this goal produces a measured proposal before implementation.
- Measurement: browser DevTools Performance panel or Lighthouse (adjust if you have a preferred benchmark).
```

Weak:

```text
Fix the flaky checkout test.
```

Review-ready output:

```text
Draft /goal for review:

/goal Make the checkout flaky test pass reliably on the current branch, verified by repeated runs of the relevant checkout test without failures, while preserving public API behavior and existing checkout coverage. Use checkout-related code, fixtures, and tests. Between iterations, inspect the latest failure evidence, form the smallest plausible hypothesis, patch only what the evidence supports, and rerun the focused test. If the failure cannot be reproduced or no defensible fix remains, stop with attempted hypotheses, evidence gathered, blocker, and next input needed.
```

Weak:

```text
Reproduce this paper.
```

Review-ready output:

```text
Draft /goal for review:

/goal Produce the strongest evidence-backed reproduction of the paper using the available materials and local resources, verified by a final report that maps each headline claim to reproduced outputs, approximate support, or blockers. Preserve the distinction between exact reproduction, proxy evidence, and uncertainty. Use the paper, provided artifacts, local code, and feasible experiments. Between iterations, inventory claims, map evidence, implement testable pieces, validate outputs, and update the claim ledger. If exact replay is blocked, stop with confirmed findings, approximate reconstructions, blocked claims, remaining uncertainty, and the missing inputs needed.
```
