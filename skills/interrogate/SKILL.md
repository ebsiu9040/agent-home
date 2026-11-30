---
name: interrogate
description: "Use for \"interrogate\", \"adversarial review\", \"multi-model review\", \"challenge this\", \"stress test this code\", \"find blind spots\", or \"tear this apart\". Adversaries try to break a change or design, and only findings proven by a run survive."
disable-model-invocation: true
---

# Interrogate

Adversaries try to break a change or a design. A finding survives only when a run proves it. Report the findings. Do not apply fixes.

## Frame

The scope is what the user names. Otherwise it is the branch diff from its merge base with the base branch, through the working tree. State the intent with the **restate** skill, from the user's message, the commits, and the PR description. Ask the user when the intent is unclear.

## Fan out

1. Pick three adversaries. Use different models when your subagent tool lets you choose one, and prefer models from different vendors. Otherwise repeat the parent model. If a model is refused, drop that seat, keep at least two adversaries, and say so.
2. Give each adversary its own git worktree, or a folder under the system temp directory when the scope is not in git. Copy the scope's uncommitted changes into each worktree.
3. Spawn all adversaries in one message, in the background, as general-purpose subagents (`generalPurpose` in Cursor). Give each one the scope, the intent, its own worktree path, and this brief:

> Break this change. Prove each finding with a run against the real code, such as a failing test, a repro script, or command output that shows the wrong behavior. For a design or plan, run a prototype or probe the current tree. Keep repros in your own worktree. Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run. That covers style, naming, structure, and risks that need a future change to matter. No findings is a valid result.

If an adversary returns nothing, go on with the others and note the dropout.

## Verify

Verify each finding yourself by rerunning its command. Keep a finding when the output shows the failure and the failure breaks the intent. Drop the rest. Merge findings that share a root cause.

Adversaries find different failures, so the verdict keeps every verified finding, not one adversary's list. Do not pick a winner or merge their work.

## Output

- **Intent**: the restatement.
- **Findings**: for each verified finding, the command, its output, how it breaks the intent, and the adversaries that found it. Say "no verified findings" when none survive.
- **Dropped**: for each adversary, the count of dropped findings and why.

Nguồn: chuyển từ skill `interrogate` của `backnotprop/pstack` (bản sao của `cursor/plugins/pstack`, commit `3d02484`) sang dạng dùng chung cho Claude, Codex và Antigravity. Bản gốc dựa vào skill `arena` và `in-your-own-words`; bản này gộp sẵn các bước cần dùng của `arena` và dùng `restate` thay `in-your-own-words`. MIT License, Copyright (c) 2026 Lauren Tan.
