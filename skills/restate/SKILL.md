---
name: restate
description: Diễn đạt lại mục tiêu và vấn đề của người dùng bằng tiếng Việt trước khi làm gì. Dùng khi người dùng gọi restate hoặc muốn xác nhận lại ý trước khi thực hiện.
argument-hint: <mô tả vấn đề, có thể kèm ảnh>
---

Diễn đạt lại bằng lời của bạn những gì bạn nghĩ mục tiêu của tôi là và vấn đề tôi đang cố gắng giải quyết là gì ở dưới:

$ARGUMENTS

(Nếu phần trên trống, hoặc vẫn còn nguyên chữ `$ARGUMENTS` vì công cụ không thay biến này, dùng yêu cầu và ảnh người dùng gửi kèm lời gọi skill, hoặc ngữ cảnh hội thoại liên quan.)

Trả lời bằng tiếng Việt, gồm:
1. **Mục tiêu của bạn**: điều tôi muốn đạt được.
2. **Vấn đề bạn đang gặp**: cụ thể, dựa trên những gì bạn thấy (ảnh, code, trang, luồng hiện tại). Chỉ đọc để hiểu, chưa sửa gì.
3. **Câu hỏi thực sự cần trả lời**: một câu.

Nếu task lớn, quan trọng hoặc lâu dài, thêm một dòng: "Sau khi xác nhận, có thể chạy deepen để đào sâu." (Claude: `/deepen`, Codex: `$deepen`.)

Kết thúc bằng câu hỏi "Mình hiểu đúng chưa?" và dừng lại. Chưa đề xuất giải pháp, chưa sửa file, cho tới khi tôi xác nhận.
