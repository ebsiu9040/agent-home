---
name: cli-workers
description: Split one task across Claude and Codex workers through Orca while the lead Claude runs outside Orca (a Claude Desktop project thread), each worker in its own worktree, then review diffs before merging. Use when the user, from a Claude project or Claude Desktop, asks to give work to Codex, split work between Claude and Codex, run tasks in parallel, or get a second model's review. If this Claude already runs inside an Orca terminal, use the orchestration skill alone.
disable-model-invocation: true
---

# CLI workers (Orca, driven from outside Orca)

You are the **lead**; Claude and Codex workers run in Orca. The person steers everything from this chat, and can also watch or type into each worker's chat in the Orca app.

The `orchestration` skill (installed and auto-updated by Orca) is the source of truth for every command. This skill adds only what it leaves out: the lead here is not an Orca terminal, so Orca cannot tell who is sending or whom to wake.

## Who gets which task

Split only when the person asks. Give Codex the tasks with a clear spec (code to spec, tests, review); give Claude the tasks that need deep project context, Vietnamese text for users, judgement calls, or UI. Pick model and effort per task (the person's choice, 2026-11-28, checked against FrontierCode, BugHunt and VulcanBench):

| Task | Worker flags |
|---|---|
| Code to a clear spec, tests | `--agent codex --model gpt-6.2-sol --effort high` |
| Small, simple task | `--agent codex --model gpt-6.2-sol --effort medium` |
| Code review | `--agent codex --model gpt-6.2-astra --effort high`; `xhigh` for a second, deeper pass on a suspected bug |
| Hard task | `--agent codex --model gpt-6.2-astra --effort high`, or `--agent claude --model claude-opus-5-5 --effort xhigh` |
| UI | `--agent claude --model claude-opus-5-5 --effort high` (`medium` for small UI edits) |
| Deep project context, Vietnamese text | `--agent claude --model claude-opus-5-5 --effort xhigh` |

A model the person names in the request wins over the table. A trial run that only checks the setup works uses the cheapest workers: `--agent claude --model claude-haiku-5-5 --effort low` and `--agent codex --model gpt-6-luna --effort low`.

Antigravity is never a worker. Its FAQ (antigravity.google/docs/faq) and Terms (section 6) say another agent driving it on a consumer Google login can get the account suspended; if the person wants Gemini, they run it themselves.

## Steps

1. **Load the guide.** Run `orca skills get orchestration` and follow it, with the additions below. Done when `orca status --json` shows `runtime.reachable: true`. The runtime comes from the Orca app, or, with no window, from `orca serve --bind 127.0.0.1 --no-pairing` started as a background command (it takes some seconds to become reachable; stop it when the thread's work is done). Without a window the person cannot watch the workers, and the app refuses to open while `orca serve` runs ("Another orcad … already owns the data root"); if the person wants the window, stop `orca serve` first, after its workers report done.
2. **Find the repo.** `orca repo list --json` gives its `id`. If the repo is missing, `orca repo add --path <repo> --json`.
3. **Open a mailbox** once per thread: `orca terminal create --worktree "path:<repo>" --title "claude-mailbox" --keep-open --json`. Keep its `term_…` handle. Pass `--from <handle>` and `--environment local` on every orchestration command (`run-create`, `task-create`, `worker-start`, `send`, `reply`). Without `--from` Orca refuses with `no_active_sender_terminal`.
4. **Start workers.** `run-create`, then one spec file per task and the guide's PowerShell parallel-start form, with the table's flags per task and `--run <run_id>`.
   - A task that changes files gets its own worktree: `--worktree new-top-level --repo id:<repoId> --name <task>`. Two tasks never edit the same files.
   - A read-only task (review, research) runs in the repo itself: `--worktree "path:<repo>"`. Orca cannot block writes, so save `git status --porcelain` before the start.
   - A task that needs another's result waits: `task-create --deps '[\"<task_id>\"]'` (PowerShell needs the `\"`), then `worker-start --task <id>`. Orca only marks it `ready` when the first one completes; it never starts it, so you do after the wait in step 5. A new worktree starts from the base commit without the first task's uncommitted changes, so a task that builds on that code runs in the first task's workspace: `--worktree "path:<that workspace>"`.
   - End every spec with: "Write your final report to a file and send it with `--body-file`; never put the report text inside the `orca` command." A long report with quotes typed inline is split wrongly by Windows PowerShell 5.1, so the worker's report fails with `invalid_argument` and step 5 waits for a report that never comes.
   Tell the person in one line which workers started and what each does.
5. **Wait.** Orca cannot wake this chat. Start a background command that loops `orca orchestration check --terminal <handle> --run <run_id> --wait --timeout-ms 600000 --json` until it has seen one `worker_done` per worker, then end your turn. Orca has no time limit per worker: if one runs far too long, tell the person; stop it only on their word (`worker-stop`).
6. **Review.** For each task, read the `worker_done` body, `git -C <workspace> diff`, and run its acceptance check yourself. For a read-only task, compare `git status --porcelain` with the saved copy and warn on any change. Report per task: what changed, check result, risks.
7. **Merge only what the person approves.** In the worker's workspace: `git add -A`, `git commit -m "<task>"`. Its branch is `git -C <workspace> branch --show-current` (Orca names it `<git user>/<name>`). In the repo: `git merge --no-ff <branch>`, one task at a time. On a conflict, stop and show the person the conflicting lines; resolve only on their word, then run every merged task's check. Never push.
8. **Clean up** after the person has seen the result: `orca orchestration worker-release --dispatch <id>` per worker, `orca worktree rm --worktree "path:<workspace>" --delete-branch` per worktree, and `orca terminal close --terminal <mailbox handle>` when the thread is done.
