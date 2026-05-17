-- ============================================================================
-- HOSPITAL MANAGEMENT SYSTEM — 02: Seed / Sample Data
-- ============================================================================
USE HospitalManagementSystem;

-- ── Departments ─────────────────────────────────────────────────────────────
INSERT INTO Departments (department_name, department_head, floor_number, phone_extension) VALUES
('Cardiology',      'Dr. Mehra',     2, '2001'),
('Neurology',       'Dr. Iyer',      3, '3001'),
('Orthopedics',     'Dr. Kapoor',    1, '1001'),
('Pediatrics',      'Dr. Sharma',    2, '2002'),
('Oncology',        'Dr. Reddy',     4, '4001'),
('General Medicine','Dr. Gupta',     1, '1002'),
('Dermatology',     'Dr. Nair',      3, '3002'),
('ENT',             'Dr. Joshi',     2, '2003'),
('Gynecology',      'Dr. Kulkarni',  4, '4002'),
('Emergency',       'Dr. Verma',     1, '1003');

-- ── Doctors ─────────────────────────────────────────────────────────────────
INSERT INTO Doctors (first_name,last_name,specialization,department_id,phone,email,license_number,hire_date,salary) VALUES
('Arjun',  'Mehra',   'Interventional Cardiology',1,'9876543210','arjun.mehra@hosp.com',  'LIC-1001','2018-03-15',250000),
('Priya',  'Iyer',    'Neurophysiology',          2,'9876543211','priya.iyer@hosp.com',   'LIC-1002','2019-07-01',230000),
('Rahul',  'Kapoor',  'Joint Replacement',        3,'9876543212','rahul.kapoor@hosp.com', 'LIC-1003','2017-01-10',240000),
('Sneha',  'Sharma',  'Pediatric Surgery',        4,'9876543213','sneha.sharma@hosp.com', 'LIC-1004','2020-06-20',200000),
('Vikram', 'Reddy',   'Medical Oncology',         5,'9876543214','vikram.reddy@hosp.com', 'LIC-1005','2016-11-05',260000),
('Anita',  'Gupta',   'Internal Medicine',        6,'9876543215','anita.gupta@hosp.com',  'LIC-1006','2021-02-14',180000),
('Kiran',  'Nair',    'Cosmetic Dermatology',     7,'9876543216','kiran.nair@hosp.com',   'LIC-1007','2019-09-30',190000),
('Suresh', 'Joshi',   'Otology',                  8,'9876543217','suresh.joshi@hosp.com', 'LIC-1008','2018-05-22',195000),
('Deepa',  'Kulkarni','Obstetrics',               9,'9876543218','deepa.kulk@hosp.com',   'LIC-1009','2020-08-11',210000),
('Amit',   'Verma',   'Emergency Medicine',      10,'9876543219','amit.verma@hosp.com',   'LIC-1010','2015-04-01',270000),
('Ravi',   'Patel',   'Cardiac Surgery',          1,'9876543220','ravi.patel@hosp.com',   'LIC-1011','2017-12-01',255000),
('Neha',   'Singh',   'Neurosurgery',             2,'9876543221','neha.singh@hosp.com',   'LIC-1012','2020-03-15',235000);

