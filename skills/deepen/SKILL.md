---
name: deepen
description: Đào sâu một task theo cách chuyên gia hàng đầu sẽ làm, rồi viết lại prompt. Dùng khi người dùng gọi deepen hoặc yêu cầu phân tích sâu hơn mà không mở rộng phạm vi.
argument-hint: <task cần đào sâu; để trống = task đang bàn trong hội thoại>
---

Tôi muốn một phiên bản sâu hơn của task dưới, không phải to hơn:

$ARGUMENTS

(Nếu phần trên trống, hoặc vẫn còn nguyên chữ `$ARGUMENTS` vì công cụ không thay biến này, dùng task người dùng gửi kèm lời gọi skill. Nếu không có, dùng task đang bàn trong hội thoại, ưu tiên bản đã được xác nhận qua skill restate.)

Trước khi viết lại, trả lời bằng tiếng Việt:
1. **Chuyên gia sẽ làm thêm gì**: điều một người giỏi nhất trong lĩnh vực này sẽ làm ở đây mà tôi chưa yêu cầu.
2. **Nguyên liệu thô**: thứ thô nhất họ sẽ bắt đầu từ đó, thay vì thứ đã được tiêu hoá sẵn cho tôi (log gốc, dữ liệu thật, source code, spec gốc, người dùng thật...).
3. **Phương pháp và công cụ**: tên cụ thể, không nói chung chung.
4. **Bằng chứng ngoài bạn và tôi**: thứ khách quan cho thấy kết quả đúng (test, số đo, dữ liệu thật, hành vi người dùng, so với chuẩn...). Phải kiểm tra được; không chấp nhận "chuyên gia review" hay "trông ổn".

Giữ đúng phạm vi: sâu hơn, không thêm tính năng hay mở rộng sang việc khác.

Sau đó viết lại prompt của tôi để yêu cầu đúng những điều trên, đặt trong một khối code để tôi copy được.

Kết thúc bằng câu hỏi "Dùng prompt này không?" và dừng lại. Chưa bắt tay làm task cho tới khi tôi xác nhận.
