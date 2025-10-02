-- 1. Создаем таблицу пользователей (если еще не создана)
CREATE TABLE users (
    user_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    login VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(100) NOT NULL,
    full_name VARCHAR2(100) NOT NULL,
    user_type VARCHAR2(20) NOT NULL CHECK (user_type IN ('ADMIN', 'DOCTOR', 'PATIENT'))
);

-- 2. Таблица прав доступа
CREATE TABLE user_permissions (
    user_login VARCHAR2(50) PRIMARY KEY,
    can_view_patients NUMBER(1) DEFAULT 0,
    can_edit_doctors NUMBER(1) DEFAULT 0,
    can_manage_all NUMBER(1) DEFAULT 0,
    FOREIGN KEY (user_login) REFERENCES users(login)
);

-- 3. Заполняем тестовыми данными
-- Пароли: admin123, doctor123, patient123
INSERT INTO users (login, password, full_name, user_type) VALUES 
('admin', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('admin123'), 2), 'Главный Администратор', 'ADMIN'),
('doctor', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('doctor123'), 2), 'Доктор Иванов', 'DOCTOR'),
('patient', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patient123'), 2), 'Пациент Петров', 'PATIENT');

INSERT INTO user_permissions VALUES 
('admin', 1, 1, 1),
('doctor', 1, 0, 0),
('patient', 0, 0, 0);

COMMIT;

-- 4. Функция проверки прав
CREATE OR REPLACE FUNCTION check_permission(
    p_login IN VARCHAR2,
    p_permission IN VARCHAR2
) RETURN NUMBER AS
    v_result NUMBER;
BEGIN
    SELECT 
        CASE p_permission
            WHEN 'VIEW_PATIENTS' THEN can_view_patients
            WHEN 'EDIT_DOCTORS' THEN can_edit_doctors
            WHEN 'MANAGE_ALL' THEN can_manage_all
            ELSE 0
        END INTO v_result
    FROM user_permissions
    WHERE user_login = p_login;
    
    RETURN NVL(v_result, 0);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END;
/

-- 5. Процедура входа в систему
CREATE OR REPLACE PROCEDURE user_login(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_user_type VARCHAR2(20);
    v_full_name VARCHAR2(100);
    v_hashed_pwd VARCHAR2(100);
    v_count NUMBER;
BEGIN
    -- Хешируем введенный пароль
    v_hashed_pwd := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Проверяем существование пользователя
    SELECT user_type, full_name INTO v_user_type, v_full_name
    FROM users
    WHERE login = p_login AND password = v_hashed_pwd;
    
    -- Выводим приветствие
    DBMS_OUTPUT.PUT_LINE('Успешный вход! Добро пожаловать, ' || v_full_name || ' (' || v_user_type || ')');
    
    -- Проверяем и показываем права
    IF check_permission(p_login, 'VIEW_PATIENTS') = 1 THEN
        DBMS_OUTPUT.PUT_LINE('- Доступ к данным пациентов');
    END IF;
    
    IF check_permission(p_login, 'EDIT_DOCTORS') = 1 THEN
        DBMS_OUTPUT.PUT_LINE('- Редактирование врачей');
    END IF;
    
    IF check_permission(p_login, 'MANAGE_ALL') = 1 THEN
        DBMS_OUTPUT.PUT_LINE('- Полные административные права');
    END IF;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: неверный логин или пароль');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Системная ошибка: ' || SQLERRM);
END;
/

-- 6. Тестирование системы
BEGIN
    -- Правильные данные
    DBMS_OUTPUT.PUT_LINE('=== Тест с правильными данными ===');
    user_login('admin', 'admin123');
    user_login('doctor', 'doctor123');
    user_login('patient', 'patient123');
    
    -- Неправильные данные
    DBMS_OUTPUT.PUT_LINE('=== Тест с ошибками ===');
    user_login('admin', 'wrongpass');
    user_login('unknown', 'password');
END;
/

-- 7. Пример защищенной процедуры для просмотра пациентов
CREATE OR REPLACE PROCEDURE view_patients(
    p_requesting_user IN VARCHAR2
) AS
    v_cursor SYS_REFCURSOR;
BEGIN
    -- Проверяем права
    IF check_permission(p_requesting_user, 'VIEW_PATIENTS') = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: недостаточно прав');
        RETURN;
    END IF;
    
    -- Если права есть, показываем пациентов
    OPEN v_cursor FOR
    SELECT full_name FROM users WHERE user_type = 'PATIENT';
    
    DBMS_OUTPUT.PUT_LINE('Список пациентов:');
    DBMS_OUTPUT.PUT_LINE('----------------');
    
    DECLARE
        v_name VARCHAR2(100);
    BEGIN
        LOOP
            FETCH v_cursor INTO v_name;
            EXIT WHEN v_cursor%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(v_name);
        END LOOP;
        CLOSE v_cursor;
    END;
END;
/

-- 8. Тестирование защищенной процедуры
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Тест просмотра пациентов админом ===');
    view_patients('admin');
    
    DBMS_OUTPUT.PUT_LINE('=== Тест просмотра пациентов врачом ===');
    view_patients('doctor');
    
    DBMS_OUTPUT.PUT_LINE('=== Тест просмотра пациентов пациентом ===');
    view_patients('patient');
END;
/


drop table admins;

-- 1. Создаем таблицу ADMINS в текущей схеме
CREATE TABLE admins (
    admin_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    login VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(100) NOT NULL
);
/

-- 2. Заполняем тестовыми данными
BEGIN
    -- Администратор 1
    INSERT INTO admins (full_name, email, login, password)
    VALUES (
        'Иванов Иван Иванович',
        'admin1@clinic.ru',
        'admin1',
        DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('AdminPass123!'), 2)
    );
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Тестовые данные добавлены');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
        ROLLBACK;
