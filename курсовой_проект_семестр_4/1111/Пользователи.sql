CREATE USER admin_user IDENTIFIED BY "SecureAdmin123#";
GRANT CREATE SESSION TO admin_user;
GRANT app_admin_role TO admin_user;

CREATE USER doctor_user IDENTIFIED BY "MedDoctor456$";
GRANT CREATE SESSION TO doctor_user;
GRANT app_doctor_role TO doctor_user;

CREATE USER patient_user IDENTIFIED BY "HealthPatient789!";
GRANT CREATE SESSION TO patient_user;
GRANT app_patient_role TO patient_user;

-- Создание профиля паролей (если еще не существует)
BEGIN
   EXECUTE IMMEDIATE 'CREATE PROFILE app_users_profile LIMIT
     FAILED_LOGIN_ATTEMPTS 5
     PASSWORD_LIFE_TIME 90
     PASSWORD_REUSE_TIME 180
     PASSWORD_LOCK_TIME 1';
EXCEPTION
   WHEN OTHERS THEN NULL;
END;

-- Применение профиля к пользователям
ALTER USER admin_user PROFILE app_users_profile;
ALTER USER doctor_user PROFILE app_users_profile;
ALTER USER patient_user PROFILE app_users_profile;

-- Привилегии для администратора
GRANT CREATE PROCEDURE, CREATE ANY PROCEDURE TO admin_user;
GRANT EXECUTE ON DBMS_CRYPTO TO admin_user;
GRANT CREATE TRIGGER TO admin_user;
GRANT CREATE SESSION TO admin_user, doctor_user, patient_user;

-- Привилегии для врача
GRANT CREATE PROCEDURE TO doctor_user;
GRANT EXECUTE ON DBMS_CRYPTO TO doctor_user;

-- Привилегии для пациента
GRANT CREATE PROCEDURE, CREATE ANY PROCEDURE TO patient_user;
GRANT EXECUTE ON DBMS_CRYPTO TO patient_user;
-- Доступ администратора
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.doctors TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.patients TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.available_tickets TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.medical_history TO admin_user;

-- Доступ врача
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.doctors TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.patients TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.medical_history TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO doctor_user;

-- Доступ пациента
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.available_tickets TO patient_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO patient_user;
GRANT SELECT ON sys.doctors TO patient_user;
GRANT SELECT ON sys.medical_history TO patient_user;
-- Отзыв прямого доступа к таблицам от PUBLIC
REVOKE ALL ON doctors FROM PUBLIC;
REVOKE ALL ON patients FROM PUBLIC;
REVOKE ALL ON available_tickets FROM PUBLIC;
REVOKE ALL ON booked_tickets FROM PUBLIC;
REVOKE ALL ON medical_history FROM PUBLIC;

-- Назначение прав на выполнение пакетов ролям
GRANT EXECUTE ON admin_doctors_pkg TO app_admin_role;
GRANT EXECUTE ON doctor_pkg TO app_doctor_role;
GRANT EXECUTE ON patient_pkg TO app_patient_role;

-- Назначение ролей пользователям
GRANT app_admin_role TO admin_user;
GRANT app_doctor_role TO doctor_user;
GRANT app_patient_role TO patient_user;
 
GRANT CREATE TRIGGER TO admin_user;
GRANT SELECT, INSERT, UPDATE ON doctors TO admin_user; -- если нужно
GRANT SELECT, INSERT ON audit_log TO admin_user; -- если audit_log в другой схеме

GRANT CREATE TRIGGER TO admin_user;
GRANT SELECT, INSERT, UPDATE ON doctors TO admin_user;