-- ── Patients ────────────────────────────────────────────────────────────────
INSERT INTO Patients (first_name,last_name,date_of_birth,gender,blood_group,phone,email,address,city,state,zip_code,emergency_contact_name,emergency_contact_phone,insurance_provider,insurance_policy_no,registration_date) VALUES
('Aarav',  'Kumar',    '1985-04-12','Male',  'B+', '9000000001','aarav@mail.com',  '12 MG Road',       'Mumbai',    'Maharashtra','400001','Sunita Kumar',  '9000100001','Star Health','POL-001','2024-01-10'),
('Diya',   'Patel',    '1990-08-25','Female','A+', '9000000002','diya@mail.com',   '45 Park Street',   'Pune',      'Maharashtra','411001','Rajesh Patel',  '9000100002','ICICI Lombard','POL-002','2024-01-15'),
('Rohan',  'Deshmukh', '1978-12-03','Male',  'O+', '9000000003','rohan@mail.com',  '78 Lake View',     'Bangalore', 'Karnataka',  '560001','Meena Deshmukh','9000100003','HDFC Ergo','POL-003','2024-02-01'),
('Ishaan', 'Mehta',    '2015-06-18','Male',  'AB+','9000000004','ishaan.p@mail.com','23 Civil Lines',   'Delhi',     'Delhi',      '110001','Pooja Mehta',   '9000100004','Max Bupa','POL-004','2024-02-10'),
('Kavya',  'Rao',      '1995-11-30','Female','B-', '9000000005','kavya@mail.com',  '56 Jubilee Hills', 'Hyderabad', 'Telangana',  '500001','Sunil Rao',     '9000100005','Star Health','POL-005','2024-02-20'),
('Manish', 'Tiwari',   '1960-03-08','Male',  'A-', '9000000006','manish@mail.com', '90 Gandhi Nagar',  'Lucknow',   'UP',         '226001','Rita Tiwari',   '9000100006','Bajaj Allianz','POL-006','2024-03-01'),
('Priti',  'Jain',     '1988-07-22','Female','O-', '9000000007','priti@mail.com',  '34 Ring Road',     'Jaipur',    'Rajasthan',  '302001','Amit Jain',     '9000100007','HDFC Ergo','POL-007','2024-03-15'),
('Siddharth','Bose',   '2000-01-14','Male',  'B+', '9000000008','sid@mail.com',    '67 Salt Lake',     'Kolkata',   'West Bengal','700001','Anita Bose',    '9000100008','ICICI Lombard','POL-008','2024-03-20'),
('Nisha',  'Agarwal',  '1972-09-05','Female','A+', '9000000009','nisha@mail.com',  '11 Sector 15',     'Chandigarh','Punjab',     '160015','Rakesh Agarwal','9000100009','Max Bupa','POL-009','2024-04-01'),
('Aryan',  'Choudhury','2010-05-28','Male',  'O+', '9000000010','aryan.p@mail.com','22 Residency Rd',  'Chennai',   'Tamil Nadu', '600001','Neha Choudhury','9000100010','Star Health','POL-010','2024-04-10'),
('Meera',  'Saxena',   '1982-02-17','Female','AB-','9000000011','meera@mail.com',  '88 Banjara Hills', 'Hyderabad', 'Telangana',  '500034','Vivek Saxena',  '9000100011','Bajaj Allianz','POL-011','2024-04-15'),
('Raj',    'Malhotra', '1955-10-01','Male',  'A+', '9000000012','raj@mail.com',    '5 Connaught Place','Delhi',     'Delhi',      '110001','Suman Malhotra','9000100012','Star Health','POL-012','2024-05-01');

-- ── Medical History ─────────────────────────────────────────────────────────
INSERT INTO MedicalHistory (patient_id,condition_name,diagnosis_date,severity,treatment_summary,is_chronic,is_resolved) VALUES
(1, 'Hypertension',            '2020-05-10','Moderate','ACE inhibitors, lifestyle changes',TRUE,FALSE),
(1, 'Type 2 Diabetes',         '2021-03-22','Moderate','Metformin 500mg twice daily',TRUE,FALSE),
(2, 'Migraine',                '2022-01-15','Mild',    'Sumatriptan as needed',FALSE,FALSE),
(3, 'Knee Osteoarthritis',     '2019-08-20','Severe',  'Physical therapy, NSAIDs',TRUE,FALSE),
(4, 'Asthma',                  '2018-04-10','Mild',    'Inhaler PRN',TRUE,FALSE),
(5, 'Polycystic Ovary Syndrome','2023-06-01','Moderate','Hormonal therapy',TRUE,FALSE),
(6, 'Coronary Artery Disease', '2015-11-30','Critical','Angioplasty performed 2016',TRUE,FALSE),
(6, 'COPD',                    '2018-07-14','Severe',  'Bronchodilators, oxygen therapy',TRUE,FALSE),
(7, 'Iron Deficiency Anemia',  '2023-09-10','Mild',    'Iron supplements',FALSE,TRUE),
(9, 'Breast Cancer Stage II',  '2023-01-20','Severe',  'Chemotherapy + radiation',FALSE,FALSE),
(11,'Rheumatoid Arthritis',    '2020-11-05','Moderate','DMARDs, physiotherapy',TRUE,FALSE),
(12,'Prostate Enlargement',    '2022-06-18','Moderate','Alpha-blockers',TRUE,FALSE);

