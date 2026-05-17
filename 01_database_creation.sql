-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 01: Database & Table Creation
-- Demonstrates: Database Design, Constraints, Foreign Keys, ENUMs, CHECK
-- ============================================================================
CREATE DATABASE IF NOT EXISTS HospitalManagementSystem;
USE HospitalManagementSystem;

-- 1. DEPARTMENTS
CREATE TABLE Departments (
    department_id   INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    department_head VARCHAR(100),
    floor_number    INT,
    phone_extension VARCHAR(10),
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. DOCTORS
CREATE TABLE Doctors (
    doctor_id      INT PRIMARY KEY AUTO_INCREMENT,
    first_name     VARCHAR(50) NOT NULL,
    last_name      VARCHAR(50) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    department_id  INT NOT NULL,
    phone          VARCHAR(15) NOT NULL,
    email          VARCHAR(100) UNIQUE,
    license_number VARCHAR(50) NOT NULL UNIQUE,
    hire_date      DATE NOT NULL,
    salary         DECIMAL(12,2) NOT NULL CHECK (salary > 0),
    is_active      BOOLEAN DEFAULT TRUE,
    created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

-- 3. PATIENTS
CREATE TABLE Patients (
    patient_id             INT PRIMARY KEY AUTO_INCREMENT,
    first_name             VARCHAR(50) NOT NULL,
    last_name              VARCHAR(50) NOT NULL,
    date_of_birth          DATE NOT NULL,
    gender                 ENUM('Male','Female','Other') NOT NULL,
    blood_group            ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
    phone                  VARCHAR(15) NOT NULL,
    email                  VARCHAR(100),
    address                TEXT,
    city                   VARCHAR(50),
    state                  VARCHAR(50),
    zip_code               VARCHAR(10),
    emergency_contact_name VARCHAR(100),
    emergency_contact_phone VARCHAR(15),
    insurance_provider     VARCHAR(100),
    insurance_policy_no    VARCHAR(50),
    registration_date      DATE DEFAULT (CURRENT_DATE),
    is_active              BOOLEAN DEFAULT TRUE,
    created_at             DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at             DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 4. MEDICAL HISTORY
CREATE TABLE MedicalHistory (
    history_id        INT PRIMARY KEY AUTO_INCREMENT,
    patient_id        INT NOT NULL,
    condition_name    VARCHAR(200) NOT NULL,
    diagnosis_date    DATE NOT NULL,
    severity          ENUM('Mild','Moderate','Severe','Critical') DEFAULT 'Moderate',
    treatment_summary TEXT,
    is_chronic        BOOLEAN DEFAULT FALSE,
    is_resolved       BOOLEAN DEFAULT FALSE,
    resolved_date     DATE,
    notes             TEXT,
    created_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id) ON DELETE CASCADE
);

-- 5. ROOMS
CREATE TABLE Rooms (
    room_id       INT PRIMARY KEY AUTO_INCREMENT,
    room_number   VARCHAR(10) NOT NULL UNIQUE,
    room_type     ENUM('General','Semi-Private','Private','ICU','OT') NOT NULL,
    floor_number  INT NOT NULL,
    bed_count     INT NOT NULL DEFAULT 1,
    daily_rate    DECIMAL(10,2) NOT NULL CHECK (daily_rate >= 0),
    is_available  BOOLEAN DEFAULT TRUE,
    department_id INT,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

-- 6. APPOINTMENTS
CREATE TABLE Appointments (
    appointment_id   INT PRIMARY KEY AUTO_INCREMENT,
    patient_id       INT NOT NULL,
    doctor_id        INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    duration_minutes INT DEFAULT 30,
    status           ENUM('Scheduled','Completed','Cancelled','No-Show') DEFAULT 'Scheduled',
    reason_for_visit TEXT,
    notes            TEXT,
    created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);

-- 7. ADMISSIONS
CREATE TABLE Admissions (
    admission_id     INT PRIMARY KEY AUTO_INCREMENT,
    patient_id       INT NOT NULL,
    doctor_id        INT NOT NULL,
    room_id          INT NOT NULL,
    admission_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    discharge_date   DATETIME,
    admission_reason TEXT NOT NULL,
    diagnosis        TEXT,
    status           ENUM('Admitted','Discharged','Transferred','Deceased') DEFAULT 'Admitted',
    total_bill       DECIMAL(12,2) DEFAULT 0.00,
    insurance_claimed DECIMAL(12,2) DEFAULT 0.00,
    created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

-- 8. MEDICATIONS (Master)
CREATE TABLE Medications (
    medication_id   INT PRIMARY KEY AUTO_INCREMENT,
    medication_name VARCHAR(150) NOT NULL,
    generic_name    VARCHAR(150),
    category        VARCHAR(100),
    manufacturer    VARCHAR(100),
    unit_price      DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity  INT NOT NULL DEFAULT 0,
    reorder_level   INT DEFAULT 50,
    expiry_date     DATE,
    is_available    BOOLEAN DEFAULT TRUE,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 9. PRESCRIPTIONS
CREATE TABLE Prescriptions (
    prescription_id   INT PRIMARY KEY AUTO_INCREMENT,
    patient_id        INT NOT NULL,
    doctor_id         INT NOT NULL,
    admission_id      INT,
    prescription_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    notes             TEXT,
    created_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    FOREIGN KEY (admission_id) REFERENCES Admissions(admission_id)
);

-- 10. PRESCRIPTION DETAILS
CREATE TABLE PrescriptionDetails (
    detail_id       INT PRIMARY KEY AUTO_INCREMENT,
    prescription_id INT NOT NULL,
    medication_id   INT NOT NULL,
    dosage          VARCHAR(50) NOT NULL,
    frequency       VARCHAR(50) NOT NULL,
    duration_days   INT NOT NULL,
    quantity        INT NOT NULL,
    instructions    TEXT,
    FOREIGN KEY (prescription_id) REFERENCES Prescriptions(prescription_id) ON DELETE CASCADE,
    FOREIGN KEY (medication_id) REFERENCES Medications(medication_id)
);

-- 11. LAB TESTS (Master)
CREATE TABLE LabTests (
    test_id         INT PRIMARY KEY AUTO_INCREMENT,
    test_name       VARCHAR(150) NOT NULL,
    test_category   VARCHAR(100),
    normal_range    VARCHAR(100),
    unit_of_measure VARCHAR(50),
    test_cost       DECIMAL(10,2) NOT NULL CHECK (test_cost >= 0),
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 12. LAB RESULTS
CREATE TABLE LabResults (
    result_id     INT PRIMARY KEY AUTO_INCREMENT,
    patient_id    INT NOT NULL,
    doctor_id     INT NOT NULL,
    test_id       INT NOT NULL,
    admission_id  INT,
    test_date     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    result_value  VARCHAR(100),
    result_status ENUM('Normal','Abnormal','Critical','Pending') DEFAULT 'Pending',
    remarks       TEXT,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    FOREIGN KEY (test_id) REFERENCES LabTests(test_id),
    FOREIGN KEY (admission_id) REFERENCES Admissions(admission_id)
);

-- 13. BILLING
CREATE TABLE Billing (
    bill_id            INT PRIMARY KEY AUTO_INCREMENT,
    patient_id         INT NOT NULL,
    admission_id       INT,
    bill_date          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    room_charges       DECIMAL(12,2) DEFAULT 0.00,
    doctor_fees        DECIMAL(12,2) DEFAULT 0.00,
    medication_charges DECIMAL(12,2) DEFAULT 0.00,
    lab_charges        DECIMAL(12,2) DEFAULT 0.00,
    other_charges      DECIMAL(12,2) DEFAULT 0.00,
    total_amount       DECIMAL(12,2) GENERATED ALWAYS AS
        (room_charges + doctor_fees + medication_charges + lab_charges + other_charges) STORED,
    discount_percent   DECIMAL(5,2) DEFAULT 0.00,
    tax_percent        DECIMAL(5,2) DEFAULT 18.00,
    net_amount         DECIMAL(12,2),
    payment_status     ENUM('Pending','Partial','Paid','Refunded') DEFAULT 'Pending',
    payment_method     ENUM('Cash','Card','Insurance','UPI','Bank Transfer'),
    created_at         DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (admission_id) REFERENCES Admissions(admission_id)
);

-- 14. STAFF
CREATE TABLE Staff (
    staff_id      INT PRIMARY KEY AUTO_INCREMENT,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    role          ENUM('Nurse','Technician','Receptionist','Admin','Pharmacist') NOT NULL,
    department_id INT,
    phone         VARCHAR(15) NOT NULL,
    email         VARCHAR(100) UNIQUE,
    hire_date     DATE NOT NULL,
    salary        DECIMAL(12,2) NOT NULL CHECK (salary > 0),
    shift         ENUM('Morning','Afternoon','Night') DEFAULT 'Morning',
    is_active     BOOLEAN DEFAULT TRUE,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

-- 15. AUDIT LOG
CREATE TABLE AuditLog (
    log_id     INT PRIMARY KEY AUTO_INCREMENT,
    table_name VARCHAR(50) NOT NULL,
    operation  ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    record_id  INT NOT NULL,
    old_values JSON,
    new_values JSON,
    changed_by VARCHAR(100) DEFAULT (CURRENT_USER()),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 16. DOCTOR SCHEDULE
CREATE TABLE DoctorSchedule (
    schedule_id      INT PRIMARY KEY AUTO_INCREMENT,
    doctor_id        INT NOT NULL,
    day_of_week      ENUM('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') NOT NULL,
    start_time       TIME NOT NULL,
    end_time         TIME NOT NULL,
    max_appointments INT DEFAULT 20,
    is_available     BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id) ON DELETE CASCADE,
    UNIQUE (doctor_id, day_of_week),
    CHECK (end_time > start_time)
);

SELECT 'All 16 tables created successfully!' AS Status;
