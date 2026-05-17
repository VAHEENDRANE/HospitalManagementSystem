-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 06: Triggers
-- Demonstrates: BEFORE/AFTER triggers, audit logging, cascading updates
-- ============================================================================
USE HospitalManagementSystem;

DELIMITER $$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 1: Audit patient updates
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_Patient_AfterUpdate
AFTER UPDATE ON Patients
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (table_name, operation, record_id, old_values, new_values)
    VALUES (
        'Patients', 'UPDATE', OLD.patient_id,
        JSON_OBJECT('first_name', OLD.first_name, 'last_name', OLD.last_name,
                     'phone', OLD.phone, 'email', OLD.email, 'is_active', OLD.is_active),
        JSON_OBJECT('first_name', NEW.first_name, 'last_name', NEW.last_name,
                     'phone', NEW.phone, 'email', NEW.email, 'is_active', NEW.is_active)
    );
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 2: Auto-free room when admission status changes to Discharged
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_Admission_AfterUpdate
AFTER UPDATE ON Admissions
FOR EACH ROW
BEGIN
    -- If status changed to Discharged/Transferred, free the room
    IF NEW.status IN ('Discharged', 'Transferred', 'Deceased') 
       AND OLD.status = 'Admitted' THEN
        UPDATE Rooms SET is_available = TRUE WHERE room_id = OLD.room_id;
    END IF;
    
    -- Audit log
    INSERT INTO AuditLog (table_name, operation, record_id, old_values, new_values)
    VALUES (
        'Admissions', 'UPDATE', OLD.admission_id,
        JSON_OBJECT('status', OLD.status, 'total_bill', OLD.total_bill, 
                     'discharge_date', CAST(OLD.discharge_date AS CHAR)),
        JSON_OBJECT('status', NEW.status, 'total_bill', NEW.total_bill,
                     'discharge_date', CAST(NEW.discharge_date AS CHAR))
    );
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 3: Mark room unavailable on new admission
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_Admission_AfterInsert
AFTER INSERT ON Admissions
FOR EACH ROW
BEGIN
    UPDATE Rooms SET is_available = FALSE WHERE room_id = NEW.room_id;
    
    INSERT INTO AuditLog (table_name, operation, record_id, new_values)
    VALUES ('Admissions', 'INSERT', NEW.admission_id,
        JSON_OBJECT('patient_id', NEW.patient_id, 'doctor_id', NEW.doctor_id,
                     'room_id', NEW.room_id, 'status', NEW.status));
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 4: Decrease medication stock when prescription detail is added
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_PrescDetail_AfterInsert
AFTER INSERT ON PrescriptionDetails
FOR EACH ROW
BEGIN
    UPDATE Medications
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE medication_id = NEW.medication_id;
    
    -- Auto-mark unavailable if out of stock
    UPDATE Medications
    SET is_available = FALSE
    WHERE medication_id = NEW.medication_id AND stock_quantity <= 0;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 5: Validate appointment date is not in the past
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_Appointment_BeforeInsert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.appointment_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot book appointment in the past';
    END IF;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 6: Audit billing changes
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_Billing_AfterUpdate
AFTER UPDATE ON Billing
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (table_name, operation, record_id, old_values, new_values)
    VALUES (
        'Billing', 'UPDATE', OLD.bill_id,
        JSON_OBJECT('payment_status', OLD.payment_status, 'net_amount', OLD.net_amount,
                     'payment_method', OLD.payment_method),
        JSON_OBJECT('payment_status', NEW.payment_status, 'net_amount', NEW.net_amount,
                     'payment_method', NEW.payment_method)
    );
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 7: Prevent deleting active doctors
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_Doctor_BeforeDelete
BEFORE DELETE ON Doctors
FOR EACH ROW
BEGIN
    DECLARE v_active_admissions INT;
    
    SELECT COUNT(*) INTO v_active_admissions
    FROM Admissions WHERE doctor_id = OLD.doctor_id AND status = 'Admitted';
    
    IF v_active_admissions > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot delete doctor with active admissions';
    END IF;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGER 8: Auto-calculate net_amount on billing insert
-- ═══════════════════════════════════════════════════════════════════════════
CREATE TRIGGER trg_Billing_BeforeInsert
BEFORE INSERT ON Billing
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(12,2);
    SET v_total = NEW.room_charges + NEW.doctor_fees + NEW.medication_charges 
                  + NEW.lab_charges + NEW.other_charges;
    
    IF NEW.net_amount IS NULL THEN
        SET NEW.net_amount = ROUND(
            v_total * (1 - NEW.discount_percent / 100) * (1 + NEW.tax_percent / 100), 2
        );
    END IF;
END$$

DELIMITER ;

SELECT 'All 8 triggers created successfully!' AS Status;