-- ── Rooms ───────────────────────────────────────────────────────────────────
INSERT INTO Rooms (room_number,room_type,floor_number,bed_count,daily_rate,is_available,department_id) VALUES
('G-101','General',      1,4, 1500.00,TRUE, 6),
('G-102','General',      1,4, 1500.00,TRUE, 6),
('S-201','Semi-Private',  2,2, 3500.00,TRUE, 1),
('S-202','Semi-Private',  2,2, 3500.00,FALSE,1),
('P-301','Private',       3,1, 7000.00,TRUE, 2),
('P-302','Private',       3,1, 7000.00,TRUE, 5),
('I-101','ICU',           1,1,15000.00,TRUE,10),
('I-102','ICU',           1,1,15000.00,FALSE,10),
('O-401','OT',            4,1,25000.00,TRUE, 3),
('G-201','General',       2,4, 1500.00,TRUE, 4);

-- ── Appointments ────────────────────────────────────────────────────────────
INSERT INTO Appointments (patient_id,doctor_id,appointment_date,appointment_time,status,reason_for_visit) VALUES
(1, 1, '2024-06-01','09:00:00','Completed','Routine cardiac checkup'),
(1, 1, '2024-07-15','09:30:00','Completed','Follow-up ECG'),
(2, 2, '2024-06-05','10:00:00','Completed','Severe headache evaluation'),
(3, 3, '2024-06-10','11:00:00','Completed','Knee pain assessment'),
(4, 4, '2024-06-15','09:00:00','Completed','Asthma follow-up'),
(5, 9, '2024-07-01','14:00:00','Completed','Gynecology consultation'),
(6, 1, '2024-07-10','10:00:00','Completed','Chest pain evaluation'),
(7, 6, '2024-07-20','11:30:00','Completed','General health checkup'),
(8, 10,'2024-08-01','08:00:00','Completed','Accident – emergency visit'),
(9, 5, '2024-08-10','15:00:00','Scheduled','Oncology follow-up'),
(10,4, '2024-08-15','09:30:00','Scheduled','Pediatric vaccination'),
(11,3, '2024-08-20','10:00:00','Scheduled','Joint pain review'),
(12,6, '2024-09-01','11:00:00','Scheduled','Prostate check'),
(1, 1, '2024-09-15','09:00:00','Scheduled','6-month cardiac review'),
(2, 7, '2024-09-20','14:00:00','Scheduled','Skin rash consultation');

-- ── Admissions ──────────────────────────────────────────────────────────────
INSERT INTO Admissions (patient_id,doctor_id,room_id,admission_date,discharge_date,admission_reason,diagnosis,status,total_bill,insurance_claimed) VALUES
(1, 1, 3, '2024-06-02 08:00:00','2024-06-06 10:00:00','Chest pain, suspected MI','Unstable Angina','Discharged',45000,30000),
(3, 3, 9, '2024-06-11 07:00:00','2024-06-14 16:00:00','Knee replacement surgery','Severe OA right knee','Discharged',185000,120000),
(6, 1, 8, '2024-07-10 12:00:00','2024-07-20 09:00:00','Acute chest pain, dyspnea','Acute MI, COPD exacerbation','Discharged',320000,200000),
(8, 10,7, '2024-08-01 02:00:00','2024-08-05 11:00:00','Road traffic accident','Fracture left femur, concussion','Discharged',95000,60000),
(9, 5, 6, '2024-08-05 09:00:00',NULL,'Chemotherapy cycle 4','Breast Cancer Stage II','Admitted',150000,100000),
(6, 1, 4, '2024-09-01 06:00:00',NULL,'Breathlessness, SpO2 88%','COPD acute exacerbation','Admitted',0,0);

