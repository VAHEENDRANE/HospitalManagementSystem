USE HospitalManagementSystem;

SELECT 
    TABLE_NAME AS TableName,
    TABLE_ROWS AS ApproxRows
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'HospitalManagementSystem'
ORDER BY TABLE_NAME;

SELECT COUNT(*) AS TotalTables
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'HospitalManagementSystem';

SELECT COUNT(*) AS TotalProcedures
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'HospitalManagementSystem' AND ROUTINE_TYPE = 'PROCEDURE';

SELECT COUNT(*) AS TotalTriggers
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'HospitalManagementSystem';

SELECT COUNT(*) AS TotalViews
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'HospitalManagementSystem';

SELECT 'Hospital Management System is fully set up!' AS FinalStatus;
