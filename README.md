# agent-home

Repo này chứa skill và luật chung cho Claude, Codex và Antigravity.
Bạn sửa một chỗ ở đây, và cả ba công cụ cùng đọc bản mới.

## Mỗi công cụ đọc từ đâu

| Công cụ | Skill (mỗi skill là một junction) | Luật chung |
|---|---|---|
| Claude | `~/.claude/skills/<tên>` | `~/.claude/CLAUDE.md` chỉ có một dòng `@D:/6_Ai/agent-home/AGENTS.md` |
| Codex | `~/.agents/skills/<tên>` | `~/.codex/AGENTS.md` (bản ghép: luật chung + `codex/gpt-6.2.md`) |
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
2. Chạy `install.ps1`. Codex đọc bản ghép và Antigravity đọc bản sao, nên chúng chỉ thấy luật mới sau bước này.
3. Chạy `check-drift.ps1`.
4. Commit và push.

`AGENTS.md` viết bằng tiếng Anh vì nó là hướng dẫn cho agent, không phải tài liệu cho người đọc.

## Luật riêng cho Codex (GPT-6.2)

Một số luật chỉ dành cho model GPT-6.2 Astra/Sol mà Codex đang dùng. Chúng nằm trong `codex/gpt-6.2.md`. Claude và Antigravity không nhận file này.

```
agent-home\AGENTS.md ─────────┐
                              ├─ ghép ──►  ~\.codex\AGENTS.md           (Codex)
agent-home\codex\gpt-6.2.md ──┘

agent-home\AGENTS.md ── chép nguyên ──►  ~\.gemini\config\AGENTS.md    (Antigravity)
                     ── @import ──────►  ~\.claude\CLAUDE.md           (Claude)
```

### Vì sao phải ghép

Codex chỉ đọc một file luật toàn cục trong `~\.codex`. Nó đọc `AGENTS.override.md` nếu file đó có nội dung, nếu không thì đọc `AGENTS.md`. Nó không gộp hai file. Vì vậy luật chung và luật GPT-6.2 phải nằm trong cùng một file `~\.codex\AGENTS.md`.

Đừng tạo `~\.codex\AGENTS.override.md`. File đó sẽ thay hẳn bản ghép, và Codex mất cả luật chung lẫn luật GPT-6.2.

### Cách ghép hoạt động

1. `scripts/targets.ps1` khai báo đích Codex là `Mode = 'concat'` với `Extra = codex\gpt-6.2.md`. Claude vẫn là `import`, Antigravity vẫn là `copy`.
2. Hàm `Get-ConcatText` trong `targets.ps1` tạo nội dung ghép:
   - đọc từng file dạng UTF-8, đổi xuống dòng CRLF thành LF;
   - bỏ các dòng trống ở cuối mỗi file;
   - nối hai phần bằng đúng một dòng trống, thêm một dấu xuống dòng ở cuối.
3. `install.ps1` tính SHA256 của nội dung ghép và so với file đang có trong `~\.codex`.
   - Giống nhau: bỏ qua, không đổi gì.
   - Khác nhau: dời file cũ vào `%USERPROFILE%\.agent-home-backup\<thời-gian>\codex-rules\`, rồi ghi nội dung ghép (UTF-8 không BOM).
4. `check-drift.ps1` dùng đúng hàm `Get-ConcatText` đó để tạo nội dung mong đợi và so hash. Nếu lệch, nó báo `differs from AGENTS.md + gpt-6.2.md`.

Hai script dùng chung một hàm ghép. Nhờ vậy nội dung `install.ps1` ghi ra và nội dung `check-drift.ps1` mong đợi luôn giống từng byte. Chạy cài đặt lần hai sẽ báo `nothing to change`.

### Sửa luật GPT-6.2

1. Sửa `codex/gpt-6.2.md`. Luật đúng cho mọi model thì đặt trong `AGENTS.md`, không đặt ở đây.
2. Chạy `install.ps1`, rồi `check-drift.ps1`.
3. Mở một phiên Codex mới. Phiên đang chạy không đọc lại file luật.

Nếu sau này bạn đổi model trong `~\.codex\config.toml`, model mới vẫn nhận các luật này. Lúc đó hãy xem lại `codex/gpt-6.2.md`.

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
| `codex/gpt-6.2.md` | Luật riêng cho GPT-6.2, chỉ ghép vào bản của Codex |
| `skills/` | Các skill dùng chung |
| `scripts/install.ps1` | Tạo junction, gỡ junction của skill đã xoá, chép hoặc ghép luật |
| `scripts/check-drift.ps1` | Kiểm tra ba công cụ có khớp với repo không. Thoát mã 0 nghĩa là khớp. |
| `scripts/targets.ps1` | Danh sách thư mục và file mà hai script trên dùng |
