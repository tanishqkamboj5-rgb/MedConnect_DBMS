-- MEDCONNECT DBMS PHASE 4
-- MySQL 8.0
-- Prerequisite: Run Phase-3/MedConnect_Phase3.sql first.
-- This file creates 2 cursor procedures, 2 operational stored procedures,
-- 2 functions and 2 triggers in the isolated MedConnect_DBMS_Viva schema.

USE MedConnect_DBMS_Viva;

DELIMITER //
CREATE PROCEDURE cur_completed_appointment_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_appointment_id INT;
    DECLARE v_patient_name VARCHAR(110);
    DECLARE v_doctor_name VARCHAR(110);
    DECLARE v_appointment_date DATE;
    DECLARE v_appointment_time TIME;

    DECLARE cur_appointments CURSOR FOR
        SELECT a.Appointment_ID,
               CONCAT(p.First_Name, ' ', p.Last_Name),
               CONCAT(d.First_Name, ' ', d.Last_Name),
               a.Appointment_Date, a.Appointment_Time
        FROM Appointment a
        JOIN Patient p ON p.Patient_ID = a.Patient_ID
        JOIN Doctor d ON d.Doctor_ID = a.Doctor_ID
        WHERE a.Status = 'Completed'
        ORDER BY a.Appointment_Date, a.Appointment_Time;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_completed_appointments;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_completed_appointments;
    CREATE TEMPORARY TABLE tmp_completed_appointments (
        Appointment_ID INT,
        Patient_Name VARCHAR(110),
        Doctor_Name VARCHAR(110),
        Appointment_Date DATE,
        Appointment_Time TIME
    );

    OPEN cur_appointments;
    read_loop: LOOP
        FETCH cur_appointments
        INTO v_appointment_id, v_patient_name, v_doctor_name,
             v_appointment_date, v_appointment_time;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO tmp_completed_appointments
        VALUES (v_appointment_id, v_patient_name, v_doctor_name,
                v_appointment_date, v_appointment_time);
    END LOOP;
    CLOSE cur_appointments;

    SELECT * FROM tmp_completed_appointments
    ORDER BY Appointment_Date, Appointment_Time;
    DROP TEMPORARY TABLE IF EXISTS tmp_completed_appointments;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE cur_active_nutrition_plan_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_plan_id INT;
    DECLARE v_plan_name VARCHAR(120);
    DECLARE v_patient_name VARCHAR(110);
    DECLARE v_nutritionist_name VARCHAR(110);
    DECLARE v_start_date DATE;
    DECLARE v_end_date DATE;

    DECLARE cur_plans CURSOR FOR
        SELECT np.Plan_ID, np.Plan_Name,
               CONCAT(p.First_Name, ' ', p.Last_Name),
               CONCAT(n.First_Name, ' ', n.Last_Name),
               np.Start_Date, np.End_Date
        FROM Nutrition_Plan np
        JOIN Patient p ON p.Patient_ID = np.Patient_ID
        JOIN Nutritionist n ON n.Nutritionist_ID = np.Nutritionist_ID
        WHERE np.Status = 'Active'
        ORDER BY np.Start_Date, np.Plan_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_active_plans;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_active_plans;
    CREATE TEMPORARY TABLE tmp_active_plans (
        Plan_ID INT,
        Plan_Name VARCHAR(120),
        Patient_Name VARCHAR(110),
        Nutritionist_Name VARCHAR(110),
        Start_Date DATE,
        End_Date DATE
    );

    OPEN cur_plans;
    read_loop: LOOP
        FETCH cur_plans
        INTO v_plan_id, v_plan_name, v_patient_name,
             v_nutritionist_name, v_start_date, v_end_date;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO tmp_active_plans
        VALUES (v_plan_id, v_plan_name, v_patient_name,
                v_nutritionist_name, v_start_date, v_end_date);
    END LOOP;
    CLOSE cur_plans;

    SELECT * FROM tmp_active_plans ORDER BY Start_Date, Plan_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_active_plans;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_record_appointment_payment(
    IN p_payment_id INT,
    IN p_appointment_id INT,
    IN p_payment_date DATE,
    IN p_amount DECIMAL(10,2),
    IN p_payment_method VARCHAR(30),
    IN p_payment_status VARCHAR(20),
    IN p_transaction_reference VARCHAR(120),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_appointment_count INT DEFAULT 0;
    DECLARE v_payment_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Payment was not recorded because validation or SQL failed.';
        RESIGNAL;
    END;

    START TRANSACTION;
    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be greater than zero.';
    END IF;
    IF p_payment_status NOT IN ('Pending','Paid','Failed','Refunded') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid payment status.';
    END IF;

    SELECT COUNT(*) INTO v_appointment_count
    FROM Appointment
    WHERE Appointment_ID = p_appointment_id;
    IF v_appointment_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Appointment does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_payment_count
    FROM Payment
    WHERE Appointment_ID = p_appointment_id;
    IF v_payment_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A payment already exists for this appointment.';
    END IF;

    INSERT INTO Payment
        (Payment_ID, Appointment_ID, Payment_Date, Amount,
         Payment_Method, Payment_Status, Transaction_Reference)
    VALUES
        (p_payment_id, p_appointment_id, p_payment_date, p_amount,
         p_payment_method, p_payment_status, p_transaction_reference);

    COMMIT;
    SET p_message = 'Payment recorded successfully.';
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_complete_expired_nutrition_plans(
    IN p_as_of_date DATE,
    OUT p_updated_rows INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_updated_rows = 0;
        RESIGNAL;
    END;

    IF p_as_of_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'The reference date cannot be NULL.';
    END IF;

    UPDATE Nutrition_Plan
    SET Status = 'Completed'
    WHERE Status = 'Active'
      AND End_Date IS NOT NULL
      AND End_Date < p_as_of_date;

    SET p_updated_rows = ROW_COUNT();
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION fn_patient_age(p_date_of_birth DATE)
RETURNS INT
NOT DETERMINISTIC
NO SQL
BEGIN
    IF p_date_of_birth IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Date of birth cannot be NULL.';
    END IF;
    IF p_date_of_birth > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Date of birth cannot be in the future.';
    END IF;
    RETURN TIMESTAMPDIFF(YEAR, p_date_of_birth, CURDATE());
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION fn_doctor_average_rating(p_doctor_id INT)
RETURNS DECIMAL(4,2)
READS SQL DATA
BEGIN
    DECLARE v_doctor_count INT DEFAULT 0;
    DECLARE v_average_rating DECIMAL(4,2) DEFAULT 0.00;

    IF p_doctor_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Doctor ID cannot be NULL.';
    END IF;

    SELECT COUNT(*) INTO v_doctor_count
    FROM Doctor
    WHERE Doctor_ID = p_doctor_id;
    IF v_doctor_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Doctor does not exist.';
    END IF;

    SELECT COALESCE(ROUND(AVG(Rating), 2), 0.00)
    INTO v_average_rating
    FROM Review
    WHERE Doctor_ID = p_doctor_id
      AND Review_Status = 'Published';

    RETURN v_average_rating;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_validate_medical_record_insert
BEFORE INSERT ON Medical_Record
FOR EACH ROW
BEGIN
    DECLARE v_appointment_status VARCHAR(20);
    DECLARE v_appointment_patient INT;
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = FALSE;

    SELECT Status, Patient_ID
    INTO v_appointment_status, v_appointment_patient
    FROM Appointment
    WHERE Appointment_ID = NEW.Appointment_ID;

    IF v_found = FALSE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Medical record requires an existing appointment.';
    END IF;
    IF v_appointment_status <> 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Medical record can be created only for a completed appointment.';
    END IF;
    IF NEW.Patient_ID <> v_appointment_patient THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Medical record patient must match the appointment patient.';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_prevent_confirmed_appointment_clash
BEFORE UPDATE ON Appointment
FOR EACH ROW
BEGIN
    DECLARE v_conflict_count INT DEFAULT 0;

    IF NEW.Status = 'Confirmed' THEN
        SELECT COUNT(*) INTO v_conflict_count
        FROM Appointment
        WHERE Doctor_ID = NEW.Doctor_ID
          AND Appointment_Date = NEW.Appointment_Date
          AND Appointment_Time = NEW.Appointment_Time
          AND Status = 'Confirmed'
          AND Appointment_ID <> OLD.Appointment_ID;

        IF v_conflict_count > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Doctor already has a confirmed appointment at this date and time.';
        END IF;
    END IF;
END //
DELIMITER ;

-- Verify the created objects.
SHOW PROCEDURE STATUS WHERE Db = 'MedConnect_DBMS_Viva';
SHOW FUNCTION STATUS WHERE Db = 'MedConnect_DBMS_Viva';
SHOW TRIGGERS FROM MedConnect_DBMS_Viva;
