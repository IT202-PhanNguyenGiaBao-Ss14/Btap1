-- ==========================================
-- BÀI TẬP: SỰ CỐ DỜI LỊCH KHÁM VỀ QUÁ KHỨ
-- Đảm bảo bạn đang sử dụng đúng database
-- ==========================================
USE RikkeiClinicDB;

-- ------------------------------------------
-- PHẦN A: PHÂN TÍCH LỖI
-- ------------------------------------------

-- 1. Câu lệnh UPDATE để tái hiện lỗi dời lịch
-- Giả lập tiếp tân lùi lịch khám của appointment_id = 104 về tháng 1 năm ngoái
UPDATE Appointments 
SET appointment_date = '2025-01-15 08:30:00' 
WHERE appointment_id = 104;

/* 2. Giải thích nguyên nhân (Comment block):
- Sự khác biệt cốt lõi: OLD.appointment_date là dữ liệu thời gian hiện đang lưu trong hệ thống (trước khi sửa), còn NEW.appointment_date là thời gian mới do người dùng nhập vào để cập nhật.
- Tại sao lọt lỗi: Trigger cũ sử dụng logic "IF OLD.appointment_date < NOW()". Vì lịch khám cũ của bệnh nhân vốn đang ở mốc tương lai, nên điều kiện này luôn trả về kết quả SAI (FALSE). Do đó, trigger không kích hoạt báo lỗi và thản nhiên chấp nhận ghi đè giá trị NEW sai lệch vào database.
*/

-- ------------------------------------------
-- PHẦN B: SỬA CHỮA MÃ NGUỒN
-- ------------------------------------------

-- 1. Viết mã lệnh SQL để xóa (DROP) trigger cũ bị sai logic
DROP TRIGGER IF EXISTS PreventPastAppointments;

-- 2. Viết lại mã lệnh tạo mới (CREATE) trigger đúng logic
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Vá lỗi: Đổi OLD thành NEW để kiểm tra mốc thời gian chuẩn bị được cập nhật vào DB
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Không thể đặt hoặc dời lịch khám về một thời điểm trong quá khứ!';
    END IF;
END //

DELIMITER ;