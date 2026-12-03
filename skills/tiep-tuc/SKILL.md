---
name: tiep-tuc
description: Pick up habit-tracker work that a thread or session left unfinished, usually because a Claude account ran out of usage and the user moved to another account. Use when the user types /tiep-tuc, says "làm tiếp việc dở", "tiếp tục luồng cũ", "tài khoản cũ hết lượt", or a coordinator asks a thread to resume old work. Reads the shared notebook's auto handoffs; not for writing a new handoff (use handoff).
argument-hint: "[tên worktree hoặc để trống]"
---

# Tiếp tục việc dở

A hook saves every habit-tracker thread into the shared notebook when it stops, even when the
account is out of usage. This skill reads those saves and continues the work.

Paths:
- Tool: `D:\6_Ai\Vibe_Coding\0Test\TumLum\39_Claude_Project_Handoff\luu_tien_do.py`
- Notebook (MEM): `D:\6_Ai\Vibe_Coding\Android\cursor\cole Meldin\Test\habit-tracker-memory`

## Steps

1. Catch anything the hook missed. Run it in the background or with a 170-second limit:
   `timeout 170 python -X utf8 "<Tool>" luu-ngay 48`
   If it fails or times out, note it and go on; the notebook still has the earlier saves.
2. Read `MEM\PROJECT-MEMORY.md` (rules of the old Claude Project), then `MEM\DANG-DO.md`.
   Also follow the shared-memory rules in AGENTS.md (PROJECT, DECISIONS, PROGRESS, your TASKS page).
3. Choose the work:
   - If the user named a worktree, take its newest file in `MEM\HANDOFFS\auto\`.
   - If exactly one item is under "Dừng vì hết lượt", take it.
   - Otherwise list the items under "Dừng vì hết lượt" and "Đang dở" as a., b., c. with their
     next step, and ask which one. Do not guess between two real candidates.
4. Read the chosen handoff file. It has the coordinator's brief, what the user said, the last
   checklist, the last reply, edited files, and git state. Trust git over the file when they differ:
   run `git status` and `git log -5` in its folder.
5. If a detail is missing, open the raw transcript named under "Nhật ký gốc". It can be many MB:
   search it (`rtk grep`) or read only its last lines. Never copy secrets from it.
6. Work in the handoff's folder (`Thư mục`). Post a new checklist: the old ✓ lines stay ✓, and
   the ✱ and ○ lines become the steps you do now. Tell the user in one line which old work you
   picked up and from which step.
7. Continue the remaining steps under the normal project rules.

## Notes

- Several old items may belong to one task; the newest `cap_nhat` wins.
- An item marked "xong" needs nothing unless the user asks.
- The old Project's coordinator chat is not on this machine. What it decided reaches the notebook
  only through `PROJECT-MEMORY.md`, `DECISIONS.md` and the coordinator briefs in the handoffs.
