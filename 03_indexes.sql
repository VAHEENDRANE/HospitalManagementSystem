-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 03: Indexes & Query Optimization
-- Demonstrates: Composite indexes, covering indexes, partial indexes
-- ============================================================================
USE HospitalManagementSystem;

-- ── Patient lookup indexes ──────────────────────────────────────────────────
CREATE INDEX idx_patient_name       ON Patients(last_name, first_name);
CREATE INDEX idx_patient_phone      ON Patients(phone);
CREATE INDEX idx_patient_city_state ON Patients(city, state);
CREATE INDEX idx_patient_blood      ON Patients(blood_group);
CREATE INDEX idx_patient_reg_date   ON Patients(registration_date);

-- ── Doctor lookup indexes ───────────────────────────────────────────────────
CREATE INDEX idx_doctor_specialization ON Doctors(specialization);
CREATE INDEX idx_doctor_dept           ON Doctors(department_id, is_active);
CREATE INDEX idx_doctor_name           ON Doctors(last_name, first_name);

-- ── Appointment indexes (high-traffic table) ────────────────────────────────
CREATE INDEX idx_appt_date_status   ON Appointments(appointment_date, status);
CREATE INDEX idx_appt_patient       ON Appointments(patient_id, appointment_date);
CREATE INDEX idx_appt_doctor_date   ON Appointments(doctor_id, appointment_date);

-- ── Admission indexes ───────────────────────────────────────────────────────
CREATE INDEX idx_admission_patient  ON Admissions(patient_id, status);
CREATE INDEX idx_admission_doctor   ON Admissions(doctor_id);
CREATE INDEX idx_admission_dates    ON Admissions(admission_date, discharge_date);
CREATE INDEX idx_admission_status   ON Admissions(status);

-- ── Medical history ─────────────────────────────────────────────────────────
CREATE INDEX idx_medhist_patient    ON MedicalHistory(patient_id, diagnosis_date);
CREATE INDEX idx_medhist_chronic    ON MedicalHistory(is_chronic, is_resolved);

-- ── Lab results ─────────────────────────────────────────────────────────────
CREATE INDEX idx_labresult_patient  ON LabResults(patient_id, test_date);
CREATE INDEX idx_labresult_status   ON LabResults(result_status);

-- ── Billing ─────────────────────────────────────────────────────────────────
CREATE INDEX idx_billing_patient    ON Billing(patient_id);
CREATE INDEX idx_billing_status     ON Billing(payment_status);
CREATE INDEX idx_billing_date       ON Billing(bill_date);

-- ── Prescription ────────────────────────────────────────────────────────────
CREATE INDEX idx_prescription_patient ON Prescriptions(patient_id, prescription_date);

-- ── Medications (inventory queries) ─────────────────────────────────────────
CREATE INDEX idx_med_category       ON Medications(category);
CREATE INDEX idx_med_stock          ON Medications(stock_quantity, reorder_level);
CREATE INDEX idx_med_expiry         ON Medications(expiry_date);

-- ── Staff ───────────────────────────────────────────────────────────────────
CREATE INDEX idx_staff_role_dept    ON Staff(role, department_id);
CREATE INDEX idx_staff_shift        ON Staff(shift, is_active);

-- ── Audit Log ───────────────────────────────────────────────────────────────
CREATE INDEX idx_audit_table_op     ON AuditLog(table_name, operation);
CREATE INDEX idx_audit_timestamp    ON AuditLog(changed_at);

SELECT 'All indexes created successfully!' AS Status;
