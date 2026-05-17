-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 08: Transactions
-- Demonstrates: ACID properties, SAVEPOINT, ROLLBACK, isolation, error handling
-- ============================================================================
USE HospitalManagementSystem;

DELIMITER $$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRANSACTION 1: Complete Patient Admission Workflow
-- Registers patient → books appointment → admits → prescribes → orders labs
-- Uses SAVEPOINTs for partial rollback capability
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE txn_CompleteAdmissionWorkflow(
    IN p_patient_id  INT,
    IN p_doctor_id   INT,
    IN p_room_id     INT,
    IN p_reason      TEXT
)
BEGIN
    DECLARE v_admission_id INT;
    DECLARE v_prescription_id INT;
    DECLARE v_error BOOLEAN DEFAULT FALSE;
    
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_error = TRUE;
    
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    START TRANSACTION;
    
    -- Step 1: Create appointment record
    SAVEPOINT sp_appointment;
    INSERT INTO Appointments (patient_id, doctor_id, appointment_date, appointment_time, 
                              status, reason_for_visit)
    VALUES (p_patient_id, p_doctor_id, CURDATE(), CURTIME(), 'Completed', p_reason);
    
    IF v_error THEN
        ROLLBACK TO sp_appointment;
        SELECT 'Failed at appointment creation' AS Error;
        ROLLBACK;
    END IF;
    
    -- Step 2: Admit patient
    SAVEPOINT sp_admission;
    INSERT INTO Admissions (patient_id, doctor_id, room_id, admission_reason)
    VALUES (p_patient_id, p_doctor_id, p_room_id, p_reason);
    SET v_admission_id = LAST_INSERT_ID();
    
    IF v_error THEN
        ROLLBACK TO sp_admission;
        SELECT 'Failed at admission' AS Error;
        ROLLBACK;
    END IF;
    
    -- Step 3: Create default prescription
    SAVEPOINT sp_prescription;
    INSERT INTO Prescriptions (patient_id, doctor_id, admission_id, notes)
    VALUES (p_patient_id, p_doctor_id, v_admission_id, 'Initial admission prescription');
    SET v_prescription_id = LAST_INSERT_ID();
    
    -- Default medications: Paracetamol + Pantoprazole
    INSERT INTO PrescriptionDetails (prescription_id, medication_id, dosage, frequency, duration_days, quantity, instructions)
    VALUES 
        (v_prescription_id, 7, '650mg', 'Three times daily', 5, 15, 'After meals'),
        (v_prescription_id, 5, '40mg',  'Once daily',        5,  5, 'Before breakfast');
    
    IF v_error THEN
        ROLLBACK TO sp_prescription;
        SELECT 'Failed at prescription — admission still valid' AS Warning;
        -- Don't rollback entire transaction, admission is still valid
    END IF;
    
    -- Step 4: Order basic lab tests (CBC + Blood Glucose)
    SAVEPOINT sp_labs;
    INSERT INTO LabResults (patient_id, doctor_id, test_id, admission_id, result_status)
    VALUES 
        (p_patient_id, p_doctor_id, 1, v_admission_id, 'Pending'),
        (p_patient_id, p_doctor_id, 2, v_admission_id, 'Pending');
    
    IF v_error THEN
        ROLLBACK TO sp_labs;
        SELECT 'Lab orders failed — rest of workflow intact' AS Warning;
    END IF;
    
    COMMIT;
    
    SELECT 'Complete admission workflow successful' AS Result,
           v_admission_id AS AdmissionID,
           v_prescription_id AS PrescriptionID;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRANSACTION 2: Batch Payment Processing
-- Processes multiple bills atomically — all succeed or all fail
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE txn_BatchPaymentProcessing(
    IN p_patient_id    INT,
    IN p_payment_method VARCHAR(20)
)
BEGIN
    DECLARE v_total_paid DECIMAL(12,2) DEFAULT 0;
    DECLARE v_bills_updated INT DEFAULT 0;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Payment processing failed — all changes rolled back' AS Error;
    END;
    
    START TRANSACTION;
    
    -- Update all pending bills for this patient
    UPDATE Billing
    SET payment_status = 'Paid',
        payment_method = p_payment_method
    WHERE patient_id = p_patient_id
      AND payment_status IN ('Pending', 'Partial');
    
    SET v_bills_updated = ROW_COUNT();
    
    -- Calculate total paid
    SELECT SUM(net_amount) INTO v_total_paid
    FROM Billing
    WHERE patient_id = p_patient_id AND payment_status = 'Paid';
    
    -- Validate — don't commit if nothing was updated
    IF v_bills_updated = 0 THEN
        ROLLBACK;
        SELECT 'No pending bills found for this patient' AS Info;
    ELSE
        COMMIT;
        SELECT CONCAT(v_bills_updated, ' bills paid successfully') AS Result,
               v_total_paid AS TotalAmountPaid;
    END IF;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRANSACTION 3: Transfer Patient Between Rooms