-- ── Medications ─────────────────────────────────────────────────────────────
INSERT INTO Medications (medication_name,generic_name,category,manufacturer,unit_price,stock_quantity,reorder_level,expiry_date) VALUES
('Ecosprin 75',      'Aspirin',        'Antiplatelet',  'USV',        3.50, 5000,500,'2026-12-31'),
('Metformin 500',    'Metformin HCl',  'Antidiabetic',  'Cipla',      5.00, 8000,500,'2027-06-30'),
('Atorvastatin 20',  'Atorvastatin',   'Statin',        'Ranbaxy',   12.00, 3000,300,'2026-09-30'),
('Amoxicillin 500',  'Amoxicillin',    'Antibiotic',    'GSK',        8.50, 6000,400,'2026-03-31'),
('Pantoprazole 40',  'Pantoprazole',   'PPI',           'Sun Pharma',10.00, 4000,300,'2027-01-31'),
('Clopidogrel 75',   'Clopidogrel',    'Antiplatelet',  'Cadila',    15.00, 2000,200,'2026-11-30'),
('Paracetamol 650',  'Acetaminophen',  'Analgesic',     'Cipla',      2.00,10000,1000,'2027-12-31'),
('Salbutamol Inhaler','Salbutamol',    'Bronchodilator', 'Cipla',    120.00, 500, 50,'2026-08-31'),
('Tamoxifen 20',     'Tamoxifen',      'Antineoplastic','Biochem',   25.00,  800,100,'2027-03-31'),
('Diclofenac 50',    'Diclofenac',     'NSAID',         'Novartis',   6.00, 4500,400,'2026-10-31');

-- ── Prescriptions + Details ─────────────────────────────────────────────────
INSERT INTO Prescriptions (patient_id,doctor_id,admission_id,prescription_date,notes) VALUES
(1, 1, 1, '2024-06-02','Post-angina management'),
(3, 3, 2, '2024-06-11','Post-operative care'),
(6, 1, 3, '2024-07-10','Acute MI + COPD management'),
(8,10, 4, '2024-08-01','Pain management post-accident'),
(9, 5, 5, '2024-08-05','Chemo supportive care');

INSERT INTO PrescriptionDetails (prescription_id,medication_id,dosage,frequency,duration_days,quantity,instructions) VALUES
(1,1,'75mg', 'Once daily',    90, 90,'Take after breakfast'),
(1,3,'20mg', 'Once at night', 90, 90,'Take after dinner'),
(1,6,'75mg', 'Once daily',    30, 30,'With food'),
(2,7,'650mg','Three times/day',7, 21,'After meals'),
(2,10,'50mg','Twice daily',    5, 10,'After meals, with antacid'),
(3,1,'75mg', 'Once daily',    90, 90,'Continue lifelong'),
(3,5,'40mg', 'Once before breakfast',30,30,'Empty stomach'),
(4,7,'650mg','Three times/day',5, 15,'After meals'),
(4,10,'50mg','Twice daily',    7, 14,'After meals'),
(5,9,'20mg', 'Once daily',    30, 30,'As directed by oncologist'),
(5,5,'40mg', 'Once daily',    30, 30,'Empty stomach');

-- ── Lab Tests + Results ─────────────────────────────────────────────────────
INSERT INTO LabTests (test_name,test_category,normal_range,unit_of_measure,test_cost) VALUES
('Complete Blood Count',       'Hematology',  '4.5-11.0',    '10^3/uL', 450),
('Blood Glucose Fasting',     'Biochemistry','70-100',      'mg/dL',    200),
('Lipid Profile',             'Biochemistry','Total <200',  'mg/dL',    600),
('Liver Function Test',       'Biochemistry','ALT 7-56',    'U/L',      800),
('Kidney Function Test',      'Biochemistry','Creatinine 0.7-1.3','mg/dL',750),
('Troponin I',                'Cardiac',     '<0.04',       'ng/mL',   1200),
('ECG',                       'Cardiac',     'Normal sinus','N/A',      300),
('Chest X-Ray',               'Radiology',   'Clear lungs', 'N/A',      500),
('MRI Brain',                 'Radiology',   'No abnormality','N/A',   8000),
('CT Scan Abdomen',           'Radiology',   'No abnormality','N/A',   5000),
('HbA1c',                     'Biochemistry','<5.7',        '%',        500),
('Thyroid Profile (T3,T4,TSH)','Endocrinology','TSH 0.4-4.0','mIU/L',  700);

