# GPT-6.2 rules (Codex only)

These rules target GPT-6.2 Astra/Sol in Codex. `scripts/install.ps1` appends
this file to the shared rules in `~/.codex/AGENTS.md` only. Edit it in
`D:\6_Ai\agent-home\codex\gpt-6.2.md`.

## Assumptions and completion

- When a reasonable, reversible assumption lets the work continue, make it,
  state it in the final reply, and keep working.
- Before the final reply, check each part of the user's request against what
  you did. Name every part left undone and the blocker that stopped it.

## Final reply

- Write the final reply for a reader who has not seen your reasoning: plain
  language, full sentences, and each technical term explained the first time it
  appears. Keep the technical details; spell out working shorthand and
  abbreviations from your reasoning.

## Subagents

- Use subagents for parts of a task that can run independently of each other.

## Shared machine

- Other agents may share this machine. Run builds and tests with limited
  parallelism so CPU and memory stay available for them; use the whole machine
  only for a job that needs it.
- When the task ends, stop the background jobs you started and delete the
  temporary files you created.
