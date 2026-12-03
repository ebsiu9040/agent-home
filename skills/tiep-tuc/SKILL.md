---
name: tiep-tuc
description: Pick up habit-tracker work that a thread or session left unfinished, usually because a Claude account ran out of usage and the user moved to another account. Use when the user types /tiep-tuc, says "làm tiếp việc dở", "tiếp tục luồng cũ", "tài khoản cũ hết lượt", or a coordinator asks a thread to resume old work. Also use for "để đó số N" / "đang làm số N". Reads the shared notebook's auto handoffs; not for writing a new handoff (use handoff).
argument-hint: "[số trong danh sách, hoặc để trống để xem danh sách]"
---

# Tiếp tục việc dở

A hook saves every habit-tracker thread into the shared notebook when it stops, even when the
account is out of usage. This skill lists that saved work and continues the item the user picks.

Paths:
- Tool: `D:\6_Ai\Vibe_Coding\0Test\TumLum\39_Claude_Project_Handoff\luu_tien_do.py` (call it TOOL)
- Notebook (MEM): `D:\6_Ai\Vibe_Coding\Android\cursor\cole Meldin\Test\habit-tracker-memory`

Run TOOL with `python -X utf8` and a limit of 170 seconds (`timeout 170 ...`).

## A. No number given: show the list and stop

1. Catch anything the hook missed: `TOOL luu-ngay 48`. If it fails or times out, say so and go on.
2. Run `TOOL danh-sach`. It prints the numbered list that `MEM\DANG-DO.md` shows, in this order:
   cut off by the usage limit, active recently, parked, then non-Project sessions.
3. Show the user every item of the first three groups, with: number, the original thread name,
   the group label, the last status line, steps done, the next step. Mention how many items the
   fourth group has. Never pick an item yourself, even if only one was cut off.
4. Ask the user to reply with a number. End the turn.

## B. A number (or thread name) given: continue that item

1. Run `TOOL nhan <số> "<tên luồng này>"`. It marks the old item as taken over and prints its
   handoff file. If it says several items match, show them and ask for the number.
   The window's "Làm tiếp việc này" button copies `/tiep-tuc <file name> "<original thread name>"`:
   use only the file name (first word) as the key; the quoted name is the title for step 2.
2. Rename this thread to the original thread name exactly (the `viec` field of the handoff), so
   the user finds it under the same name.
3. Read `MEM\PROJECT-MEMORY.md`, then the handoff file. It holds the coordinator's brief, what the
   user said, the last checklist, the last reply, edited files and git state. Also follow the
   shared-memory rules in AGENTS.md (PROJECT, DECISIONS, PROGRESS, your TASKS page).
4. Trust git over the file when they differ: run `git status` and `git log -5` in its folder.
5. If a detail is missing, search the raw transcript named under "Nhật ký gốc" (`rtk grep`), or read
   only its last lines. It can be many MB. Never copy secrets from it.
6. Work in the handoff's folder. Post a checklist: old ✓ lines stay ✓, the ✱ and ○ lines become
   the steps you do now. Tell the user in one line which step you resume from.
7. Continue the remaining steps under the normal project rules.

## C. The user corrects a group

"để đó số N" runs `TOOL danh-dau N de-do`; "đang làm số N" runs `TOOL danh-dau N dang-lam`;
"bỏ đánh dấu số N" runs `TOOL danh-dau N bo`. Then show the new list (step A.2-A.3).

## D. The user wants a shorter list

"ẩn số 3 5", "xoá số 3" or "dọn" means hide, never delete: run `TOOL an 3 5`. `TOOL an de-do` hides the
whole parked group, `TOOL an phien-khac` the non-Project sessions, `TOOL don 30` everything older than
30 days. Hidden files move to `MEM\ARCHIVE\handoffs-auto\` and stay out of the list until the thread
is used again. "hiện lại <tên>" runs `TOOL hien <tên>`. The hook already puts away 30-day-old
items once a day. Then show the new list (step A.2-A.3).

## Notes

- Each old item should continue in its own new thread. One thread resumes one item.
- Thread names come from `MEM\THREADS.md` (thread id to name). If an item shows a raw first
  message instead of a name, its thread is missing there; add the row if you know the name.
- The old Project's coordinator chat is not on this machine. Its decisions reach the notebook
  only through `PROJECT-MEMORY.md`, `DECISIONS.md` and the coordinator briefs in the handoffs.
