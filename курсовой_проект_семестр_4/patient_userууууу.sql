-- 1. Проверяем, что таблица patients существует (из вашего исходного кода)
-- Она уже должна быть создана с полями:
-- patient_id, full_name, birth_date, gender, address, phone, 
-- medical_card_number, login, password

-- 2. Создаем процедуру входа для пациентов
CREATE OR REPLACE PROCEDURE patient_login(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_patient_id NUMBER;
    v_full_name VARCHAR2(100);
    v_hashed_pwd VARCHAR2(100);
    v_medical_card VARCHAR2(20);
BEGIN
    -- Хешируем введенный пароль
    v_hashed_pwd := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Ищем пациента
    SELECT patient_id, full_name, medical_card_number
    INTO v_patient_id, v_full_name, v_medical_card
    FROM patients
    WHERE login = p_login 
    AND password = v_hashed_pwd;
    
    -- Если найдено (не было исключения NO_DATA_FOUND)
    DBMS_OUTPUT.PUT_LINE('Успешный вход! Добро пожаловать, ' || v_full_name || '!');
    DBMS_OUTPUT.PUT_LINE('Ваш номер медкарты: ' || v_medical_card);
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: неверный логин или пароль');
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка системы: найдено несколько пациентов с таким логином');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Системная ошибка: ' || SQLERRM);
END patient_login;
/

-- 3. Даем права на выполнение процедуры пациенту
GRANT EXECUTE ON patient_login TO patient_user;

-- 4. Тестируем
BEGIN
    -- Тест 1: Правильные данные (используйте реальные данные из вашей таблицы patients)
    DBMS_OUTPUT.PUT_LINE('=== Тест 1: Правильный логин/пароль ===');
    patient_login('semenovav', 'patient1'); -- Замените на реальные данные
    
    -- Тест 2: Неправильный пароль
    DBMS_OUTPUT.PUT_LINE('=== Тест 2: Неправильный пароль ===');
    patient_login('semenovav', 'wrongpass');
    
    -- Тест 3: Несуществующий логин
    DBMS_OUTPUT.PUT_LINE('=== Тест 3: Несуществующий логин ===');
    patient_login('unknown', 'patient1');
END;
/

select * FROM patients;











