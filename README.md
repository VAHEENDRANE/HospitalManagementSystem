# 🏥 Advanced SQL Project — Hospital Management System

A comprehensive, production-grade **Hospital Management System** built entirely in SQL (MySQL 8.0+).  
This project demonstrates mastery of advanced SQL concepts across **10 structured modules**.

---

## 📁 Project Structure

| # | File | Concepts Demonstrated |
|---|------|----------------------|
| 01 | `01_database_creation.sql` | Database design, normalization, constraints, ENUMs, CHECK, foreign keys, generated columns |
| 02 | `02_seed_data.sql` | Realistic sample data (12 patients, 12 doctors, 10 departments, etc.) |
| 03 | `03_indexes.sql` | Composite indexes, covering indexes, strategic index placement for optimization |
| 04 | `04_views.sql` | 10 views — dashboards, profiles, alerts, revenue reports, room occupancy |
| 05 | `05_stored_procedures.sql` | 8 procedures — registration, booking, admission, discharge, search, reporting |
| 06 | `06_triggers.sql` | 8 triggers — audit logging, inventory management, validation, cascading updates |
| 07 | `07_complex_queries.sql` | JOINs (LEFT, SELF, CROSS), subqueries, window functions, CTEs (recursive + multi-level) |
| 08 | `08_transactions.sql` | 6 transaction procedures — SAVEPOINTs, ROLLBACK, SERIALIZABLE isolation, batch ops |
| 09 | `09_query_optimization.sql` | EXPLAIN plans, optimized vs unoptimized comparisons, index verification |
| 10 | `10_test_queries.sql` | End-to-end test suite exercising all modules |

---

## 🗃️ Database Schema (16 Tables)

```
Departments ──┬── Doctors ──────── DoctorSchedule
              │       │
              │       ├── Appointments ◄── Patients
              │       │                      │
              │       ├── Admissions ◄───────┤
              │       │       │              │
              │       │       ├── Rooms      ├── MedicalHistory
              │       │       │              │
              │       ├── Prescriptions ◄────┤
              │       │       │              │
              │       │       └── PrescriptionDetails ── Medications
              │       │
              │       ├── LabResults ── LabTests
              │       │
              │       └── Billing
              │
              └── Staff

AuditLog (standalone — populated by triggers)
```

---

## 🔧 SQL Concepts Covered

### Database Design
- 3NF normalized schema with 16 interrelated tables
- Primary/foreign key constraints, CASCADE rules
- ENUM types, CHECK constraints, generated (computed) columns
- DEFAULT values using expressions (`CURRENT_TIMESTAMP`, `CURRENT_DATE`)

### Complex Queries & Joins
- **INNER JOIN** — Patient–Doctor–Appointment chains
- **LEFT JOIN** — Doctors with no admissions
- **SELF JOIN** — Patients from the same city
- **CROSS JOIN** — All possible doctor-room ICU assignments
- **Correlated subqueries** — Above-average appointment counts
- **EXISTS / NOT EXISTS** — Unprescribed medications

### Window Functions
- `RANK()`, `DENSE_RANK()`, `PERCENT_RANK()` — Doctor revenue ranking
- `ROW_NUMBER()` — Appointment sequencing per doctor
- `LAG()`, `LEAD()` — Lab result trend analysis
- `NTILE()` — Salary quartile distribution
- `SUM() OVER (PARTITION BY ... ORDER BY ...)` — Running bill totals
- `FIRST_VALUE()` — Highest-paid doctor per department

### Common Table Expressions (CTEs)
- Multi-level CTE — Department performance dashboard (3 CTEs joined)
- Recursive CTE — Date series generation for gap analysis
- CTE + Window Function — Top-N bills per department
- CTE with aggregation — Critical patients currently admitted

### Stored Procedures (8)
- Patient registration with `OUT` parameter
- Appointment booking with conflict detection
- Patient admission with room availability check
- Discharge with automated bill calculation
- Multi-result-set patient summary
- Monthly revenue `GROUP BY ... WITH ROLLUP`
- Flexible search with optional/nullable parameters
- Medication restocking with validation

### Triggers (8)
- `AFTER UPDATE` — Patient & billing audit logging (JSON)
- `AFTER INSERT` — Room auto-occupancy on admission
- `AFTER UPDATE` — Room auto-release on discharge
- `AFTER INSERT` — Medication stock auto-decrement
- `BEFORE INSERT` — Appointment date validation
- `BEFORE INSERT` — Auto-calculate billing net amount
- `BEFORE DELETE` — Prevent deleting doctors with active patients

### Views (10)
- Doctor directory, Patient profiles, Today's appointments
- Current admissions with estimated charges
- Department revenue summary
- Medication inventory alerts (low stock + expiry)
- Doctor workload dashboard
- Patient lab history, Room occupancy, Billing statements

### Transactions (6)
- Complete admission workflow with `SAVEPOINT` for partial rollback
- Batch payment processing (all-or-nothing)
- Atomic room transfer (free old → occupy new)
- End-of-day appointment reconciliation
- Bulk inventory restocking with safety checks
- Insurance claim processing with validation

### Indexing & Optimization
- 30+ strategic indexes (composite, covering)
- `EXPLAIN` and `EXPLAIN ANALYZE` demonstrations
- 5 optimized vs unoptimized query comparisons
- `performance_schema` index usage analysis

---

## 🚀 How to Run

### Prerequisites
- **MySQL 8.0+** (or MariaDB 10.5+)

### Execution Order
```sql
-- Run files in sequence:
SOURCE 01_database_creation.sql;
SOURCE 02_seed_data.sql;
SOURCE 03_indexes.sql;
SOURCE 04_views.sql;
SOURCE 05_stored_procedures.sql;
SOURCE 06_triggers.sql;
SOURCE 07_complex_queries.sql;   -- standalone queries, can view results
SOURCE 08_transactions.sql;
SOURCE 09_query_optimization.sql;
SOURCE 10_test_queries.sql;      -- verification suite
```

### Via command line
```bash
mysql -u root -p < 01_database_creation.sql
mysql -u root -p HospitalManagementSystem < 02_seed_data.sql
# ... repeat for each file
```

---

## 📊 Sample Output Highlights

**Doctor Workload View:**
| Doctor | Specialization | Upcoming | Completed | Inpatients |
|--------|---------------|----------|-----------|------------|
| Dr. Arjun Mehra | Interventional Cardiology | 1 | 3 | 1 |
| Dr. Vikram Reddy | Medical Oncology | 1 | 0 | 1 |

**Medication Alerts View:**
| Medication | Stock | Reorder Level | Alert |
|-----------|-------|---------------|-------|
| Salbutamol Inhaler | 480 | 50 | WARNING: Expiring Soon |

**Revenue by Department:**
| Department | Total Admissions | Revenue | Pending |
|-----------|-----------------|---------|---------|
| Cardiology | 2 | ₹215,462 | ₹0 |
| Emergency | 1 | ₹86,517 | ₹0 |

---

## 👤 Author

Advanced SQL Database Management Project  
Built as a demonstration of comprehensive SQL knowledge for academic/professional evaluation.

---

## 📝 License

This project is for educational purposes.
