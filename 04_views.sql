-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 04: Views
-- Demonstrates: Simple views, complex views with joins, aggregation views
-- ============================================================================
USE HospitalManagementSystem;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 1: Active Doctor Directory (with department info)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_DoctorDirectory AS
SELECT 
    d.doctor_id,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    d.specialization,
    dep.department_name,
    d.phone,
    d.email,
    d.hire_date,
    TIMESTAMPDIFF(YEAR, d.hire_date, CURDATE()) AS years_of_experience
FROM Doctors d
JOIN Departments dep ON d.department_id = dep.department_id
WHERE d.is_active = TRUE;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 2: Patient Full Profile (demographics + active conditions count)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_PatientProfile AS
SELECT 
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    p.date_of_birth,
    TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) AS age,
    p.gender,
    p.blood_group,
    p.phone,
    p.city,
    p.state,
    p.insurance_provider,
    p.registration_date,
    COUNT(DISTINCT mh.history_id) AS total_conditions,
    SUM(CASE WHEN mh.is_chronic = TRUE AND mh.is_resolved = FALSE THEN 1 ELSE 0 END) AS active_chronic_conditions
FROM Patients p
LEFT JOIN MedicalHistory mh ON p.patient_id = mh.patient_id
WHERE p.is_active = TRUE
GROUP BY p.patient_id;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 3: Today's Appointments Dashboard
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_TodayAppointments AS
SELECT 
    a.appointment_id,
    a.appointment_time,
    a.duration_minutes,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    p.phone AS patient_phone,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    d.specialization,
    dep.department_name,
    a.status,
    a.reason_for_visit
FROM Appointments a
JOIN Patients p   ON a.patient_id = p.patient_id
JOIN Doctors d    ON a.doctor_id  = d.doctor_id
JOIN Departments dep ON d.department_id = dep.department_id
WHERE a.appointment_date = CURDATE()
ORDER BY a.appointment_time;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 4: Currently Admitted Patients
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_CurrentAdmissions AS
SELECT 
    adm.admission_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    p.blood_group,
    CONCAT(d.first_name, ' ', d.last_name) AS attending_doctor,
    r.room_number,
    r.room_type,
    adm.admission_date,
    DATEDIFF(CURDATE(), adm.admission_date) AS days_admitted,
    adm.admission_reason,
    adm.diagnosis,
    r.daily_rate,
    (DATEDIFF(CURDATE(), adm.admission_date) * r.daily_rate) AS estimated_room_charges
FROM Admissions adm
JOIN Patients p ON adm.patient_id = p.patient_id
JOIN Doctors d  ON adm.doctor_id  = d.doctor_id
JOIN Rooms r    ON adm.room_id    = r.room_id
WHERE adm.status = 'Admitted';

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 5: Revenue Summary by Department
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_DepartmentRevenue AS
SELECT 
    dep.department_name,
    COUNT(DISTINCT adm.admission_id) AS total_admissions,
    COUNT(DISTINCT adm.patient_id)   AS unique_patients,
    SUM(b.net_amount)                AS total_revenue,
    AVG(b.net_amount)                AS avg_bill_amount,
    SUM(CASE WHEN b.payment_status = 'Pending' THEN b.net_amount ELSE 0 END) AS pending_revenue
FROM Billing b
JOIN Admissions adm ON b.admission_id = adm.admission_id
JOIN Doctors d      ON adm.doctor_id  = d.doctor_id
JOIN Departments dep ON d.department_id = dep.department_id
GROUP BY dep.department_name;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 6: Medication Inventory Alert (low stock / near expiry)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_MedicationAlerts AS
SELECT 
    medication_id,
    medication_name,
    generic_name,
    category,
    stock_quantity,
    reorder_level,
    expiry_date,
    DATEDIFF(expiry_date, CURDATE()) AS days_until_expiry,
    CASE
        WHEN stock_quantity <= reorder_level AND DATEDIFF(expiry_date, CURDATE()) <= 90 
            THEN 'CRITICAL: Low Stock + Expiring Soon'
        WHEN stock_quantity <= reorder_level 
            THEN 'WARNING: Low Stock'
        WHEN DATEDIFF(expiry_date, CURDATE()) <= 90 
            THEN 'WARNING: Expiring Soon'
        ELSE 'OK'
    END AS alert_status
FROM Medications
WHERE stock_quantity <= reorder_level 
   OR DATEDIFF(expiry_date, CURDATE()) <= 90;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 7: Doctor Workload Summary
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_DoctorWorkload AS
SELECT 
    d.doctor_id,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    d.specialization,
    dep.department_name,
    COUNT(DISTINCT CASE WHEN a.status = 'Scheduled' THEN a.appointment_id END) AS upcoming_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'Completed' THEN a.appointment_id END) AS completed_appointments,
    COUNT(DISTINCT CASE WHEN adm.status = 'Admitted' THEN adm.admission_id END) AS current_inpatients,
    COUNT(DISTINCT adm.admission_id) AS total_admissions_handled
FROM Doctors d
JOIN Departments dep ON d.department_id = dep.department_id
LEFT JOIN Appointments a  ON d.doctor_id = a.doctor_id
LEFT JOIN Admissions adm  ON d.doctor_id = adm.doctor_id
WHERE d.is_active = TRUE
GROUP BY d.doctor_id;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 8: Patient Lab History (latest results per test)
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_PatientLabHistory AS
SELECT 
    lr.result_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    lt.test_name,
    lt.test_category,
    lr.test_date,
    lr.result_value,
    lt.normal_range,
    lr.result_status,
    lr.remarks,
    CONCAT(d.first_name, ' ', d.last_name) AS ordered_by
FROM LabResults lr
JOIN Patients p  ON lr.patient_id = p.patient_id
JOIN LabTests lt ON lr.test_id    = lt.test_id
JOIN Doctors d   ON lr.doctor_id  = d.doctor_id
ORDER BY lr.test_date DESC;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 9: Room Occupancy Dashboard
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_RoomOccupancy AS
SELECT 
    r.room_id,
    r.room_number,
    r.room_type,
    r.floor_number,
    r.bed_count,
    r.daily_rate,
    r.is_available,
    dep.department_name,
    CONCAT(p.first_name, ' ', p.last_name) AS occupied_by,
    adm.admission_date AS occupied_since
FROM Rooms r
LEFT JOIN Departments dep ON r.department_id = dep.department_id
LEFT JOIN Admissions adm  ON r.room_id = adm.room_id AND adm.status = 'Admitted'
LEFT JOIN Patients p      ON adm.patient_id = p.patient_id;

-- ═══════════════════════════════════════════════════════════════════════════
-- VIEW 10: Comprehensive Billing Statement
-- ═══════════════════════════════════════════════════════════════════════════
CREATE OR REPLACE VIEW vw_BillingStatement AS
SELECT 
    b.bill_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    p.insurance_provider,
    p.insurance_policy_no,
    b.bill_date,
    b.room_charges,
    b.doctor_fees,
    b.medication_charges,
    b.lab_charges,
    b.other_charges,
    b.total_amount,
    b.discount_percent,
    b.tax_percent,
    b.net_amount,
    b.payment_status,
    b.payment_method,
    adm.admission_date,
    adm.discharge_date,
    DATEDIFF(COALESCE(adm.discharge_date, NOW()), adm.admission_date) AS length_of_stay
FROM Billing b
JOIN Patients p ON b.patient_id = p.patient_id
LEFT JOIN Admissions adm ON b.admission_id = adm.admission_id;

SELECT 'All 10 views created successfully!' AS Status;
