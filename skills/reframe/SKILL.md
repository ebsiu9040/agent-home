---
name: reframe
description: Dạy từ ngữ chuyên môn cho thứ người dùng đang làm, mượn từ của các ngành lân cận, rồi viết lại lời mô tả bằng các từ đó.
argument-hint: <mô tả thứ bạn đang làm; để trống = task đang bàn trong hội thoại>
disable-model-invocation: true
---

Dạy tôi từ ngữ chuyên môn cho thứ tôi đang làm, ở dưới:

$ARGUMENTS

(Nếu phần trên trống, hoặc vẫn còn nguyên chữ `$ARGUMENTS` vì công cụ không thay biến này, dùng mô tả người dùng gửi kèm lời gọi skill. Nếu không có, dùng task đang bàn trong hội thoại.)

Bắt đầu từ file, code và lời mô tả của chính tôi, không từ bản tóm tắt.

Nếu lời mô tả có thể chỉ tới nhiều vấn đề, trước hết liệt kê 2 hoặc 3 vấn đề nó có thể là. Mỗi vấn đề kèm một thuật ngữ gọi tên nó và dấu hiệu giúp phân biệt nó với các vấn đề còn lại. Sau đó dạy từ ngữ cho vấn đề khả năng cao nhất và nói vì sao chọn nó.

1. Đưa 8 đến 12 thuật ngữ, xếp theo mức mỗi thuật ngữ làm thay đổi thứ sẽ được làm ra. Với mỗi thuật ngữ, nêu: từ đó và nghĩa của nó trong một câu dễ hiểu; phần nào trong lời mô tả của tôi nó gọi tên; một dự án, bài báo hoặc hệ thống thật dùng từ đó đúng nghĩa ấy, kèm link; và điều nó giúp tôi nhờ agent làm.
2. Chọn 2 hoặc 3 ngành lân cận đã giải cùng dạng bài dưới tên gọi khác. Với mỗi ngành, nói điều gì dùng lại được, chỗ nào phép so sánh không còn đúng, và thuật ngữ nào mang về được.
3. Nêu điều tôi chưa nhắc tới nhưng nên quan tâm.
4. Viết lại lời mô tả của tôi bằng các từ mới, đặt trong một khối code để tôi copy được.

Mở từng link và xác nhận nó dùng thuật ngữ đúng nghĩa đó. Bỏ trích dẫn nào không xác nhận được. Không viết thừa.

Trả lời bằng tiếng Việt. Giữ thuật ngữ gốc tiếng Anh trong backtick, kèm nghĩa tiếng Việt.

Nguồn: dịch từ skill `reframe` của `cursor/plugins` (thư mục `harness/pstack`, commit `005d8f6`). MIT License, Copyright (c) 2026 Lauren Tan.
