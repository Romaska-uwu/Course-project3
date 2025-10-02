-- 1. Предоставляем права врачам на таблицу doctors (если еще не делали)
GRANT SELECT, INSERT, UPDATE ON doctors TO doctor_user;

-- 2. Создаем процедуру входа для врачей
CREATE OR REPLACE PROCEDURE doctor_login(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_doctor_id NUMBER;
    v_full_name VARCHAR2(100);
    v_specialization VARCHAR2(50);
    v_hashed_pwd VARCHAR2(100);
BEGIN
    -- Хешируем введенный пароль
    v_hashed_pwd := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Ищем врача
    SELECT doctor_id, full_name, specialization
    INTO v_doctor_id, v_full_name, v_specialization
    FROM doctors
    WHERE login = p_login 
    AND password = v_hashed_pwd;
    
    -- Если найдено (не было исключения NO_DATA_FOUND)
    DBMS_OUTPUT.PUT_LINE('Успешный вход! Добро пожаловать, доктор ' || v_full_name || '!');
    DBMS_OUTPUT.PUT_LINE('Ваша специализация: ' || v_specialization);
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: неверный логин или пароль');
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка системы: найдено несколько врачей с таким логином');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Системная ошибка: ' || SQLERRM);
END doctor_login;
/

-- 3. Даем права на выполнение процедуры врачу
GRANT EXECUTE ON doctor_login TO doctor_user;

-- 4. Процедура регистрации нового врача (только для администраторов)
CREATE OR REPLACE PROCEDURE register_doctor(
    p_full_name IN VARCHAR2,
    p_specialization IN VARCHAR2,
    p_qualification IN VARCHAR2,
    p_experience IN NUMBER,
    p_phone IN VARCHAR2,
    p_email IN VARCHAR2,
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_hashed_pwd VARCHAR2(100);
BEGIN
    -- Хешируем пароль
    v_hashed_pwd := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Вставляем нового врача
    INSERT INTO doctors (
        full_name, specialization, qualification,
        work_experience, contact_phone, email,
        login, password
    ) VALUES (
        p_full_name, p_specialization, p_qualification,
        p_experience, p_phone, p_email,
        p_login, v_hashed_pwd
    );
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Врач успешно зарегистрирован!');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: логин или email уже заняты');
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка регистрации: ' || SQLERRM);
        ROLLBACK;
END register_doctor;
/

-- 5. Даем права на регистрацию (только администраторам)
GRANT EXECUTE ON register_doctor TO admin_user;

-- 6. Тестируем вход врача
BEGIN
    -- Тест 1: Правильные данные (используйте реальные данные из таблицы doctors)
    DBMS_OUTPUT.PUT_LINE('=== Тест 1: Правильный логин/пароль ===');
    doctor_login('ivanovii', 'password1'); -- Пример из ваших данных
    
    -- Тест 2: Неправильный пароль
    DBMS_OUTPUT.PUT_LINE('=== Тест 2: Неправильный пароль ===');
    doctor_login('ivanovii', 'wrongpass');
    
    -- Тест 3: Несуществующий логин
    DBMS_OUTPUT.PUT_LINE('=== Тест 3: Несуществующий логин ===');
    doctor_login('unknown', 'somepass');
END;
/

