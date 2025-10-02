CREATE TABLE system_users (
    user_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR2(30) UNIQUE NOT NULL,
    password_hash VARCHAR2(100) NOT NULL,
    role VARCHAR2(10) NOT NULL CHECK (role IN ('ADMIN', 'DOCTOR', 'PATIENT')),
    original_id NUMBER NOT NULL, -- ID из соответствующей таблицы (doctors/patients)
    is_active NUMBER(1) DEFAULT 1
);


-- Общая функция проверки пароля
CREATE OR REPLACE FUNCTION check_password(
    p_username IN VARCHAR2,
    p_password IN VARCHAR2,
    p_role IN VARCHAR2
) RETURN NUMBER IS
    v_real_hash VARCHAR2(100);
    v_input_hash VARCHAR2(100);
BEGIN
    -- Получаем хэш из базы
    SELECT password_hash INTO v_real_hash
    FROM system_users
    WHERE username = p_username AND role = p_role AND is_active = 1;
    
    -- Хэшируем введенный пароль (без соли для упрощения)
    v_input_hash := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Сравниваем
    IF v_real_hash = v_input_hash THEN
        RETURN 1; -- Успех
    ELSE
        RETURN 0; -- Неверный пароль
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN -1; -- Пользователь не найден
    WHEN OTHERS THEN
        RETURN -2; -- Ошибка системы
END;
/

-- Проверка для администратора
CREATE OR REPLACE FUNCTION verify_admin(
    p_username IN VARCHAR2,
    p_password IN VARCHAR2
) RETURN VARCHAR2 IS
    v_result NUMBER;
BEGIN
    v_result := check_password(p_username, p_password, 'ADMIN');
    
    RETURN CASE v_result
        WHEN 1 THEN 'ADMIN_AUTH_SUCCESS'
        WHEN 0 THEN 'ADMIN_AUTH_WRONG_PASSWORD'
        WHEN -1 THEN 'ADMIN_AUTH_USER_NOT_FOUND'
        ELSE 'ADMIN_AUTH_SYSTEM_ERROR'
    END;
END;
/

-- Проверка для врача
CREATE OR REPLACE FUNCTION verify_doctor(
    p_username IN VARCHAR2,
    p_password IN VARCHAR2
) RETURN VARCHAR2 IS
    v_result NUMBER;
BEGIN
    v_result := check_password(p_username, p_password, 'DOCTOR');
    
    RETURN CASE v_result
        WHEN 1 THEN 'DOCTOR_AUTH_SUCCESS'
        WHEN 0 THEN 'DOCTOR_AUTH_WRONG_PASSWORD'
        WHEN -1 THEN 'DOCTOR_AUTH_USER_NOT_FOUND'
        ELSE 'DOCTOR_AUTH_SYSTEM_ERROR'
    END;
END;
/

-- Проверка для пациента
CREATE OR REPLACE FUNCTION verify_patient(
    p_username IN VARCHAR2,
    p_password IN VARCHAR2
) RETURN VARCHAR2 IS
    v_result NUMBER;
BEGIN
    v_result := check_password(p_username, p_password, 'PATIENT');
    
    RETURN CASE v_result
        WHEN 1 THEN 'PATIENT_AUTH_SUCCESS'
        WHEN 0 THEN 'PATIENT_AUTH_WRONG_PASSWORD'
        WHEN -1 THEN 'PATIENT_AUTH_USER_NOT_FOUND'
        ELSE 'PATIENT_AUTH_SYSTEM_ERROR'
    END;
END;
/








-- Регистрация администратора
CREATE OR REPLACE PROCEDURE register_admin(
    p_username IN VARCHAR2,
    p_password IN VARCHAR2,
    p_doctor_id IN NUMBER
) IS
BEGIN
    INSERT INTO system_users (username, password_hash, role, original_id)
    VALUES (
        p_username,
        DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2),
        'ADMIN',
        p_doctor_id
    );
    COMMIT;
END;
/

-- Регистрация врача
CREATE OR REPLACE PROCEDURE register_doctor(
    p_username IN VARCHAR2,
    p_password IN VARCHAR2,
    p_doctor_id IN NUMBER
) IS
BEGIN
    INSERT INTO system_users (username, password_hash, role, original_id)
    VALUES (
        p_username,
        DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2),
        'DOCTOR',
        p_doctor_id
    );
    COMMIT;
END;
/

-- Регистрация пациента
CREATE OR REPLACE PROCEDURE register_patient(
    p_username IN VARCHAR2,
    p_password IN VARCHAR2,
    p_patient_id IN NUMBER
) IS
BEGIN
    INSERT INTO system_users (username, password_hash, role, original_id)
    VALUES (
        p_username,
        DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2),
        'PATIENT',
        p_patient_id
    );
    COMMIT;
END;
/




-- 1. Регистрация пользователей (выполняется один раз)
BEGIN
    -- Регистрируем администратора (используем ID существующего врача)
    register_admin('chief_admin', 'AdminPass123', 1);
    
    -- Регистрируем врача
  register_doctor('dr_smith', 'DoctorPass456', 5);
    
    -- Регистрируем пациента
    register_patient('patient_john', 'PatientPass789', 3);
END;
/

-- 2. Проверка авторизации
DECLARE
    v_result VARCHAR2(100);
BEGIN
    -- Проверка администратора
    v_result := verify_admin('chief_admin', 'AdminPass123');
    DBMS_OUTPUT.PUT_LINE('Admin auth: ' || v_result);
    
    -- Проверка врача
  --  v_result := verify_doctor('dr_smith', 'DoctorPass456');
    --DBMS_OUTPUT.PUT_LINE('Doctor auth: ' || v_result);
    
    -- Проверка пациента
   -- v_result := verify_patient('patient_john', 'PatientPass789');
    --DBMS_OUTPUT.PUT_LINE('Patient auth: ' || v_result);
END;
/