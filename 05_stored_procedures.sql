-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 05: Stored Procedures
-- Demonstrates: IN/OUT params, cursors, error handling, conditional logic
-- ============================================================================
USE HospitalManagementSystem;

DELIMITER $$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 1: Register a New Patient
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_RegisterPatient(
    IN p_first_name VARCHAR(50),
    IN p_last_name  VARCHAR(50),
    IN p_dob        DATE,
    IN p_gender     VARCHAR(10),
    IN p_blood      VARCHAR(5),
    IN p_phone      VARCHAR(15),
    IN p_email      VARCHAR(100),
    IN p_address    TEXT,
    IN p_city       VARCHAR(50),
    IN p_state      VARCHAR(50),
    IN p_zip        VARCHAR(10),
    IN p_emg_name   VARCHAR(100),
    IN p_emg_phone  VARCHAR(15),
    IN p_insurance   VARCHAR(100),
    IN p_policy_no  VARCHAR(50),
    OUT p_patient_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error registering patient';
    END;
    
    START TRANSACTION;
    
    INSERT INTO Patients (
        first_name, last_name, date_of_birth, gender, blood_group,
        phone, email, address, city, state, zip_code,
        emergency_contact_name, emergency_contact_phone,
        insurance_provider, insurance_policy_no
    ) VALUES (
        p_first_name, p_last_name, p_dob, p_gender, p_blood,
        p_phone, p_email, p_address, p_city, p_state, p_zip,
        p_emg_name, p_emg_phone, p_insurance, p_policy_no
    );
    
    SET p_patient_id = LAST_INSERT_ID();
    COMMIT;
    
    SELECT CONCAT('Patient registered successfully. ID: ', p_patient_id) AS Result;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 2: Book an Appointment (with conflict checking)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_BookAppointment(
    IN p_patient_id INT,
    IN p_doctor_id  INT,
    IN p_date       DATE,
    IN p_time       TIME,
    IN p_reason     TEXT,
    OUT p_appt_id   INT
)
BEGIN
    DECLARE v_conflict_count INT;
    DECLARE v_is_available BOOLEAN;
    DECLARE v_day_name VARCHAR(10);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error booking appointment';
    END;
    
    -- Check doctor schedule availability for that day
    SET v_day_name = DAYNAME(p_date);
    
    SELECT is_available INTO v_is_available
    FROM DoctorSchedule
    WHERE doctor_id = p_doctor_id AND day_of_week = v_day_name
    LIMIT 1;
    
    IF v_is_available IS NULL OR v_is_available = FALSE THEN
        SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = 'Doctor is not available on this day';
    END IF;
    
    -- Check for time conflicts (30-min slots)
    SELECT COUNT(*) INTO v_conflict_count
    FROM Appointments
    WHERE doctor_id = p_doctor_id
      AND appointment_date = p_date
      AND status NOT IN ('Cancelled')
      AND ABS(TIMESTAMPDIFF(MINUTE, appointment_time, p_time)) < 30;
    
    IF v_conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = 'Time slot conflict. Choose another time.';
    END IF;
    
    START TRANSACTION;
    
    INSERT INTO Appointments (patient_id, doctor_id, appointment_date, appointment_time, reason_for_visit)
    VALUES (p_patient_id, p_doctor_id, p_date, p_time, p_reason);
    
    SET p_appt_id = LAST_INSERT_ID();
    COMMIT;
    
    SELECT CONCAT('Appointment booked. ID: ', p_appt_id) AS Result;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 3: Admit a Patient (with room availability check)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_AdmitPatient(
    IN p_patient_id INT,
    IN p_doctor_id  INT,
    IN p_room_id    INT,
    IN p_reason     TEXT,
    OUT p_admission_id INT
)
BEGIN
    DECLARE v_room_available BOOLEAN;
    DECLARE v_already_admitted INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error admitting patient';
    END;
    
    -- Check if patient is already admitted
    SELECT COUNT(*) INTO v_already_admitted
    FROM Admissions WHERE patient_id = p_patient_id AND status = 'Admitted';
    
    IF v_already_admitted > 0 THEN
        SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = 'Patient is already admitted';
    END IF;
    
    -- Check room availability
    SELECT is_available INTO v_room_available FROM Rooms WHERE room_id = p_room_id;
    
    IF v_room_available = FALSE THEN
        SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = 'Room is not available';
    END IF;
    
    START TRANSACTION;
    
    INSERT INTO Admissions (patient_id, doctor_id, room_id, admission_reason)
    VALUES (p_patient_id, p_doctor_id, p_room_id, p_reason);
    
    SET p_admission_id = LAST_INSERT_ID();
    
    -- Mark room as occupied
    UPDATE Rooms SET is_available = FALSE WHERE room_id = p_room_id;
    
    COMMIT;
    
    SELECT CONCAT('Patient admitted. Admission ID: ', p_admission_id) AS Result;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 4: Discharge a Patient (calculates final bill)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_DischargePatient(
    IN p_admission_id INT,
    IN p_diagnosis    TEXT
)
BEGIN
    DECLARE v_patient_id INT;
    DECLARE v_room_id INT;
    DECLARE v_days INT;
    DECLARE v_room_rate DECIMAL(10,2);
    DECLARE v_room_total DECIMAL(12,2);
    DECLARE v_med_total DECIMAL(12,2);
    DECLARE v_lab_total DECIMAL(12,2);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error discharging patient';
    END;
    
    -- Fetch admission details
    SELECT patient_id, room_id INTO v_patient_id, v_room_id
    FROM Admissions WHERE admission_id = p_admission_id AND status = 'Admitted';
    
    IF v_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Admission not found or already discharged';
    END IF;
    
    START TRANSACTION;
    
    -- Calculate length of stay
    SET v_days = GREATEST(DATEDIFF(NOW(), (SELECT admission_date FROM Admissions WHERE admission_id = p_admission_id)), 1);
    
    -- Room charges
    SELECT daily_rate INTO v_room_rate FROM Rooms WHERE room_id = v_room_id;
    SET v_room_total = v_days * v_room_rate;
    
    -- Medication charges
    SELECT COALESCE(SUM(pd.quantity * m.unit_price), 0) INTO v_med_total
    FROM Prescriptions pr
    JOIN PrescriptionDetails pd ON pr.prescription_id = pd.prescription_id
    JOIN Medications m ON pd.medication_id = m.medication_id
    WHERE pr.admission_id = p_admission_id;
    
    -- Lab charges
    SELECT COALESCE(SUM(lt.test_cost), 0) INTO v_lab_total
    FROM LabResults lr
    JOIN LabTests lt ON lr.test_id = lt.test_id
    WHERE lr.admission_id = p_admission_id;
    
    -- Update admission record
    UPDATE Admissions 
    SET discharge_date = NOW(),
        status = 'Discharged',
        diagnosis = p_diagnosis,
        total_bill = v_room_total + v_med_total + v_lab_total + 5000
    WHERE admission_id = p_admission_id;
    
    -- Free the room
    UPDATE Rooms SET is_available = TRUE WHERE room_id = v_room_id;
    
    -- Generate billing record
    INSERT INTO Billing (patient_id, admission_id, room_charges, doctor_fees, medication_charges, lab_charges, other_charges, net_amount)
    VALUES (v_patient_id, p_admission_id, v_room_total, 5000, v_med_total, v_lab_total, 0,
            ROUND((v_room_total + 5000 + v_med_total + v_lab_total) * 0.9 * 1.18, 2));
    
    COMMIT;
    
    SELECT 'Patient discharged and bill generated' AS Result,
           v_days AS DaysStayed,
           v_room_total AS RoomCharges,
           v_med_total AS MedicationCharges,
           v_lab_total AS LabCharges;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 5: Get Patient Complete Summary (uses cursor)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_PatientSummary(IN p_patient_id INT)
BEGIN
    -- Patient Demographics
    SELECT 
        CONCAT(first_name, ' ', last_name) AS Name,
        TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS Age,
        gender AS Gender,
        blood_group AS BloodGroup,
        phone AS Phone,
        insurance_provider AS Insurance
    FROM Patients WHERE patient_id = p_patient_id;
    
    -- Medical History
    SELECT condition_name, diagnosis_date, severity, is_chronic, is_resolved, treatment_summary
    FROM MedicalHistory WHERE patient_id = p_patient_id ORDER BY diagnosis_date DESC;
    
    -- Appointment History
    SELECT a.appointment_date, a.appointment_time, 
           CONCAT(d.first_name, ' ', d.last_name) AS Doctor,
           a.status, a.reason_for_visit
    FROM Appointments a JOIN Doctors d ON a.doctor_id = d.doctor_id
    WHERE a.patient_id = p_patient_id ORDER BY a.appointment_date DESC LIMIT 10;
    
    -- Admission History
    SELECT admission_date, discharge_date, admission_reason, diagnosis, status, total_bill
    FROM Admissions WHERE patient_id = p_patient_id ORDER BY admission_date DESC;
    
    -- Recent Lab Results
    SELECT lt.test_name, lr.test_date, lr.result_value, lt.normal_range, lr.result_status
    FROM LabResults lr JOIN LabTests lt ON lr.test_id = lt.test_id
    WHERE lr.patient_id = p_patient_id ORDER BY lr.test_date DESC LIMIT 10;
    
    -- Active Prescriptions
    SELECT m.medication_name, pd.dosage, pd.frequency, pd.duration_days, pd.instructions, pr.prescription_date
    FROM Prescriptions pr
    JOIN PrescriptionDetails pd ON pr.prescription_id = pd.prescription_id
    JOIN Medications m ON pd.medication_id = m.medication_id
    WHERE pr.patient_id = p_patient_id
    ORDER BY pr.prescription_date DESC LIMIT 15;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 6: Generate Monthly Revenue Report
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_MonthlyRevenueReport(
    IN p_year INT,
    IN p_month INT
)
BEGIN
    SELECT 
        dep.department_name,
        COUNT(DISTINCT b.bill_id) AS total_bills,
        SUM(b.net_amount) AS total_revenue,
        AVG(b.net_amount) AS avg_bill,
        SUM(CASE WHEN b.payment_status = 'Paid' THEN b.net_amount ELSE 0 END) AS collected,
        SUM(CASE WHEN b.payment_status IN ('Pending','Partial') THEN b.net_amount ELSE 0 END) AS outstanding
    FROM Billing b
    JOIN Admissions adm ON b.admission_id = adm.admission_id
    JOIN Doctors d ON adm.doctor_id = d.doctor_id
    JOIN Departments dep ON d.department_id = dep.department_id
    WHERE YEAR(b.bill_date) = p_year AND MONTH(b.bill_date) = p_month
    GROUP BY dep.department_name WITH ROLLUP;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 7: Search Patients (flexible search)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_SearchPatients(
    IN p_search_term VARCHAR(100),
    IN p_blood_group VARCHAR(5),
    IN p_city        VARCHAR(50)
)
BEGIN
    SELECT 
        patient_id,
        CONCAT(first_name, ' ', last_name) AS patient_name,
        TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age,
        gender, blood_group, phone, city, state
    FROM Patients
    WHERE is_active = TRUE
      AND (p_search_term IS NULL OR first_name LIKE CONCAT('%',p_search_term,'%')
           OR last_name LIKE CONCAT('%',p_search_term,'%')
           OR phone LIKE CONCAT('%',p_search_term,'%'))
      AND (p_blood_group IS NULL OR blood_group = p_blood_group)
      AND (p_city IS NULL OR city = p_city)
    ORDER BY last_name, first_name;
END$$

-- ═══════════════════════════════════════════════════════════════════════════
-- SP 8: Restock Medication
-- ═══════════════════════════════════════════════════════════════════════════
CREATE PROCEDURE sp_RestockMedication(
    IN p_medication_id INT,
    IN p_quantity      INT,
    IN p_new_expiry    DATE
)
BEGIN
    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be positive';
    END IF;
    
    UPDATE Medications
    SET stock_quantity = stock_quantity + p_quantity,
        expiry_date = CASE WHEN p_new_expiry > expiry_date THEN p_new_expiry ELSE expiry_date END,
        is_available = TRUE
    WHERE medication_id = p_medication_id;
    
    SELECT medication_name, stock_quantity AS new_stock, expiry_date
    FROM Medications WHERE medication_id = p_medication_id;
END$$

DELIMITER ;

SELECT 'All 8 stored procedures created successfully!' AS Status;
