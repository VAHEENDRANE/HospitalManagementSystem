-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM  07: Complex Queries
-- Demonstrates: JOINs, Subqueries, Window Functions, CTEs
-- ============================================================================
USE HospitalManagementSystem;

-- 
--   SECTION A: COMPLEX JOINS                                               
-- 

-- A1: Full patient visit history (all tables joined)
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS patient,
    dep.department_name,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor,
    a.appointment_date,
    a.status AS appt_status,
    adm.admission_date,
    adm.status AS adm_status,
    r.room_number,
    r.room_type
FROM Patients p
LEFT JOIN Appointments a  ON p.patient_id = a.patient_id
LEFT JOIN Doctors d       ON a.doctor_id  = d.doctor_id
LEFT JOIN Departments dep ON d.department_id = dep.department_id
LEFT JOIN Admissions adm  ON p.patient_id = adm.patient_id AND d.doctor_id = adm.doctor_id
LEFT JOIN Rooms r         ON adm.room_id  = r.room_id
ORDER BY p.last_name, a.appointment_date DESC;

-- A2: Doctors who have never had an admission (LEFT JOIN + IS NULL)
SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    d.specialization,
    dep.department_name
FROM Doctors d
JOIN Departments dep ON d.department_id = dep.department_id
LEFT JOIN Admissions adm ON d.doctor_id = adm.doctor_id
WHERE adm.admission_id IS NULL;

-- A3: Self-join  Patients from the same city
SELECT 
    CONCAT(p1.first_name, ' ', p1.last_name) AS patient_1,
    CONCAT(p2.first_name, ' ', p2.last_name) AS patient_2,
    p1.city
FROM Patients p1
JOIN Patients p2 ON p1.city = p2.city AND p1.patient_id < p2.patient_id
ORDER BY p1.city;

-- A4: Cross join  All possible doctor-room assignments for ICU
SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS doctor,
    d.specialization,
    r.room_number
FROM Doctors d
CROSS JOIN Rooms r
WHERE r.room_type = 'ICU' AND d.department_id = 10;

-- 
--   SECTION B: SUBQUERIES                                                  
-- 

-- B1: Patients with above-average number of appointments (correlated subquery)
SELECT 
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    (SELECT COUNT(*) FROM Appointments a WHERE a.patient_id = p.patient_id) AS appt_count
FROM Patients p
WHERE (SELECT COUNT(*) FROM Appointments a WHERE a.patient_id = p.patient_id)
      > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM Appointments GROUP BY patient_id) AS sub);

-- B2: Most expensive admission per department
SELECT 
    dep.department_name,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    adm.total_bill
FROM Admissions adm
JOIN Doctors d ON adm.doctor_id = d.doctor_id
JOIN Departments dep ON d.department_id = dep.department_id
JOIN Patients p ON adm.patient_id = p.patient_id
WHERE adm.total_bill = (
    SELECT MAX(a2.total_bill)
    FROM Admissions a2
    JOIN Doctors d2 ON a2.doctor_id = d2.doctor_id
    WHERE d2.department_id = d.department_id
);

-- B3: Medications never prescribed (EXISTS anti-pattern)
SELECT m.medication_name, m.generic_name, m.category
FROM Medications m
WHERE NOT EXISTS (
    SELECT 1 FROM PrescriptionDetails pd WHERE pd.medication_id = m.medication_id
);

-- B4: Doctors earning more than the average salary of their department
SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS doctor,
    d.salary,
    dep.department_name,
    (SELECT AVG(d2.salary) FROM Doctors d2 WHERE d2.department_id = d.department_id) AS dept_avg_salary
FROM Doctors d
JOIN Departments dep ON d.department_id = dep.department_id
WHERE d.salary > (
    SELECT AVG(d2.salary) FROM Doctors d2 WHERE d2.department_id = d.department_id
);

-- 
--   SECTION C: WINDOW FUNCTIONS                                            
-- 

-- C1: Rank doctors by total revenue generated
WITH DoctorRevenue AS (
    SELECT 
        CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
        dep.department_name,
        SUM(adm.total_bill) AS total_revenue
    FROM Admissions adm
    JOIN Doctors d ON adm.doctor_id = d.doctor_id
    JOIN Departments dep ON d.department_id = dep.department_id
    GROUP BY d.doctor_id, d.first_name, d.last_name, dep.department_name
)
SELECT 
    doctor_name,
    department_name,
    total_revenue,
    RANK()         OVER (ORDER BY total_revenue DESC) AS `revenue_rank`,
    DENSE_RANK()   OVER (ORDER BY total_revenue DESC) AS `dense_rank`,
    PERCENT_RANK() OVER (ORDER BY total_revenue DESC) AS `pct_rank`
FROM DoctorRevenue;

-- C2: Running total of bills per patient
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    b.bill_date,
    b.net_amount,
    SUM(b.net_amount) OVER (PARTITION BY p.patient_id ORDER BY b.bill_date) AS running_total,
    COUNT(*)           OVER (PARTITION BY p.patient_id ORDER BY b.bill_date) AS bill_number
FROM Billing b
JOIN Patients p ON b.patient_id = p.patient_id
ORDER BY p.patient_id, b.bill_date;

-- C3: Patient lab results with previous value comparison (LAG)
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS patient,
    lt.test_name,
    lr.test_date,
    lr.result_value AS current_value,
    LAG(lr.result_value)  OVER (PARTITION BY lr.patient_id, lr.test_id ORDER BY lr.test_date) AS previous_value,
    LEAD(lr.result_value) OVER (PARTITION BY lr.patient_id, lr.test_id ORDER BY lr.test_date) AS next_value,
    lr.result_status