-- Atomic room swap: free old room + occupy new room + update admission
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE txn_TransferPatientRoom(
    IN p_admission_id INT,
    IN p_new_room_id  INT
)
BEGIN
    DECLARE v_old_room_id INT;
    DECLARE v_new_room_available BOOLEAN;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Room transfer failed — rolled back' AS Error;
    END;
    
    -- Verify new room is available
    SELECT is_available INTO v_new_room_available FROM Rooms WHERE room_id = p_new_room_id;
    IF v_new_room_available = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Target room is not available';
    END IF;
    
    -- Get current room
    SELECT room_id INTO v_old_room_id 
    FROM Admissions WHERE admission_id = p_admission_id AND status = 'Admitted';
    
    IF v_old_room_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Active admission not found';
    END IF;
    
    START TRANSACTION;
    
    -- Free old room
    UPDATE Rooms SET is_available = TRUE WHERE room_id = v_old_room_id;
    
    -- Occupy new room
    UPDATE Rooms SET is_available = FALSE WHERE room_id = p_new_room_id;
    
    -- Update admission record
    UPDATE Admissions SET room_id = p_new_room_id WHERE admission_id = p_admission_id;
    
    COMMIT;
    
    SELECT 'Patient transferred successfully' AS Result,
           v_old_room_id AS FromRoom,
           p_new_room_id AS ToRoom;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRANSACTION 4: End-of-Day Appointment Reconciliation
-- Marks no-show appointments & logs results — all or nothing
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE txn_ReconcileAppointments(IN p_date DATE)
BEGIN
    DECLARE v_no_shows INT DEFAULT 0;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Reconciliation failed — rolled back' AS Error;
    END;
    
    START TRANSACTION;
    
    -- Mark unattended scheduled appointments as No-Show
    UPDATE Appointments
    SET status = 'No-Show'
    WHERE appointment_date = p_date AND status = 'Scheduled';
    
    SET v_no_shows = ROW_COUNT();
    
    COMMIT;
    
    -- Summary
    SELECT 
        p_date AS ReconciliationDate,
        v_no_shows AS MarkedNoShow,
        (SELECT COUNT(*) FROM Appointments 
         WHERE appointment_date = p_date AND status = 'Completed') AS Completed,
        (SELECT COUNT(*) FROM Appointments 
         WHERE appointment_date = p_date AND status = 'Cancelled') AS Cancelled;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRANSACTION 5: Inventory Restocking with Validation
-- Atomic multi-medication restock with rollback on any invalid entry
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE txn_BulkRestockMedications()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Bulk restock failed — all changes rolled back' AS Error;
    END;
    
    START TRANSACTION;
    
    -- Restock all medications that are below reorder level
    UPDATE Medications
    SET stock_quantity = stock_quantity + (reorder_level * 2),
        is_available = TRUE
    WHERE stock_quantity <= reorder_level;
    
    -- Verify no stock went negative (safety check)
    IF EXISTS (SELECT 1 FROM Medications WHERE stock_quantity < 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Negative stock detected';
    END IF;
    
    COMMIT;
    
    SELECT 'Bulk restock completed' AS Result,
           (SELECT COUNT(*) FROM Medications WHERE stock_quantity > reorder_level) AS AdequateStock,
           (SELECT COUNT(*) FROM Medications WHERE stock_quantity <= reorder_level) AS StillLow;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- TRANSACTION 6: Insurance Claim Processing
-- Updates admission + billing atomically with validation
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE txn_ProcessInsuranceClaim(
    IN p_admission_id   INT,
    IN p_claimed_amount DECIMAL(12,2)
)
BEGIN
    DECLARE v_total_bill DECIMAL(12,2);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Insurance claim processing failed' AS Error;
    END;
    
    -- Get total bill
    SELECT total_bill INTO v_total_bill
    FROM Admissions WHERE admission_id = p_admission_id;
    
    IF p_claimed_amount > v_total_bill THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Claim amount exceeds total bill';
    END IF;
    
    START TRANSACTION;
    
    -- Update admission insurance claim
    UPDATE Admissions
    SET insurance_claimed = p_claimed_amount
    WHERE admission_id = p_admission_id;
    
    -- Update billing payment status
    UPDATE Billing
    SET payment_status = CASE 
            WHEN p_claimed_amount >= net_amount THEN 'Paid'
            ELSE 'Partial'
        END,
        payment_method = 'Insurance'
    WHERE admission_id = p_admission_id;
    
    COMMIT;
    
    SELECT 'Insurance claim processed' AS Result,
           v_total_bill AS TotalBill,
           p_claimed_amount AS ClaimedAmount,
           (v_total_bill - p_claimed_amount) AS PatientOwes;
END$$

DELIMITER ;

SELECT 'All 6 transaction procedures created successfully!' AS Status;
