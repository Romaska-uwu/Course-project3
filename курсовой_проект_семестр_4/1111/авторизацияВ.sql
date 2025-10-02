-- Процедура авторизации врача
CREATE OR REPLACE PROCEDURE auth_doctor(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2,
    p_auth_status OUT BOOLEAN,
    p_doctor_id OUT NUMBER
) AS
BEGIN
    -- Ищем врача с совпадающими логином и паролем
    SELECT doctor_id INTO p_doctor_id
    FROM doctors
    WHERE login = p_login AND password = p_password;
    
    p_auth_status := TRUE; -- Если дошли сюда без исключения - авторизация успешна
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_auth_status := FALSE;
        p_doctor_id := NULL;
    WHEN OTHERS THEN
        p_auth_status := FALSE;
        p_doctor_id := NULL;
        -- В реальной системе здесь нужно логировать ошибку
END auth_doctor;


-- Пример вызова процедуры авторизации врача
DECLARE
    v_status BOOLEAN;
    v_id NUMBER;
BEGIN
    auth_doctor('doctor_login', 'doctor_password', v_status, v_id);
    IF v_status THEN
        DBMS_OUTPUT.PUT_LINE('Успешная авторизация. ID врача: ' || v_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Ошибка авторизации');
    END IF;
END;