END;
/

-- 3. Создаем процедуру входа в текущей схеме
CREATE OR REPLACE PROCEDURE admin_login(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_count NUMBER;
    v_admin_name VARCHAR2(100);
BEGIN
    -- Проверяем существование пользователя
    SELECT COUNT(*), MAX(full_name)
    INTO v_count, v_admin_name
    FROM admins
    WHERE login = p_login 
    AND password = DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Выводим результат
    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Успешный вход! Добро пожаловать, ' || v_admin_name || '!');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Ошибка: неверный логин или пароль');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Системная ошибка: ' || SQLERRM);
END admin_login;
/

BEGIN
    -- Правильные данные
    DBMS_OUTPUT.PUT_LINE('Тест 1 - правильный логин/пароль:');
    admin_login('admin1', 'AdminPass123!');
    
    -- Неправильный пароль
    DBMS_OUTPUT.PUT_LINE('Тест 2 - неправильный пароль:');
    admin_login('admin1', 'WrongPassword');
    
    -- Несуществующий пользователь
    DBMS_OUTPUT.PUT_LINE('Тест 3 - несуществующий логин:');
    admin_login('unknown', 'SomePassword');
END;
/


SET SERVEROUTPUT ON SIZE 1000000;

DECLARE
    v_doctor_id NUMBER;
    v_patient_id NUMBER;
    v_ticket_id NUMBER;
    v_record_id NUMBER;
    v_cursor SYS_REFCURSOR;
    v_full_name VARCHAR2(100);
    v_specialization VARCHAR2(50);
    v_qualification VARCHAR2(30);
    v_work_experience NUMBER;
    v_contact_phone VARCHAR2(20);
    v_email VARCHAR2(50);
    v_birth_date DATE;
    v_gender VARCHAR2(10);
    v_address VARCHAR2(200);
    v_medical_card_number VARCHAR2(20);
    v_visit_date DATE;
    v_diagnosis VARCHAR2(200);
    v_treatment VARCHAR2(200);
    v_recommendations VARCHAR2(200);
    v_prescriptions VARCHAR2(200);
    v_appointment_date DATE;
    v_appointment_time VARCHAR2(10);
    v_cabinet_number VARCHAR2(10);
    
    v_counter NUMBER := 0;
    v_max_rows NUMBER := 100;
    v_unique_suffix VARCHAR2(20) := TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISS');
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ФУНКЦИОНАЛА АДМИНИСТРАТОРА ===');
    DBMS_OUTPUT.PUT_LINE('--- Тестирование работы с врачами ---');
    
    -- 1. Добавление врача
    DBMS_OUTPUT.PUT_LINE('1. Добавление нового врача...');
    BEGIN
        INSERT INTO doctors (
            full_name, specialization, qualification, 
            work_experience, contact_phone, email, 
            login, password
        ) VALUES (
            'Врач Тест ' || v_unique_suffix, 
            'Терапевт', 
            'Высшая', -- 30 символов максимум
            10, 
            '7916' || DBMS_RANDOM.STRING('x', 7), 
            't_' || v_unique_suffix || '@clinic.ru', 
            'dr_' || v_unique_suffix, -- 30 символов максимум
            DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('testpass'), 2)
        );
        COMMIT;
        
        SELECT doctor_id INTO v_doctor_id 
        FROM doctors 
        WHERE login = 'dr_' || v_unique_suffix;
        
        DBMS_OUTPUT.PUT_LINE('Добавлен врач с ID: ' || v_doctor_id);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении врача: ' || SQLERRM);
            ROLLBACK;
            v_doctor_id := NULL;
    END;
    
    IF v_doctor_id IS NOT NULL THEN
        -- 2. Изменение врача
        DBMS_OUTPUT.PUT_LINE('2. Изменение данных врача...');
        BEGIN
            UPDATE doctors SET
                full_name = 'Врач Тест Изм ' || v_unique_suffix, 
                specialization = 'Хирург', 
                qualification = '1 кат.', 
                work_experience = 12, 
                contact_phone = '7916' || DBMS_RANDOM.STRING('x', 7), 
                email = 'tdr_' || v_unique_suffix || '@clinic.ru'
            WHERE doctor_id = v_doctor_id;
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Данные врача обновлены');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при обновлении врача: ' || SQLERRM);
                ROLLBACK;
        END;
        
        -- 3. Просмотр всех врачей (первые 100 строк)
        DBMS_OUTPUT.PUT_LINE('3. Просмотр всех врачей (первые ' || v_max_rows || ' строк):');
        BEGIN
            v_counter := 0;
            OPEN v_cursor FOR 
                SELECT doctor_id, full_name, specialization, qualification, 
                       work_experience, contact_phone, email
                FROM doctors
                WHERE ROWNUM <= v_max_rows;
            LOOP
                FETCH v_cursor INTO v_doctor_id, v_full_name, v_specialization, 
                                    v_qualification, v_work_experience, v_contact_phone, v_email;
                EXIT WHEN v_cursor%NOTFOUND;
                v_counter := v_counter + 1;
                DBMS_OUTPUT.PUT_LINE(
                    RPAD(v_doctor_id, 10) || ' | ' || 
                    RPAD(v_full_name, 25) || ' | ' || 
                    RPAD(v_specialization, 15) || ' | ' || 
                    RPAD(v_qualification, 10) || ' | ' || 
                    RPAD(v_work_experience, 3) || ' | ' || 
                    RPAD(v_contact_phone, 12) || ' | ' || 
                    v_email
                );
            END LOOP;
            CLOSE v_cursor;
            DBMS_OUTPUT.PUT_LINE('Выведено строк: ' || v_counter);
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при просмотре врачей: ' || SQLERRM);
                IF v_cursor%ISOPEN THEN
                    CLOSE v_cursor;
                END IF;
        END;
        
        -- 7. Удаление врача с обработкой зависимых записей
        DBMS_OUTPUT.PUT_LINE('7. Удаление врача с ID: ' || v_doctor_id);
        BEGIN
            -- Сначала удаляем связанные талоны
            DELETE FROM available_tickets WHERE doctor_id = v_doctor_id;
            DBMS_OUTPUT.PUT_LINE('Удалено талонов: ' || SQL%ROWCOUNT);
            
            -- Затем удаляем связанные записи в истории болезней
            DELETE FROM medical_history WHERE doctor_id = v_doctor_id;
            DBMS_OUTPUT.PUT_LINE('Удалено записей истории: ' || SQL%ROWCOUNT);
            
            -- Теперь можно удалить врача
            DELETE FROM doctors WHERE doctor_id = v_doctor_id;
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Врач удален');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при удалении врача: ' || SQLERRM);
                ROLLBACK;
        END;
    END IF;
    
    -- Тестирование работы с пациентами
    DBMS_OUTPUT.PUT_LINE('--- Тестирование работы с пациентами ---');
    
    -- 1. Добавление пациента
    DBMS_OUTPUT.PUT_LINE('1. Добавление нового пациента...');
    BEGIN
        INSERT INTO patients (
            full_name, birth_date, gender, address, 
            phone, medical_card_number, login, password
        ) VALUES (
            'Пациент Тест ' || v_unique_suffix,
            TO_DATE('01-01-1980', 'DD-MM-YYYY'),
            'M',
            'ул. Тест, ' || FLOOR(DBMS_RANDOM.VALUE(1,100)),
            '7916' || DBMS_RANDOM.STRING('x', 7),
            'MC' || DBMS_RANDOM.STRING('x', 8),
            'pt_' || v_unique_suffix, -- 30 символов максимум
            DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('testpass'), 2)
        );
        COMMIT;
        
        SELECT patient_id INTO v_patient_id 
        FROM patients 
        WHERE login = 'pt_' || v_unique_suffix;
        
        DBMS_OUTPUT.PUT_LINE('Добавлен пациент с ID: ' || v_patient_id);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении пациента: ' || SQLERRM);
            ROLLBACK;
            v_patient_id := NULL;
    END;
    
    IF v_patient_id IS NOT NULL THEN
        -- 3. Просмотр всех пациентов (первые 100 строк)
        DBMS_OUTPUT.PUT_LINE('3. Просмотр всех пациентов (первые ' || v_max_rows || ' строк):');
        BEGIN
            v_counter := 0;
            OPEN v_cursor FOR 
                SELECT patient_id, full_name, birth_date, gender, 
                       address, phone, medical_card_number
                FROM patients
                WHERE ROWNUM <= v_max_rows;
            LOOP
                FETCH v_cursor INTO v_patient_id, v_full_name, v_birth_date, v_gender, 
                                    v_address, v_contact_phone, v_medical_card_number;
                EXIT WHEN v_cursor%NOTFOUND;
                v_counter := v_counter + 1;
                DBMS_OUTPUT.PUT_LINE(
                    RPAD(v_patient_id, 10) || ' | ' || 
                    RPAD(v_full_name, 25) || ' | ' || 
                    RPAD(TO_CHAR(v_birth_date, 'DD-MM-YYYY'), 10) || ' | ' || 
                    RPAD(v_gender, 6) || ' | ' || 
                    RPAD(v_address, 20) || ' | ' || 
                    RPAD(v_contact_phone, 12) || ' | ' || 
                    v_medical_card_number
                );
            END LOOP;
            CLOSE v_cursor;
            DBMS_OUTPUT.PUT_LINE('Выведено строк: ' || v_counter);
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при просмотре пациентов: ' || SQLERRM);
                IF v_cursor%ISOPEN THEN
                    CLOSE v_cursor;
                END IF;
        END;
        
        -- 5. Удаление пациента с обработкой зависимых записей
        DBMS_OUTPUT.PUT_LINE('5. Удаление пациента с ID: ' || v_patient_id);
        BEGIN
            -- Сначала удаляем связанные записи в истории болезней
            DELETE FROM medical_history WHERE patient_id = v_patient_id;
            DBMS_OUTPUT.PUT_LINE('Удалено записей истории: ' || SQL%ROWCOUNT);
            
            -- Теперь можно удалить пациента
            DELETE FROM patients WHERE patient_id = v_patient_id;
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Пациент удален');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при удалении пациента: ' || SQLERRM);
                ROLLBACK;
        END;
    END IF;
    
    -- Тестирование работы с талонами
    DBMS_OUTPUT.PUT_LINE('--- Тестирование работы с талонами ---');
    
    -- 1. Добавление свободного талона
    DBMS_OUTPUT.PUT_LINE('1. Добавление свободного талона...');
    BEGIN
        SELECT doctor_id INTO v_doctor_id FROM doctors WHERE ROWNUM = 1;
        
        INSERT INTO available_tickets (
            doctor_id, appointment_date, appointment_time, cabinet_number
        ) VALUES (
            v_doctor_id, SYSDATE + 7, '10:00', 'К' || FLOOR(DBMS_RANDOM.VALUE(100,200))
        );
        COMMIT;
        
        SELECT ticket_id INTO v_ticket_id 
        FROM available_tickets 
        WHERE doctor_id = v_doctor_id AND appointment_date = SYSDATE + 7 AND ROWNUM = 1;
        
        DBMS_OUTPUT.PUT_LINE('Добавлен талон с ID: ' || v_ticket_id);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении талона: ' || SQLERRM);
            ROLLBACK;
            v_ticket_id := NULL;
    END;
    
    IF v_ticket_id IS NOT NULL THEN
        -- 2. Просмотр всех свободных талонов (первые 100 строк)
        DBMS_OUTPUT.PUT_LINE('2. Просмотр всех свободных талонов (первые ' || v_max_rows || ' строк):');
        BEGIN
            v_counter := 0;
            OPEN v_cursor FOR 
                SELECT at.ticket_id, at.doctor_id, d.full_name as doctor_name, 
                       d.specialization, at.appointment_date, at.appointment_time, 
                       at.cabinet_number
                FROM available_tickets at
                JOIN doctors d ON at.doctor_id = d.doctor_id
                WHERE ROWNUM <= v_max_rows;
            LOOP
                FETCH v_cursor INTO v_ticket_id, v_doctor_id, v_full_name, 
                                    v_specialization, v_appointment_date, v_appointment_time, v_cabinet_number;
                EXIT WHEN v_cursor%NOTFOUND;
                v_counter := v_counter + 1;
                DBMS_OUTPUT.PUT_LINE(
                    RPAD(v_ticket_id, 10) || ' | ' || 
                    RPAD(v_doctor_id, 10) || ' | ' || 
                    RPAD(v_full_name, 25) || ' | ' || 
                    RPAD(v_specialization, 15) || ' | ' || 
                    RPAD(TO_CHAR(v_appointment_date, 'DD-MM-YYYY'), 10) || ' | ' || 
                    RPAD(v_appointment_time, 6) || ' | ' || 
                    v_cabinet_number
                );
            END LOOP;
            CLOSE v_cursor;
            DBMS_OUTPUT.PUT_LINE('Выведено строк: ' || v_counter);
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при просмотре талонов: ' || SQLERRM);
                IF v_cursor%ISOPEN THEN
                    CLOSE v_cursor;
                END IF;
        END;
        
        -- 3. Удаление талона
        DBMS_OUTPUT.PUT_LINE('3. Удаление талона с ID: ' || v_ticket_id);
        BEGIN
            DELETE FROM available_tickets WHERE ticket_id = v_ticket_id;
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Талон удален');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при удалении талона: ' || SQLERRM);
                ROLLBACK;
        END;
    END IF;
    
    -- Тестирование работы с историей болезней
    DBMS_OUTPUT.PUT_LINE('--- Тестирование работы с историей болезней ---');
    
    -- 1. Добавление записи в историю болезней
    DBMS_OUTPUT.PUT_LINE('1. Добавление записи в историю болезней...');
    BEGIN
        SELECT patient_id INTO v_patient_id FROM patients WHERE ROWNUM = 1;
        SELECT doctor_id INTO v_doctor_id FROM doctors WHERE ROWNUM = 1;
        
        INSERT INTO medical_history (
            patient_id, doctor_id, ticket_id, visit_date,
            diagnosis, treatment, recommendations, prescriptions
        ) VALUES (
            v_patient_id, v_doctor_id, NULL, SYSDATE,
            'Тест диагноз ' || v_unique_suffix,
            'Тест лечение ' || v_unique_suffix,
            'Тест рекомендации ' || v_unique_suffix,
            'Тест назначения ' || v_unique_suffix
        );
        COMMIT;
        
        SELECT record_id INTO v_record_id 
        FROM medical_history 
        WHERE diagnosis = 'Тест диагноз ' || v_unique_suffix AND ROWNUM = 1;
        
        DBMS_OUTPUT.PUT_LINE('Добавлена запись с ID: ' || v_record_id);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении записи: ' || SQLERRM);
            ROLLBACK;
            v_record_id := NULL;
    END;
    
    IF v_record_id IS NOT NULL THEN
        -- 2. Просмотр истории болезней (первые 100 строк)
        DBMS_OUTPUT.PUT_LINE('2. Просмотр истории болезней (первые ' || v_max_rows || ' строк):');
        BEGIN
            v_counter := 0;
            OPEN v_cursor FOR 
                SELECT mh.record_id, mh.patient_id, p.full_name as patient_name, 
                       p.gender, p.birth_date, mh.doctor_id, d.full_name as doctor_name,
                       d.specialization, mh.ticket_id, mh.visit_date, mh.diagnosis,
                       mh.treatment, mh.recommendations, mh.prescriptions
                FROM medical_history mh
                JOIN patients p ON mh.patient_id = p.patient_id
                JOIN doctors d ON mh.doctor_id = d.doctor_id
                WHERE ROWNUM <= v_max_rows;
            LOOP
                FETCH v_cursor INTO v_record_id, v_patient_id, v_full_name, 
                                    v_gender, v_birth_date, v_doctor_id, v_specialization, 
                                    v_qualification, v_ticket_id, v_visit_date, v_diagnosis, 
                                    v_treatment, v_recommendations, v_prescriptions;
                EXIT WHEN v_cursor%NOTFOUND;
                v_counter := v_counter + 1;
                DBMS_OUTPUT.PUT_LINE(
                    RPAD(v_record_id, 10) || ' | ' || 
                    RPAD(v_patient_id, 10) || ' | ' || 
                    RPAD(v_full_name, 25) || ' | ' || 
                    RPAD(v_gender, 6) || ' | ' || 
                    RPAD(TO_CHAR(v_birth_date, 'DD-MM-YYYY'), 10) || ' | ' || 
                    RPAD(v_doctor_id, 10) || ' | ' || 
                    RPAD(v_specialization, 15) || ' | ' || 
                    RPAD(NVL(TO_CHAR(v_ticket_id), 'NULL'), 10) || ' | ' || 
                    RPAD(TO_CHAR(v_visit_date, 'DD-MM-YYYY'), 10) || ' | ' || 
                    RPAD(SUBSTR(v_diagnosis, 1, 20), 20) || ' | ' || 
                    RPAD(SUBSTR(v_treatment, 1, 20), 20) || ' | ' || 
                    RPAD(SUBSTR(v_recommendations, 1, 20), 20) || ' | ' || 
                    SUBSTR(v_prescriptions, 1, 20)
                );
            END LOOP;
            CLOSE v_cursor;
            DBMS_OUTPUT.PUT_LINE('Выведено строк: ' || v_counter);
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при просмотре истории: ' || SQLERRM);
                IF v_cursor%ISOPEN THEN
                    CLOSE v_cursor;
                END IF;
        END;
        
        -- 4. Удаление записи
        DBMS_OUTPUT.PUT_LINE('4. Удаление записи с ID: ' || v_record_id);
        BEGIN
            DELETE FROM medical_history WHERE record_id = v_record_id;
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Запись удалена');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при удалении записи: ' || SQLERRM);
                ROLLBACK;
        END;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ФУНКЦИОНАЛА АДМИНИСТРАТОРА ЗАВЕРШЕНО ===');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Критическая ошибка: ' || SQLERRM);
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
        ROLLBACK;
END;