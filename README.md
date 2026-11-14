# agent-home

Repo này chứa skill và luật chung cho Claude, Codex và Antigravity.
Bạn sửa một chỗ ở đây, và cả ba công cụ cùng đọc bản mới.

## Mỗi công cụ đọc từ đâu

| Công cụ | Skill (mỗi skill là một junction) | Luật chung |
|---|---|---|
| Claude | `~/.claude/skills/<tên>` | `~/.claude/CLAUDE.md` chỉ có một dòng `@D:/6_Ai/agent-home/AGENTS.md` |
| Codex | `~/.agents/skills/<tên>` | `~/.codex/AGENTS.md` (bản sao) |
| Antigravity | `~/.gemini/config/skills/<tên>` | `~/.gemini/config/AGENTS.md` (bản sao) |

Junction là lối tắt thư mục của Windows. Công cụ mở junction thì thấy đúng thư mục trong repo này.

Repo này không quản lý:

- Skill do công cụ tự cài, ví dụ `~/.claude/skills/synced`, `~/.codex/skills/.system` và `codex-*`.
- Skill chỉ dùng cho một dự án. Các skill đó ở lại thư mục `.agents/skills` của dự án.
- Cấu hình MCP và bí mật như `auth.json`, `.env`, token.

## Thêm, sửa hoặc xoá skill

1. Sửa thư mục `skills/<tên>/`. Để thêm skill, tạo thư mục mới có file `SKILL.md`. Để xoá skill, xoá thư mục.
2. Chạy lệnh cài đặt trong PowerShell:

   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\6_Ai\agent-home\scripts\install.ps1
   ```

3. Chạy lệnh kiểm tra. Kết quả `drift: OK` nghĩa là cả ba công cụ đã khớp với repo.

   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\6_Ai\agent-home\scripts\check-drift.ps1
   ```

4. Commit, đánh tag `vX.Y.Z`, rồi chạy `git push --follow-tags`.

Nếu bạn chỉ sửa nội dung một skill đã có, bước 2 không bắt buộc. Junction đưa thay đổi tới cả ba công cụ ngay.

## Sửa luật chung

1. Sửa `AGENTS.md`.
2. Chạy `install.ps1`. Codex và Antigravity đọc bản sao, nên chúng chỉ thấy luật mới sau bước này.
3. Chạy `check-drift.ps1`.
4. Commit và push.

`AGENTS.md` viết bằng tiếng Anh vì nó là hướng dẫn cho agent, không phải tài liệu cho người đọc.

## Thử trước khi chạy thật

Thêm `-DryRun` vào lệnh cài đặt. Script in ra việc sẽ làm, nhưng không đổi gì.

```powershell
powershell -ExecutionPolicy Bypass -File D:\6_Ai\agent-home\scripts\install.ps1 -DryRun
```

## Quay lại phiên bản cũ

1. Chạy `git checkout vX.Y.Z` trong thư mục repo.
2. Chạy `install.ps1`.

Để lấy lại một skill đã xoá, chạy `git checkout <tag> -- skills/<tên>`, rồi chạy `install.ps1`.

`install.ps1` không xoá file nào. Nó dời file bị thay vào `%USERPROFILE%\.agent-home-backup\<thời-gian>`.

## Dùng trên máy khác

1. Chạy `git clone https://github.com/ebsiu9040/agent-home D:\6_Ai\agent-home`.
2. Chạy `install.ps1`.

Nếu bạn clone vào thư mục khác, dòng `@...` trong `CLAUDE.md` sẽ theo đường dẫn mới, vì script tự lấy vị trí của repo.

## Các file trong repo

| File | Việc nó làm |
|---|---|
| `AGENTS.md` | Luật chung cho cả ba công cụ |
| `skills/` | Các skill dùng chung |
| `scripts/install.ps1` | Tạo junction, gỡ junction của skill đã xoá, chép luật |
| `scripts/check-drift.ps1` | Kiểm tra ba công cụ có khớp với repo không. Thoát mã 0 nghĩa là khớp. |
| `scripts/targets.ps1` | Danh sách thư mục và file mà hai script trên dùng |
