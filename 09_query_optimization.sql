-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 09: Query Optimization & Performance
-- Demonstrates: EXPLAIN, query tuning, optimizer hints, profiling
-- ============================================================================
USE HospitalManagementSystem;

-- ╔═══════════════════════════════════════════════════════════════════════════╗
-- ║  ANALYZE TABLES (update index statistics)                               ║
-- ╚═══════════════════════════════════════════════════════════════════════════╝

ANALYZE TABLE Patients;
ANALYZE TABLE Appointments;
ANALYZE TABLE Admissions;
ANALYZE TABLE Billing;
ANALYZE TABLE LabResults;
ANALYZE TABLE Medications;

-- ╔═══════════════════════════════════════════════════════════════════════════╗
-- ║  EXPLAIN PLAN EXAMPLES — understanding query execution                  ║
-- ╚═══════════════════════════════════════════════════════════════════════════╝

-- Q1: EXPLAIN a basic filtered query (should use idx_patient_name)
EXPLAIN
SELECT patient_id, first_name, last_name, phone
FROM Patients
WHERE last_name = 'Kumar';

-- Q2: EXPLAIN a join query (should use indexes on FKs)
EXPLAIN
SELECT a.appointment_id, p.first_name, d.first_name, a.appointment_date
FROM Appointments a
JOIN Patients p ON a.patient_id = p.patient_id
JOIN Doctors d ON a.doctor_id = d.doctor_id
WHERE a.appointment_date = '2024-06-01';

-- Q3: EXPLAIN ANALYZE — actual execution metrics
EXPLAIN ANALYZE
SELECT dep.department_name, COUNT(*) AS admission_count
FROM Admissions adm
JOIN Doctors d ON adm.doctor_id = d.doctor_id
JOIN Departments dep ON d.department_id = dep.department_id
WHERE adm.status = 'Discharged'
GROUP BY dep.department_name;

-- ╔═══════════════════════════════════════════════════════════════════════════╗
-- ║  OPTIMIZED vs UNOPTIMIZED QUERY COMPARISONS                            ║
-- ╚═══════════════════════════════════════════════════════════════════════════╝

-- ── Example 1: Avoid SELECT * ───────────────────────────────────────────────

-- BAD: Fetches all columns including TEXT fields
-- SELECT * FROM Patients WHERE city = 'Mumbai';

-- GOOD: Select only needed columns (covered by index)
SELECT patient_id, first_name, last_name, phone
FROM Patients
WHERE city = 'Mumbai';

-- ── Example 2: Use EXISTS instead of IN for correlated checks ───────────────

-- BAD (uses IN with subquery — evaluates entire subquery):
-- SELECT * FROM Patients p
-- WHERE p.patient_id IN (SELECT patient_id FROM Admissions WHERE status = 'Admitted');

-- GOOD (EXISTS short-circuits):
SELECT p.patient_id, p.first_name, p.last_name
FROM Patients p
WHERE EXISTS (
    SELECT 1 FROM Admissions a 
    WHERE a.patient_id = p.patient_id AND a.status = 'Admitted'
);

-- ── Example 3: Avoid functions on indexed columns in WHERE ──────────────────

-- BAD: Function on column prevents index usage
-- SELECT * FROM Appointments WHERE YEAR(appointment_date) = 2024;

-- GOOD: Use range comparison (index-friendly)
SELECT appointment_id, patient_id, appointment_date
FROM Appointments
WHERE appointment_date >= '2024-01-01' AND appointment_date < '2025-01-01';

-- ── Example 4: Use UNION ALL instead of UNION when duplicates OK ────────────

-- Combines doctors and staff contact lists (no dedup overhead)
SELECT first_name, last_name, phone, 'Doctor' AS role FROM Doctors WHERE is_active = TRUE
UNION ALL
SELECT first_name, last_name, phone, role FROM Staff WHERE is_active = TRUE;

-- ── Example 5: Optimized aggregation with conditional sum ───────────────────

-- Single-pass aggregation instead of multiple queries
SELECT 
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed,
    SUM(CASE WHEN status = 'Scheduled' THEN 1 ELSE 0 END) AS scheduled,
    SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
    SUM(CASE WHEN status = 'No-Show'   THEN 1 ELSE 0 END) AS no_show
FROM Appointments;

-- ╔═══════════════════════════════════════════════════════════════════════════╗
-- ║  INDEX USAGE VERIFICATION                                               ║
-- ╚═══════════════════════════════════════════════════════════════════════════╝

-- Show all indexes on key tables
SHOW INDEX FROM Patients;
SHOW INDEX FROM Appointments;
SHOW INDEX FROM Admissions;
SHOW INDEX FROM Billing;

-- Check for unused indexes (MySQL 8.0+)
SELECT 
    object_schema AS db_name,
    object_name AS table_name,
    index_name,
    count_star AS total_uses
FROM performance_schema.table_io_waits_summary_by_index_usage
WHERE object_schema = 'HospitalManagementSystem'
  AND index_name IS NOT NULL
ORDER BY count_star ASC;

SELECT 'Query optimization examples executed successfully!' AS Status;
