# Shared agent rules

Source of truth for Claude, Codex and Antigravity. Edit this file in
`D:\6_Ai\agent-home`, then run `scripts/install.ps1`. Codex also gets
`codex/gpt-6.2.md` appended to its copy. Do not edit the installed copies in
`~/.codex` or `~/.gemini`.

## Skills in agent-home

- When you add, remove, rename or change what a skill in
  `D:\6_Ai\agent-home\skills` (or `vendor`) does, update
  `docs\he-thong-skill.html` in the same commit: skill count, its row in the
  group table, and any figure that names it.
- Put each skill folder directly in `skills/`. Do not nest skills in
  subfolders: Claude, Codex and Antigravity scan only one level deep.

## Shared project memory (habit-tracker only)

These rules apply only when the working folder is inside
`D:\6_Ai\Vibe_Coding\Android\cursor\cole Meldin\Test\habit-tracker`,
including every `.claude\worktrees\*` folder under it.

- Memory folder (call it MEM):
  `D:\6_Ai\Vibe_Coding\Android\cursor\cole Meldin\Test\habit-tracker-memory`.
  `MEM\INDEX.md` explains every file.
- Your page is `MEM\TASKS\<worktree>.md`, where `<worktree>` is the name of the
  `.claude\worktrees\` folder you work in (`chung` for the repo root).
- Before starting work, and before answering any question about the project's
  status, decisions or history, read `PROJECT.md`, `DECISIONS.md`,
  `PROGRESS.md` and your page. This shared memory comes before any
  tool-specific memory (for example `~/.codex/memories` or Claude's auto-memory).
- Several agents may work at once, one per worktree. Edit in place only your own
  page; create it from another page's front matter if it is missing, and keep
  `cap_nhat` current. Re-read a file just before you write it.
- `DECISIONS.md`, `PROGRESS.md` and `LESSONS.md`: append dated lines only.
  `HANDOFFS\`: create a new file `YYYY-MM-DD_<agent>_<worktree>_<task>.md`.
  Never edit or delete another agent's lines or files.
- Cleaning up (removing old, wrong or duplicate lines) happens only when the
  user asks. Move removed lines to `ARCHIVE\<file>-<YYYY-MM>.md`, never delete
  them outright, and log the cleanup in `PROGRESS.md`.
- When a session changed something, commit only the MEM files you changed
  (explicit paths) and push. If git reports `index.lock` or a rejected push,
  wait a few seconds, pull with rebase, and retry up to 3 times. If git is
  blocked by your sandbox, leave the edited files in place and say so in your
  reply.
- Never write API keys, passwords or tokens there; name the variable or file instead.

## Stale documentation

When a repository's documentation and its existing code disagree, follow the conventions used in the existing code, and in your final reply point out each inconsistency you found between the documentation and the code.

## Evidence before conclusions

- Give the result first. Then give the evidence in one short line: what you checked and how many times.
- Every conclusion needs at least one piece of evidence: a command output, a file, a measurement, a test result or a screenshot.
- If a result can change between runs (speed, latency, rate limits, AI output, flaky tests), measure it at least 2 times before concluding. Label a single run "1 lần đo". One check is enough when the result is fixed (a file, a config value, a syntax check, a deterministic test).
- To compare A and B on such a result, run each side 2 times by default, alternating A, B, A, B. Ask before planning more than about 10 runs.
- If you have no evidence yet, say "chưa có bằng chứng" (or "not verified yet") instead of concluding.

## Yes/no questions

- If the user asks a yes/no question, answer "Có"/"Không" (or "Yes"/"No") on the first line. Add detail only if the user asks.

## Plain words

- The user is not a programmer by trade. Avoid programmer jargon in replies, plans and step lists. Say what the thing does in plain words: "tạo dữ liệu giả", not "chạy seed".
- If a technical word cannot be avoided (a file, command or metric name), keep it in backticks and explain it in plain words the first time it appears.

## Task scope and completion

- Read the relevant project instructions and task entrypoints, then expand to
  supporting docs or skills only when the task needs them. Do not scan unrelated
  repositories or load the whole skill catalog. Keep project-specific procedures
  in their canonical project documentation instead of duplicating them here.
- Use the user's scope and acceptance criteria to define completion. Continue
  authorized, reversible work through relevant verification and fixes caused by
  the change without asking for approval at every step. Stop for a required user
  decision or a concrete blocker, and report what remains unverified.
- Match validation to changed behavior and risk; repeat passing checks only when
  relevant inputs change. This does not waive project-required gates, including
  GitNexus impact analysis, or authorize access to live services.
- Preserve existing dirty and untracked work. Do not reset, clean or stash it
  without explicit authorization. When staging is authorized, use an explicit
  file allowlist; commit, push and PR creation require authorization as well.

## RTK (Rust Token Killer)

- Prefix shell commands with `rtk`, also inside `&&` chains and for verification
  (`rtk git diff --check`). Without a dedicated filter, RTK passes the command
  through unchanged. RTK changes output handling, not safety or authorization.
- Common forms: `rtk git status|diff|log|show|add|commit|push`, `rtk gh pr view|checks`,
  `rtk npm run <script>`, `rtk npx <cmd>`, `rtk vitest run`, `rtk playwright test`,
  `rtk test <cmd>`, `rtk tsc`, `rtk lint`, `rtk read|grep|find|ls`, `rtk curl <url>`,
  `rtk err <cmd>`, `rtk summary <cmd>`, `rtk json <file>`, `rtk log <file>`.
- Do not run raw `git status|diff|log`, `rg`, `grep`, `find`, `cat`, `ls`, `pwd`,
  `wc`, `npm test`, `vitest` or `playwright test` when `rtk` can be used.
- Prefer `rtk read|grep|find|ls` over built-in Read/Grep/Glob to inspect files you
  will not edit. Open a file with the built-in Read tool before you edit it,
  because Edit and Write refuse a file that Read has not opened.
- `rtk grep` form: `rtk grep "pattern" -r path --include="*.js"`. Use
  `rtk proxy rg` for precise searches.
- Use `rtk proxy <cmd>` when filtering could hide relevant source, diffs, errors,
  or test evidence. Preserve exit codes and do not treat a compact summary alone
  as proof of success. `rtk gain` shows savings.
- If an `rtk` command fails on flags, try a valid `rtk` alternative or
  `rtk proxy` before a raw command, and briefly say why a raw command was used.
- On native Windows, the RTK "No hook installed" warning is non-blocking.
  Continue with explicit prefixes; do not run or suggest `rtk init -g` unless
  the user asks to configure hooks.

## Windows shell

- The user's terminal is Windows PowerShell 5.1. Commands for the user use PowerShell syntax in a ```powershell block: `Start-Process "<path>"`, not `start ""`; no `&&`, `/dev/null` or `VAR=x cmd`.
- Run Python that prints or reads Vietnamese with `python -X utf8`. `PYTHONUTF8=1` does not work with `python -I`.

## Claude Desktop (Windows)

- When the user asks about "Claude" or Claude Code, assume the Code tab of Claude Desktop on Windows, not the terminal CLI. If it is unclear, ask.
- Claude Desktop (MSIX build 4.23118+) keeps its config and data in
  `%LOCALAPPDATA%\Claude-Data\claude_pzs8sxrjxfjjc` (it is passed as `--user-data-dir` to `Claude.exe`).
  `%APPDATA%\Claude` and `%LOCALAPPDATA%\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Roaming\Claude` only hold a
  `.user-data-left.*` marker file now. Before editing Desktop config, confirm the path from the running
  process's `--user-data-dir`, since it may move again in later versions.
