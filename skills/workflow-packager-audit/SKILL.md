---
name: workflow-packager-audit
description: Audit recent Codex work, memories, rollout summaries, Chronicle discovery signals, existing skills, agents, and automations to find repeated manual workflows worth packaging; use when the user asks to review their history for recurring work, decide whether to create or extend a skill, subagent, or automation, or avoid duplicate/speculative workflow assets. Default to a read-only shortlist first and do not create, edit, delete, install, or schedule anything until the user approves specific items.
---

# Workflow Packager Audit

## Purpose

Find recurring manual workflows that are worth packaging, while preventing unnecessary skills, agents, and automations. This is an audit-first workflow: produce a shortlist and ask for approval before changing anything.

Use this skill when the user asks to:

- Look across recent sessions, memories, rollout summaries, or Chronicle for repeated work.
- Decide whether a repeated process should become a skill, custom subagent, automation, existing-asset extension, or skip.
- Reuse or extend existing workflow assets instead of creating duplicates.
- Periodically optimize their Codex setup based on real work history.

## Hard Boundary

Phase 1 is read-only. Do not create, edit, delete, install, schedule, commit, or otherwise modify assets during the audit phase.

Only create or extend assets after the user explicitly approves specific shortlist items. If the user says "create it" after a shortlist, create only the clearly selected item. If the selection is ambiguous, ask which item to create.

## Evidence Order

Use available evidence in this order:

1. Recent Codex sessions and task summaries.
2. Codex Memories and rollout summaries.
3. Chronicle, if enabled, for discovery only.
4. Existing skills, custom agents, automations, repo instructions, and project docs.

Prefer summarized evidence such as rollout summaries and memory indexes before reading raw session logs. Read raw session logs only when the summaries are unclear or when exact commands/errors are needed.

For Chronicle, do not quote sensitive/private content. Use it only to spot possible repetition, then confirm important details in the source system before relying on them.

## Candidate Test

A workflow qualifies only when all of these are true:

- It occurred at least twice, or is clearly likely to recur and costly to repeat.
- It has stable inputs.
- It has a repeatable procedure.
- It has a clear output, stopping condition, or validation method.
- Packaging it would materially improve speed, quality, consistency, or reliability.
- It is not already adequately covered by an existing asset or instruction.

Skip candidates that are one-off, ambiguous, sensitive, poorly evidenced, too broad, or already covered.

## Choose the Smallest Form

Prefer the smallest useful asset:

- `extend existing`: improve an existing skill, agent, automation, memory, or repo instruction.
- `skill`: reusable workflow or playbook that an agent should follow on demand.
- `custom subagent`: bounded specialist role or investigation task suitable for delegation.
- `automation`: scheduled or recurring check, report, reminder, or monitor.
- `skip`: not worth packaging now.

Favor `extend existing` over creating something new. Favor `skip` when the benefit is unclear.

Use an automation only when the recurrence, schedule, destination, output, and stop condition are clear. When creating approved automations, use the Codex automation tool instead of writing raw schedules by hand.

## Audit Workflow

1. State the audit scope and time range.
2. Inventory existing coverage first: skills, agents, automations, project instructions, and relevant docs.
3. Review recent evidence using the order above.
4. Cluster repeated work by actual workflow, not by tool name alone.
5. For each cluster, check frequency, stability, cost, and current coverage.
6. Produce a compact shortlist and recommend at most three actions.
7. Stop for user approval before creating or modifying anything.

## Shortlist Format

Return at most 10 candidates. Use a table or compact bullets with:

- repeated workflow
- supporting evidence and dates
- frequency/confidence
- current coverage, if any
- recommended form: `extend existing`, `skill`, `custom subagent`, `automation`, or `skip`
- why it is or is not worth packaging
- validation method if created

After the shortlist, include:

- recommended high-confidence actions, max 3
- what is deliberately skipped
- what needs more evidence
- explicit approval request before any creation

## Approved Creation Workflow

When the user approves a specific item:

1. Reconfirm the selected item if the approval is ambiguous.
2. Keep the asset narrow and operational.
3. Reuse existing assets and local scaffolding tools.
4. Do not create extra README, changelog, or auxiliary docs unless the relevant creator skill requires them.
5. Validate the result using the appropriate local validator or a realistic dry run.
6. Report exactly what changed and how it was validated.

For skills, prefer the local skill scaffold and validator when available. Keep `SKILL.md` concise, include `agents/openai.yaml`, and validate with the local skill validator.

For subagents, keep the role bounded to a repeatable investigation or specialist judgment task. Do not make broad "do everything" agents.

For automations, include schedule, destination, prompt, expected output, and stop/update behavior. Prefer updating an existing automation over creating a duplicate.

## Quality Bar

Before recommending creation, verify:

- The workflow has evidence, not just a plausible idea.
- The proposed asset has a clear trigger.
- The procedure can be followed by a future agent without re-mining history.
- The output is testable or reviewable.
- The asset will not duplicate an existing skill, repo rule, memory entry, or automation.
- The asset is narrow enough that it will actually be used.

If the best answer is "do nothing", say that directly and explain what existing coverage is sufficient.

## Example Requests

```text
Use $workflow-packager-audit to review my last 30 days of Codex work and find repeated workflows worth packaging. Do not create anything yet.
```

```text
Use $workflow-packager-audit to decide whether my repeated Chrome extension failures should become a skill, automation, or just memory guidance.
```

```text
Use $workflow-packager-audit to check whether the DD Shop modular refactor continuation workflow needs a new skill or is already covered.
```
