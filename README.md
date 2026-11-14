# agent-home

One git repo for the skills and global rules that Claude, Codex and Antigravity read.

| Tool | Skills (one junction per skill) | Global rules |
|---|---|---|
| Claude | `~/.claude/skills/<name>` | `~/.claude/CLAUDE.md` = `@D:/6_Ai/agent-home/AGENTS.md` |
| Codex | `~/.agents/skills/<name>` | `~/.codex/AGENTS.md` (copy) |
| Antigravity | `~/.gemini/config/skills/<name>` | `~/.gemini/config/AGENTS.md` (copy) |

Tool-installed skills (`~/.claude/skills/synced`, `~/.codex/skills/.system`, `codex-*`, ...) are not managed here.
Project-only skills stay in each project's `.agents/skills`.

## Change a skill or a rule

1. Edit `skills/<name>/SKILL.md` or `AGENTS.md`.
2. Run `powershell -ExecutionPolicy Bypass -File scripts\install.ps1` (adds new skills, re-copies `AGENTS.md`).
3. Run `powershell -ExecutionPolicy Bypass -File scripts\check-drift.ps1` (exit 0 = all tools in sync).
4. Commit, tag `vX.Y.Z`, push with `git push --follow-tags`. History lives in git and GitHub Releases.
5. On another machine: `git clone`, then run step 2.

Skill edits reach every tool at once through the junctions. `AGENTS.md` edits need step 2 for Codex and Antigravity.

## Roll back

`git checkout vX.Y.Z`, then run `install.ps1`. Replaced files are in `%USERPROFILE%\.agent-home-backup\<time>`.
