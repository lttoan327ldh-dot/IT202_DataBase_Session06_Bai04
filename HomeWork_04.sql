-- 1. Đề xuất Đa giải pháp (Luồng tư duy)
-- Hướng tiếp cận 1: Lọc Trễ (Bad Practice)
-- Luồng xử lý: Database Engine sẽ quét toàn bộ bảng Bookings, nạp tất cả các trạng thái (Thành công, Hủy, Lỗi) vào bộ nhớ (RAM) để thực hiện gom nhóm (GROUP BY). Sau khi đã tính toán xong xuôi cho tất cả các khách sạn, nó mới dùng HAVING để bắt đầu kiểm tra trạng thái 'COMPLETED' và các điều kiện doanh thu.
-- Kết quả: Vẫn ra dữ liệu đúng, nhưng "rác" (đơn hủy/lỗi) được tính toán một cách vô ích.
-- Hướng tiếp cận 2: Lọc Sớm (Clean Code - Tối ưu)
-- Luồng xử lý: Sử dụng WHERE status = 'COMPLETED' ngay từ đầu. Database Engine sẽ loại bỏ toàn bộ các đơn hàng không hợp lệ trước khi thực hiện bất kỳ phép toán gom nhóm hay trung bình cộng nào.
-- Kết quả: Tập dữ liệu đi vào bước GROUP BY gọn nhẹ hơn rất nhiều, chỉ chứa những dữ liệu thực sự có giá trị.

-- 2. Bảng so sánh & Đánh giá (Trade-off)
-- Tiêu chí,					Hướng tiếp cận 1 (Lọc Trễ),																						Hướng tiếp cận 2 (Lọc Sớm)
-- Gánh nặng CPU,				Cao: Phải thực hiện tính toán AVG, COUNT trên hàng triệu đơn hàng rác trước khi loại bỏ chúng.,					Thấp: Chỉ thực hiện tính toán trên các bản ghi đã đạt chuẩn thành công.
-- Gánh nặng RAM,				Cao: Phải duy trì bảng băm (hash table) lớn trong bộ nhớ để quản lý các nhóm của toàn bộ dữ liệu.,				Thấp: RAM chỉ chứa dữ liệu cần thiết cho việc gom nhóm các đơn thành công.
-- Tốc độ thực thi,			Chậm (đặc biệt khi số lượng đơn hủy/lỗi lớn).,																	Nhanh hơn đáng kể do giảm bớt khối lượng công việc cho Database.

-- 3. Thực thi
SELECT 
    hotel_id,
    COUNT(booking_id) AS total_completed,
    AVG(total_price) AS average_revenue
FROM 
    Bookings
WHERE 
    status = 'COMPLETED'
GROUP BY 
    hotel_id
HAVING 
    COUNT(booking_id) >= 50 
    AND AVG(total_price) > 3000000; 