FROM LabResults lr
JOIN Patients p  ON lr.patient_id = p.patient_id
JOIN LabTests lt ON lr.test_id    = lt.test_id
ORDER BY lr.patient_id, lt.test_name, lr.test_date;

-- C4: Department salary distribution with NTILE
SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS doctor,
    dep.department_name,
    d.salary,
    NTILE(4) OVER (ORDER BY d.salary DESC) AS salary_quartile,
    d.salary - AVG(d.salary) OVER () AS diff_from_overall_avg,
    FIRST_VALUE(CONCAT(d.first_name,' ',d.last_name)) 
        OVER (PARTITION BY d.department_id ORDER BY d.salary DESC) AS highest_paid_in_dept
FROM Doctors d
JOIN Departments dep ON d.department_id = dep.department_id;

-- C5: Row numbering  assign unique row numbers to appointments per doctor
SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS doctor,
    CONCAT(p.first_name, ' ', p.last_name) AS patient,
    a.appointment_date,
    a.status,
    ROW_NUMBER() OVER (PARTITION BY a.doctor_id ORDER BY a.appointment_date) AS appt_sequence
FROM Appointments a
JOIN Doctors d  ON a.doctor_id  = d.doctor_id
JOIN Patients p ON a.patient_id = p.patient_id;

-- 
--   SECTION D: COMMON TABLE EXPRESSIONS (CTEs)                             
-- 

-- D1: Multi-level CTE  Department performance dashboard
WITH DeptAdmissions AS (
    SELECT 
        d.department_id,
        dep.department_name,
        COUNT(adm.admission_id) AS total_admissions,
        SUM(adm.total_bill)     AS total_revenue
    FROM Admissions adm
    JOIN Doctors d ON adm.doctor_id = d.doctor_id
    JOIN Departments dep ON d.department_id = dep.department_id
    GROUP BY d.department_id
),
DeptDoctors AS (
    SELECT department_id, COUNT(*) AS doctor_count, AVG(salary) AS avg_salary
    FROM Doctors WHERE is_active = TRUE GROUP BY department_id
),
DeptStaff AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM Staff WHERE is_active = TRUE GROUP BY department_id
)
SELECT 
    da.department_name,
    da.total_admissions,
    da.total_revenue,
    dd.doctor_count,
    dd.avg_salary AS avg_doctor_salary,
    ds.staff_count,
    ROUND(da.total_revenue / NULLIF(dd.doctor_count, 0), 2) AS revenue_per_doctor
FROM DeptAdmissions da
LEFT JOIN DeptDoctors dd ON da.department_id = dd.department_id
LEFT JOIN DeptStaff ds   ON da.department_id = ds.department_id
ORDER BY da.total_revenue DESC;

-- D2: Recursive CTE  Generate a date series for appointment analysis
WITH RECURSIVE DateSeries AS (
    SELECT DATE('2024-06-01') AS report_date
    UNION ALL
    SELECT DATE_ADD(report_date, INTERVAL 1 DAY)
    FROM DateSeries
    WHERE report_date < '2024-06-30'
)
SELECT 
    ds.report_date,
    DAYNAME(ds.report_date) AS day_name,
    COUNT(a.appointment_id) AS appointments_count,
    COUNT(CASE WHEN a.status = 'Completed' THEN 1 END) AS completed,
    COUNT(CASE WHEN a.status = 'Cancelled' THEN 1 END) AS cancelled
FROM DateSeries ds
LEFT JOIN Appointments a ON ds.report_date = a.appointment_date
GROUP BY ds.report_date
ORDER BY ds.report_date;

-- D3: CTE  Patients with critical lab results who are currently admitted
WITH CriticalPatients AS (
    SELECT DISTINCT lr.patient_id
    FROM LabResults lr
    WHERE lr.result_status = 'Critical'
),
AdmittedPatients AS (
    SELECT patient_id, admission_id, room_id, doctor_id
    FROM Admissions WHERE status = 'Admitted'
)
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    CONCAT(d.first_name, ' ', d.last_name) AS attending_doctor,
    r.room_number,
    r.room_type,
    GROUP_CONCAT(DISTINCT lt.test_name ORDER BY lt.test_name SEPARATOR ', ') AS critical_tests
FROM CriticalPatients cp
JOIN AdmittedPatients ap ON cp.patient_id = ap.patient_id
JOIN Patients p  ON cp.patient_id = p.patient_id
JOIN Doctors d   ON ap.doctor_id  = d.doctor_id
JOIN Rooms r     ON ap.room_id    = r.room_id
JOIN LabResults lr ON cp.patient_id = lr.patient_id AND lr.result_status = 'Critical'
JOIN LabTests lt   ON lr.test_id    = lt.test_id
GROUP BY cp.patient_id, p.first_name, p.last_name, d.first_name, d.last_name, r.room_number, r.room_type;

-- D4: CTE with Window Function  Top 2 highest bills per department
WITH RankedBills AS (
    SELECT 
        dep.department_name,
        CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
        b.net_amount,
        ROW_NUMBER() OVER (PARTITION BY dep.department_id ORDER BY b.net_amount DESC) AS rn
    FROM Billing b
    JOIN Patients p    ON b.patient_id  = p.patient_id
    JOIN Admissions adm ON b.admission_id = adm.admission_id
    JOIN Doctors d     ON adm.doctor_id  = d.doctor_id
    JOIN Departments dep ON d.department_id = dep.department_id
)
SELECT department_name, patient_name, net_amount
FROM RankedBills
WHERE rn <= 2;

SELECT 'All complex queries executed successfully!' AS Status;

