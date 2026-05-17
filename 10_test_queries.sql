-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 10: Sample Execution & Test Queries
-- Run these AFTER executing files 01–09 to verify everything works
-- ============================================================================
USE HospitalManagementSystem;

-- ══════════════════════════════════════════════
-- TEST 1: Call Stored Procedures
-- ══════════════════════════════════════════════

-- Register a new patient
CALL sp_RegisterPatient(
    'Aditya', 'Malhotra', '1993-07-15', 'Male', 'O+',
    '9111222333', 'aditya.m@mail.com', '99 MG Road', 'Pune', 'Maharashtra', '411001',
    'Renu Malhotra', '9111222444', 'Star Health', 'POL-NEW-001',
    @new_patient_id
);
SELECT @new_patient_id AS NewPatientID;

-- Search patients
CALL sp_SearchPatients('Kumar', NULL, NULL);
CALL sp_SearchPatients(NULL, 'O+', 'Mumbai');

-- Patient summary
CALL sp_PatientSummary(1);
CALL sp_PatientSummary(6);

-- Monthly revenue report
CALL sp_MonthlyRevenueReport(2024, 7);

-- Restock medication
CALL sp_RestockMedication(8, 200, '2027-06-30');

-- ══════════════════════════════════════════════
-- TEST 2: Query the Views
-- ══════════════════════════════════════════════

SELECT * FROM vw_DoctorDirectory;
SELECT * FROM vw_PatientProfile;
SELECT * FROM vw_CurrentAdmissions;
SELECT * FROM vw_DepartmentRevenue;
SELECT * FROM vw_MedicationAlerts;
SELECT * FROM vw_DoctorWorkload;
SELECT * FROM vw_RoomOccupancy;
SELECT * FROM vw_BillingStatement;
SELECT * FROM vw_PatientLabHistory;

-- ══════════════════════════════════════════════
-- TEST 3: Transaction Procedures
-- ══════════════════════════════════════════════

-- Process batch payment for patient 1
CALL txn_BatchPaymentProcessing(1, 'Card');

-- Process insurance claim
CALL txn_ProcessInsuranceClaim(5, 80000);

-- Bulk restock
CALL txn_BulkRestockMedications();

-- Reconcile a day's appointments
CALL txn_ReconcileAppointments('2024-06-01');

-- ══════════════════════════════════════════════
-- TEST 4: Verify Triggers (check audit log)
-- ══════════════════════════════════════════════

-- This update should trigger the patient audit log
UPDATE Patients SET phone = '9999999999' WHERE patient_id = 1;

-- Check audit log entries
SELECT * FROM AuditLog ORDER BY changed_at DESC LIMIT 10;

-- ══════════════════════════════════════════════
-- TEST 5: Ad-hoc Analytics Queries
-- ══════════════════════════════════════════════

-- Average length of stay by room type
SELECT 
    r.room_type,
    COUNT(*) AS total_stays,
    ROUND(AVG(DATEDIFF(COALESCE(adm.discharge_date, NOW()), adm.admission_date)), 1) AS avg_days,
    MAX(DATEDIFF(COALESCE(adm.discharge_date, NOW()), adm.admission_date)) AS max_days
FROM Admissions adm
JOIN Rooms r ON adm.room_id = r.room_id
GROUP BY r.room_type
ORDER BY avg_days DESC;

-- Insurance claim ratio
SELECT 
    p.insurance_provider,
    COUNT(*) AS total_admissions,
    SUM(adm.total_bill) AS total_billed,
    SUM(adm.insurance_claimed) AS total_claimed,
    ROUND(SUM(adm.insurance_claimed) / NULLIF(SUM(adm.total_bill), 0) * 100, 1) AS claim_pct
FROM Admissions adm
JOIN Patients p ON adm.patient_id = p.patient_id
WHERE adm.status = 'Discharged'
GROUP BY p.insurance_provider;

-- Blood group distribution
SELECT 
    blood_group,
    COUNT(*) AS patient_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Patients), 1) AS percentage
FROM Patients
WHERE blood_group IS NOT NULL
GROUP BY blood_group
ORDER BY patient_count DESC;

SELECT 'All test queries completed!' AS Status;
