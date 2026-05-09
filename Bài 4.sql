use rikkeiclinicdb;


-- check trùng lịch khám
DELIMITER //
CREATE TRIGGER preventDuplicateRegistration
BEFORE INSERT ON appointments
FOR EACH ROW 
BEGIN
	IF EXISTS (
		SELECT 1 
        FROM appointments
        WHERE doctor_id = NEW.doctor_id
			  AND appointment_date = NEW.appointment_date
			  AND status <> 'Cancelled'
    ) THEN
		SIGNAL SQLSTATE '45000'
        SET message_text = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này!';
	END IF;
END //
DELIMITER ;


-- Cập nhật thông tin chính ca khám đó
DELIMITER //
CREATE TRIGGER updateStatusAppointment
BEFORE UPDATE ON appointments
FOR EACH ROW 
BEGIN
	IF EXISTS (
		SELECT 1 
        FROM appointments
        WHERE doctor_id = NEW.doctor_id
			  AND appointment_date = NEW.appointment_date
              AND status <> 'Cancelled'
              AND appointment_id <> NEW.appointment_id
    ) THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này!';
	END IF;
END //
DELIMITER ;



-- Bảng ban đầu
SELECT * FROM appointments;

-- test thử dữ liệu
-- 1.Lịch mới  đưa vào khung giờ hoàn toàn trống
INSERT INTO appointments
VALUES (107, 1 , 102, '2026-06-10 12:00:00' , 'Pending' ); -- →  Thành công

-- 2.Lịch mới đưa vào khung giờ đang có ca 'Pending'  
INSERT INTO appointments
VALUES (109, 1 , 102, '2026-06-10 13:00:01' , 'Pending' ); -- -> Bị chặn & Báo lỗi

-- 3.Lịch mới đưa vào khung giờ đang có ca 'Cancelled' 
INSERT INTO appointments
VALUES (109, 1 , 102, '2026-06-10 14:00:01' , 'Cancelled' ); -- -> thành công

-- 4.Cập nhật trạng thái một ca khám từ 'Pending' sang 'Completed'
UPDATE appointments
SET status = 'Pending'
WHERE appointment_id = 107; -- -> thành công

