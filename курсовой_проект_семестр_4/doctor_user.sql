CREATE OR REPLACE PACKAGE patient_pkg AS
    PROCEDURE book_ticket(
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER
    );
    
    PROCEDURE cancel_ticket(
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER
    );
    
    FUNCTION get_booked_tickets(
        p_patient_id IN NUMBER
    ) RETURN SYS_REFCURSOR;
    
    FUNCTION get_doctors(
        p_specialization IN VARCHAR2 DEFAULT NULL
    ) RETURN SYS_REFCURSOR;
    
    FUNCTION get_available_tickets RETURN SYS_REFCURSOR;
    
    FUNCTION get_medical_history(
        p_patient_id IN NUMBER,
        p_order_by IN VARCHAR2 DEFAULT 'visit_date',
        p_order_dir IN VARCHAR2 DEFAULT 'DESC'
    ) RETURN SYS_REFCURSOR;
END patient_pkg;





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



-- Теперь выполним тестовый блок
DECLARE
    v_doctor_id NUMBER;
    v_patient_id NUMBER;
    v_record_id NUMBER;
    v_ticket_id NUMBER;
    v_cursor SYS_REFCURSOR;
    v_full_name VARCHAR2(100);
    v_diagnosis VARCHAR2(200);
    v_gender VARCHAR2(1);
    v_date DATE;
    v_time VARCHAR2(5);
    v_status VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ФУНКЦИОНАЛА ВРАЧА ===');
    
    -- Получаем ID врача и пациента для тестов
    SELECT doctor_id INTO v_doctor_id FROM doctors WHERE ROWNUM = 1;
    SELECT patient_id INTO v_patient_id FROM patients WHERE ROWNUM = 1;
    
    DBMS_OUTPUT.PUT_LINE('Используем doctor_id: ' || v_doctor_id || ', patient_id: ' || v_patient_id);
    
    -- 1. Добавление записи в историю болезней
    DBMS_OUTPUT.PUT_LINE('1. Добавление записи в историю болезней...');
    doctor_pkg.add_medical_record(
        v_doctor_id,
        v_patient_id,
        NULL,
        SYSDATE,
        'Тестовый диагноз (врач)',
        'Тестовое лечение (врач)',
        'Тестовые рекомендации (врач)',
        'Тестовые назначения (врач)'
    );
    
    -- Получаем ID добавленной записи
    SELECT record_id INTO v_record_id 
    FROM medical_history 
    WHERE patient_id = v_patient_id AND doctor_id = v_doctor_id AND diagnosis = 'Тестовый диагноз (врач)';
    
    DBMS_OUTPUT.PUT_LINE('Добавлена запись с ID: ' || v_record_id);
    
    -- 2. Изменение записи
    DBMS_OUTPUT.PUT_LINE('2. Изменение записи в истории болезней...');
    doctor_pkg.update_medical_record(
        v_doctor_id,
        v_record_id,
        v_patient_id,
        NULL,
        SYSDATE,
        'Тестовый диагноз (врач, измененный)',
        'Тестовое лечение (врач, измененное)',
        'Тестовые рекомендации (врач, измененные)',
        'Тестовые назначения (врач, измененные)'
    );
    DBMS_OUTPUT.PUT_LINE('Запись изменена');
    
    -- 3. Просмотр истории болезней
    DBMS_OUTPUT.PUT_LINE('3. Просмотр истории болезней:');
    v_cursor := doctor_pkg.get_medical_history(v_doctor_id);
    LOOP
        FETCH v_cursor INTO v_record_id, v_patient_id, v_full_name, v_gender, 
                            v_date, v_diagnosis;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_record_id || ' | ' || v_patient_id || ' | ' || 
                             v_full_name || ' | ' || v_gender || ' | ' || 
                             TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_diagnosis);
    END LOOP;
    CLOSE v_cursor;
    
    -- 4. Поиск записи по ID (правильная версия)
DBMS_OUTPUT.PUT_LINE('4. Поиск записи по ID (' || v_record_id || '):');
v_cursor := doctor_pkg.get_medical_history(
    v_doctor_id,
    p_patient_id => v_patient_id
);
LOOP
    FETCH v_cursor INTO v_record_id, v_patient_id, v_full_name, v_gender, 
                        v_date, v_diagnosis;
    EXIT WHEN v_cursor%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE(v_record_id || ' | ' || v_patient_id || ' | ' || 
                         v_full_name || ' | ' || v_gender || ' | ' || 
                         TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_diagnosis);
END LOOP;
CLOSE v_cursor;
    
    -- 5. Сортировка истории болезней по дате
    DBMS_OUTPUT.PUT_LINE('5. Сортировка истории болезней по дате:');
    v_cursor := doctor_pkg.get_medical_history(
        v_doctor_id,
        p_order_by => 'visit_date',
        p_order_dir => 'DESC'
    );
    LOOP
        FETCH v_cursor INTO v_record_id, v_patient_id, v_full_name, v_gender, 
                            v_date, v_diagnosis;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_record_id || ' | ' || v_patient_id || ' | ' || 
                             v_full_name || ' | ' || v_gender || ' | ' || 
                             TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_diagnosis);
    END LOOP;
    CLOSE v_cursor;
    
    -- 6. Фильтрация пациентов по полу
    DBMS_OUTPUT.PUT_LINE('6. Фильтрация пациентов по полу (M):');
    v_cursor := doctor_pkg.get_patients(
        v_doctor_id,
        p_gender => 'M'
    );
    LOOP
        FETCH v_cursor INTO v_patient_id, v_full_name, v_gender;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_patient_id || ' | ' || v_full_name || ' | ' || v_gender);
    END LOOP;
    CLOSE v_cursor;
    
    -- 7. Просмотр заказанных талонов
    DBMS_OUTPUT.PUT_LINE('7. Просмотр заказанных талонов:');
    v_cursor := doctor_pkg.get_booked_tickets(v_doctor_id);
    LOOP
        FETCH v_cursor INTO v_ticket_id, v_patient_id, v_full_name, v_date, v_time, v_status;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_ticket_id || ' | ' || v_patient_id || ' | ' || 
                             v_full_name || ' | ' || TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || 
                             v_time || ' | ' || v_status);
    END LOOP;
    CLOSE v_cursor;
    
    -- 8. Удаление записи
    DBMS_OUTPUT.PUT_LINE('8. Удаление записи с ID: ' || v_record_id);
    doctor_pkg.delete_medical_record(v_doctor_id, v_record_id);
    DBMS_OUTPUT.PUT_LINE('Запись удалена');
    
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ФУНКЦИОНАЛА ВРАЧА ЗАВЕРШЕНО ===');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
        ROLLBACK;
END;
