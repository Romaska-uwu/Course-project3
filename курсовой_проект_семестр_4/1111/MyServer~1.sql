-- 1. Сначала предоставляем базовые права без ограничений
GRANT SELECT ON system_users TO app_patient_role;
GRANT SELECT ON doctors TO app_patient_role;
GRANT SELECT ON patients TO app_patient_role;
GRANT SELECT ON available_tickets TO app_patient_role;
GRANT SELECT, INSERT ON booked_tickets TO app_patient_role;
GRANT SELECT ON medical_history TO app_patient_role;

-- 2. Затем создаем представления с фильтрацией для ограничения доступа
CREATE OR REPLACE VIEW patient_system_users AS
SELECT * FROM system_users 
WHERE username = USER;

CREATE OR REPLACE VIEW patient_patients AS
SELECT * FROM patients 
WHERE patient_id = (SELECT original_id FROM system_users WHERE username = USER AND role = 'PATIENT');

CREATE OR REPLACE VIEW patient_booked_tickets AS
SELECT * FROM booked_tickets 
WHERE patient_id = (SELECT original_id FROM system_users WHERE username = USER AND role = 'PATIENT');

CREATE OR REPLACE VIEW patient_medical_history AS
SELECT * FROM medical_history 
WHERE patient_id = (SELECT original_id FROM system_users WHERE username = USER AND role = 'PATIENT');

-- 3. Предоставляем права на эти представления
GRANT SELECT ON patient_system_users TO app_patient_role;
GRANT SELECT ON patient_patients TO app_patient_role;
GRANT SELECT, INSERT ON patient_booked_tickets TO app_patient_role;
GRANT SELECT ON patient_medical_history TO app_patient_role;




CREATE PUBLIC SYNONYM register_admin FOR schema_name.register_admin;
CREATE PUBLIC SYNONYM register_doctor FOR schema_name.register_doctor;
CREATE PUBLIC SYNONYM register_patient FOR schema_name.register_patient;