INSERT INTO LabResults (patient_id,doctor_id,test_id,admission_id,test_date,result_value,result_status,remarks) VALUES
(1,1,6, 1,'2024-06-02 09:00:00','0.08','Abnormal','Elevated troponin, monitor'),
(1,1,7, 1,'2024-06-02 09:30:00','ST depression V4-V6','Abnormal','Ischemic changes'),
(1,1,3, 1,'2024-06-03 07:00:00','Total 245, LDL 160','Abnormal','High LDL'),
(1,1,2, 1,'2024-06-03 07:00:00','142','Abnormal','Fasting glucose elevated'),
(3,3,1, 2,'2024-06-11 06:00:00','6.2','Normal','Pre-op CBC normal'),
(6,1,6, 3,'2024-07-10 13:00:00','2.5','Critical','Acute MI confirmed'),
(6,1,8, 3,'2024-07-10 14:00:00','Bilateral infiltrates','Abnormal','COPD + fluid overload'),
(8,10,1,4,'2024-08-01 03:00:00','9.8','Normal','Within range'),
(8,10,8,4,'2024-08-01 04:00:00','Fracture left femur','Abnormal','Surgical consult'),
(9,5,1, 5,'2024-08-05 10:00:00','3.2','Abnormal','Low WBC post-chemo');

-- ── Billing ─────────────────────────────────────────────────────────────────
INSERT INTO Billing (patient_id,admission_id,room_charges,doctor_fees,medication_charges,lab_charges,other_charges,discount_percent,tax_percent,net_amount,payment_status,payment_method) VALUES
(1,1, 14000, 5000, 2500, 2700, 1000,10,18, 40770,'Paid','Insurance'),
(3,2, 10500,25000,  800,  450, 5000,5, 18, 74647.50,'Paid','Insurance'),
(6,3,150000,15000, 3500, 2200,10000,15,18,174692.10,'Paid','Insurance'),
(8,4, 60000, 8000, 1200,  950, 3000,0, 18, 86517,'Paid','Card'),
(9,5,105000,12000, 4500, 1350, 5000,10,18,108248.40,'Partial','Insurance');

-- ── Staff ───────────────────────────────────────────────────────────────────
INSERT INTO Staff (first_name,last_name,role,department_id,phone,email,hire_date,salary,shift) VALUES
('Rekha',  'Pillai',  'Nurse',       1,'8000000001','rekha@hosp.com',  '2019-04-01',45000,'Morning'),
('Sunil',  'Das',     'Nurse',       10,'8000000002','sunil@hosp.com', '2020-01-15',42000,'Night'),
('Anjali', 'Mishra',  'Technician',  2,'8000000003','anjali@hosp.com', '2018-08-20',38000,'Morning'),
('Manoj',  'Yadav',   'Receptionist',6,'8000000004','manoj@hosp.com',  '2021-06-01',30000,'Morning'),
('Fatima', 'Sheikh',  'Pharmacist',  6,'8000000005','fatima@hosp.com', '2019-11-10',48000,'Afternoon'),
('Rajiv',  'Menon',   'Admin',       6,'8000000006','rajiv@hosp.com',  '2017-03-25',55000,'Morning'),
('Pooja',  'Thakur',  'Nurse',       4,'8000000007','pooja@hosp.com',  '2022-02-14',40000,'Afternoon'),
('Deepak', 'Chauhan', 'Technician',  5,'8000000008','deepak@hosp.com', '2020-09-01',38000,'Morning');

-- ── Doctor Schedule ─────────────────────────────────────────────────────────
INSERT INTO DoctorSchedule (doctor_id,day_of_week,start_time,end_time,max_appointments) VALUES
(1,'Monday',   '09:00','17:00',20),
(1,'Wednesday','09:00','17:00',20),
(1,'Friday',   '09:00','13:00',10),
(2,'Tuesday',  '10:00','18:00',18),
(2,'Thursday', '10:00','18:00',18),
(3,'Monday',   '08:00','14:00',12),
(3,'Thursday', '08:00','14:00',12),
(4,'Monday',   '09:00','16:00',15),
(4,'Wednesday','09:00','16:00',15),
(5,'Tuesday',  '09:00','17:00',16),
(5,'Friday',   '09:00','17:00',16),
(10,'Monday',  '00:00','23:59',50),
(10,'Tuesday', '00:00','23:59',50),
(10,'Wednesday','00:00','23:59',50);

SELECT 'All sample data inserted successfully!' AS Status;
