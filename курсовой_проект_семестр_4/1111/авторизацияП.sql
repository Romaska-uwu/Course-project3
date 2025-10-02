-- Процедура авторизации пациента
CREATE OR REPLACE PROCEDURE auth_patient(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2,
    p_auth_status OUT BOOLEAN,
    p_patient_id OUT NUMBER
) AS
BEGIN
    -- Ищем пациента с совпадающими логином и паролем
    SELECT patient_id INTO p_patient_id
    FROM patients
    WHERE login = p_login AND password = p_password;
    
    p_auth_status := TRUE; -- Если дошли сюда без исключения - авторизация успешна
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_auth_status := FALSE;
        p_patient_id := NULL;
    WHEN OTHERS THEN
        p_auth_status := FALSE;
        p_patient_id := NULL;
        -- В реальной системе здесь нужно логировать ошибку
END auth_patient;


-- Пример вызова процедуры авторизации пациента
DECLARE
    v_status BOOLEAN;
    v_id NUMBER;
BEGIN
    auth_patient('patient_login', 'patient_password', v_status, v_id);
    IF v_status THEN
        DBMS_OUTPUT.PUT_LINE('Успешная авторизация. ID пациента: ' || v_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Ошибка авторизации');
    END IF;
END;
