-- Включение вывода DBMS_OUTPUT
SET SERVEROUTPUT ON SIZE 1000000;

-- Очистка таблиц (если нужно)
BEGIN
    EXECUTE IMMEDIATE 'TRUNCATE TABLE medical_history';
    EXECUTE IMMEDIATE 'TRUNCATE TABLE booked_tickets';
    EXECUTE IMMEDIATE 'TRUNCATE TABLE available_tickets';
    EXECUTE IMMEDIATE 'TRUNCATE TABLE patients';
    DBMS_OUTPUT.PUT_LINE('Все таблицы очищены');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка при очистке таблиц: ' || SQLERRM);
END;
/

-- Исправляем определение таблицы doctors (если она уже создана)
ALTER TABLE doctors MODIFY qualification VARCHAR2(30);

-- Затем повторяем заполнение таблицы doctors с исправленными значениями квалификации
BEGIN
    -- Терапевты
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Иванов Иван Иванович', 'Терапевт', 'Высшая кат.', 15, '79161234567', 'ivanov@clinic.ru', 'ivanovii', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password1'), 2));
    
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Петрова Анна Сергеевна', 'Терапевт', '1 категория', 8, '79161234568', 'petrova@clinic.ru', 'petrovaas', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password2'), 2));
    
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Сидоров Михаил Петрович', 'Терапевт', '2 категория', 5, '79161234569', 'sidorov@clinic.ru', 'sidorovmp', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password3'), 2));
    
    -- Хирурги
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Кузнецов Андрей Владимирович', 'Хирург', 'Высшая кат.', 20, '79161234570', 'kuznetsov@clinic.ru', 'kuznetsovav', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password4'), 2));
    
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Смирнова Елена Дмитриевна', 'Хирург', '1 категория', 12, '79161234571', 'smirnova@clinic.ru', 'smirnovaed', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password5'), 2));
    
    -- Офтальмологи
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Васильев Денис Олегович', 'Офтальмолог', 'Высшая кат.', 18, '79161234572', 'vasiliev@clinic.ru', 'vasilievdo', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password6'), 2));
    
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Федорова Ольга Игоревна', 'Офтальмолог', '1 категория', 7, '79161234573', 'fedorova@clinic.ru', 'fedorovaoi', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password7'), 2));
    
    -- Неврологи
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Николаев Сергей Александрович', 'Невролог', 'Высшая кат.', 22, '79161234574', 'nikolaev@clinic.ru', 'nikolaevs', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password8'), 2));
    
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Морозова Татьяна Викторовна', 'Невролог', '1 категория', 9, '79161234575', 'morozova@clinic.ru', 'morozovatv', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password9'), 2));
    
    -- Кардиологи
    INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
    VALUES ('Павлов Алексей Николаевич', 'Кардиолог', 'Высшая кат.', 17, '79161234576', 'pavlov@clinic.ru', 'pavlovan', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('password10'), 2));
    
    -- Добавление еще 100000 врачей разных специальностей
    FOR i IN 1..100000 LOOP
        INSERT INTO doctors (full_name, specialization, qualification, work_experience, contact_phone, email, login, password)
        VALUES (
            CASE 
                WHEN MOD(i, 2) = 0 THEN 'Врач_' || i || ' Мужской_' || i
                ELSE 'Врач_' || i || ' Женская_' || i
            END,
            CASE MOD(i, 5)
                WHEN 0 THEN 'Терапевт'
                WHEN 1 THEN 'Хирург'
                WHEN 2 THEN 'Офтальмолог'
                WHEN 3 THEN 'Невролог'
                ELSE 'Кардиолог'
            END,
            CASE MOD(i, 3)
                WHEN 0 THEN 'Высшая кат.'
                WHEN 1 THEN '1 категория'
                ELSE '2 категория'
            END,
            FLOOR(DBMS_RANDOM.VALUE(1, 30)),
            '7' || LPAD(FLOOR(DBMS_RANDOM.VALUE(900000000, 999999999)), 9),
            'doctor' || i || '@clinic.ru',
            'doctor' || i,
            DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('doctorpass' || i), 2)
        );
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Таблица doctors заполнена (100000 врачей)');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при заполнении таблицы doctors: ' || SQLERRM);
END;


select * from doctors

ALTER TABLE patients MODIFY gender VARCHAR2(2);


-- Заполнение таблицы patients (50 пациентов)
DECLARE
    v_count NUMBER;
BEGIN
    -- Основные пациенты
    INSERT INTO patients (full_name, birth_date, gender, address, phone, medical_card_number, login, password)
    VALUES ('Семенов Артем Викторович', TO_DATE('15-05-1985', 'DD-MM-YYYY'), 'M', 'ул. Ленина, 10, кв. 5', '79161112233', 'MC00000001', 'semenovav', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patient1'), 2));
    
    INSERT INTO patients (full_name, birth_date, gender, address, phone, medical_card_number, login, password)
    VALUES ('Ковалева Мария Сергеевна', TO_DATE('22-11-1990', 'DD-MM-YYYY'), 'Ж', 'ул. Пушкина, 15, кв. 12', '79162223344', 'MC00000002', 'kovalevams', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patient2'), 2));
    
    INSERT INTO patients (full_name, birth_date, gender, address, phone, medical_card_number, login, password)
    VALUES ('Григорьев Дмитрий Игоревич', TO_DATE('03-07-1978', 'DD-MM-YYYY'), 'M', 'ул. Гагарина, 5, кв. 7', '79163334455', 'MC00000003', 'grigorievdi', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patient3'), 2));
    
    INSERT INTO patients (full_name, birth_date, gender, address, phone, medical_card_number, login, password)
    VALUES ('Орлова Екатерина Андреевна', TO_DATE('18-09-1982', 'DD-MM-YYYY'), 'Ж', 'ул. Мира, 20, кв. 34', '79164445566', 'MC00000004', 'orlovaea', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patient4'), 2));
    
    INSERT INTO patients (full_name, birth_date, gender, address, phone, medical_card_number, login, password)
    VALUES ('Федотов Илья Петрович', TO_DATE('29-12-1995', 'DD-MM-YYYY'), 'M', 'ул. Солнечная, 3, кв. 9', '79165556677', 'MC00000005', 'fedotovip', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patient5'), 2));
    
    -- Добавление еще 45 пациентов
    FOR i IN 6..50 LOOP
        BEGIN
            INSERT INTO patients (full_name, birth_date, gender, address, phone, medical_card_number, login, password)
            VALUES (
                CASE 
                    WHEN MOD(i, 2) = 0 THEN 'Пациент_' || i || ' Мужской_' || i
                    ELSE 'Пациент_' || i || ' Женская_' || i
                END,
                TO_DATE('01-01-1950') + FLOOR(DBMS_RANDOM.VALUE(0, 25550)), -- случайная дата
                CASE WHEN MOD(i, 2) = 0 THEN 'M' ELSE 'Ж' END, -- Важно: 'M' английская, 'Ж' русская
                'Адрес пациента ' || i || ', кв. ' || FLOOR(DBMS_RANDOM.VALUE(1, 100)),
                '7' || LPAD(FLOOR(DBMS_RANDOM.VALUE(900000000, 999999999)), 9),
                'MC' || LPAD(i, 8, '0'),
                'patient' || i,
                DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patientpass' || i), 2)
            );
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении пациента ' || i || ': ' || SQLERRM);
        END;
    END LOOP;
    
    COMMIT;
    
    -- Получаем количество пациентов отдельным запросом
    SELECT COUNT(*) INTO v_count FROM patients;
    DBMS_OUTPUT.PUT_LINE('Таблица patients заполнена (' || v_count || ' пациентов)');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при заполнении таблицы patients: ' || SQLERRM);
END;



-- Заполнение таблицы available_tickets (60 свободных талонов)
DECLARE
    v_ticket_count NUMBER;
BEGIN
    -- Получаем список врачей
    FOR doc IN (SELECT doctor_id FROM doctors) LOOP
        -- Создаем 1-3 талона для каждого врача
        FOR i IN 1..FLOOR(DBMS_RANDOM.VALUE(1, 4)) LOOP
            INSERT INTO available_tickets (doctor_id, appointment_date, appointment_time, cabinet_number)
            VALUES (
                doc.doctor_id,
                TRUNC(SYSDATE) + FLOOR(DBMS_RANDOM.VALUE(1, 30)), -- случайная дата в ближайшие 30 дней
                LPAD(FLOOR(DBMS_RANDOM.VALUE(8, 18)), 2) || ':' || LPAD(FLOOR(DBMS_RANDOM.VALUE(0, 12)*5), 2), -- время с интервалом в 5 минут
                'К' || LPAD(FLOOR(DBMS_RANDOM.VALUE(1, 999)), 3, '0') -- Кабинет с номером от 1 до 999 (формат "К001")
            );
        END LOOP;
    END LOOP;
    
    -- Добавляем дополнительные талоны, чтобы было не менее 60
    SELECT COUNT(*) INTO v_ticket_count FROM available_tickets;
    
    WHILE v_ticket_count < 60 LOOP
        INSERT INTO available_tickets (doctor_id, appointment_date, appointment_time, cabinet_number)
        SELECT 
            doctor_id,
            TRUNC(SYSDATE) + FLOOR(DBMS_RANDOM.VALUE(1, 30)),
            LPAD(FLOOR(DBMS_RANDOM.VALUE(8, 18)), 2) || ':' || LPAD(FLOOR(DBMS_RANDOM.VALUE(0, 12)*5), 2),
            'К' || LPAD(FLOOR(DBMS_RANDOM.VALUE(1, 999)), 3, '0')
        FROM 
            (SELECT doctor_id FROM doctors ORDER BY DBMS_RANDOM.VALUE) 
        WHERE 
            ROWNUM = 1;
        
        SELECT COUNT(*) INTO v_ticket_count FROM available_tickets;
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Таблица available_tickets заполнена (' || v_ticket_count || ' талонов)');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при заполнении таблицы available_tickets: ' || SQLERRM);
END;


ALTER TABLE booked_tickets MODIFY status VARCHAR2(30);
-- Заполнение таблицы booked_tickets (40 забронированных талонов)
DECLARE
    v_booked_count NUMBER;
BEGIN
    -- Бронируем некоторые талоны для пациентов
    FOR i IN 1..40 LOOP
        -- Выбираем случайный свободный талон
        FOR ticket IN (
            SELECT ticket_id, doctor_id, appointment_date, appointment_time 
            FROM available_tickets 
            ORDER BY DBMS_RANDOM.VALUE 
            FETCH FIRST 1 ROWS ONLY
        ) LOOP
            -- Выбираем случайного пациента
            DECLARE
                v_patient_id NUMBER;
            BEGIN
                SELECT patient_id INTO v_patient_id 
                FROM patients 
                ORDER BY DBMS_RANDOM.VALUE 
                FETCH FIRST 1 ROWS ONLY;
                
                -- Переносим талон в забронированные с укороченными статусами
                INSERT INTO booked_tickets (patient_id, doctor_id, appointment_date, appointment_time, status, creation_date)
                VALUES (
                    v_patient_id,
                    ticket.doctor_id,
                    ticket.appointment_date,
                    ticket.appointment_time,
                    CASE WHEN DBMS_RANDOM.VALUE > 0.1 THEN 'подтвержден' ELSE 'отменен' END,
                    SYSDATE - FLOOR(DBMS_RANDOM.VALUE(0, 10))
                );
                
                -- Удаляем из свободных
                DELETE FROM available_tickets WHERE ticket_id = ticket.ticket_id;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    DBMS_OUTPUT.PUT_LINE('Не найдены пациенты для бронирования талона');
            END;
        END LOOP;
    END LOOP;
    
    COMMIT;
    
    -- Получаем количество забронированных талонов
    SELECT COUNT(*) INTO v_booked_count FROM booked_tickets;
    DBMS_OUTPUT.PUT_LINE('Таблица booked_tickets заполнена (' || v_booked_count || ' талонов)');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при заполнении таблицы booked_tickets: ' || SQLERRM);
END;
/

/

-- Заполнение таблицы medical_history (50 записей)
DECLARE
    v_record_count NUMBER;
    v_counter NUMBER := 0;
    v_diagnosis VARCHAR2(100);
    v_treatment VARCHAR2(4000);
    v_recommendations VARCHAR2(1000);
    v_prescriptions VARCHAR2(500);
    v_visit_date DATE;
    v_case NUMBER;
BEGIN
    -- 1. Записи для подтвержденных талонов (30 записей)
    FOR ticket IN (
        SELECT patient_id, doctor_id, ticket_id, appointment_date, 
               ROWNUM as rn  -- Используем ROWNUM внутри SQL запроса
        FROM booked_tickets 
        WHERE status = 'подтвержден' 
        ORDER BY DBMS_RANDOM.VALUE 
        FETCH FIRST 30 ROWS ONLY
    ) LOOP
        v_counter := v_counter + 1;
        v_case := MOD(v_counter, 5);
        
        -- Определяем диагноз и лечение
        CASE v_case
            WHEN 0 THEN 
                v_diagnosis := 'ОРВИ';
                v_treatment := 'Постельный режим, обильное питье, парацетамол';
                v_recommendations := 'Повторный осмотр через 3 дня';
                v_prescriptions := 'Парацетамол 500 мг';
            WHEN 1 THEN 
                v_diagnosis := 'Гипертоническая болезнь';
                v_treatment := 'Диета, ограничение соли, амлодипин 5 мг';
                v_recommendations := 'Контроль АД ежедневно';
                v_prescriptions := 'Амлодипин 5 мг';
            WHEN 2 THEN 
                v_diagnosis := 'Гастрит';
                v_treatment := 'Диета №1, омепразол 20 мг';
                v_recommendations := 'ФГДС через месяц';
                v_prescriptions := 'Омепразол 20 мг';
            WHEN 3 THEN 
                v_diagnosis := 'Остеохондроз';
                v_treatment := 'ЛФК, нимесулид 100 мг';
                v_recommendations := 'Рентген шейного отдела';
                v_prescriptions := 'Нимесулид 100 мг';
            ELSE 
                v_diagnosis := 'Бронхит';
                v_treatment := 'Ингаляции, амброксол';
                v_recommendations := 'Анализ крови через неделю';
                v_prescriptions := 'Амброксол 30 мг';
        END CASE;
        
        -- Вставляем запись
        INSERT INTO medical_history (
            patient_id, doctor_id, ticket_id, visit_date,
            diagnosis, treatment, recommendations, prescriptions
        ) VALUES (
            ticket.patient_id,
            ticket.doctor_id,
            ticket.ticket_id,
            ticket.appointment_date,
            v_diagnosis,
            v_treatment,
            v_recommendations,
            v_prescriptions
        );
    END LOOP;
    
    -- 2. Дополнительные записи без талонов (20 записей)
    FOR i IN 1..20 LOOP
        BEGIN
            DECLARE
                v_patient_id NUMBER;
                v_doctor_id NUMBER;
            BEGIN
                -- Выбираем случайного пациента
                SELECT patient_id INTO v_patient_id 
                FROM patients 
                ORDER BY DBMS_RANDOM.VALUE 
                FETCH FIRST 1 ROWS ONLY;
                
                -- Выбираем случайного врача
                SELECT doctor_id INTO v_doctor_id 
                FROM doctors 
                ORDER BY DBMS_RANDOM.VALUE 
                FETCH FIRST 1 ROWS ONLY;
                
                -- Генерируем случайную дату визита
                v_visit_date := SYSDATE - FLOOR(DBMS_RANDOM.VALUE(0, 365));
                v_case := MOD(i, 5);
                
                -- Определяем диагноз и лечение
                CASE v_case
                    WHEN 0 THEN 
                        v_diagnosis := 'Ангина';
                        v_treatment := 'Антибиотикотерапия, полоскание';
                        v_recommendations := 'Контроль температуры';
                        v_prescriptions := 'Амоксициллин 500 мг';
                    WHEN 1 THEN 
                        v_diagnosis := 'Гипертония';
                        v_treatment := 'Гипотензивная терапия';
                        v_recommendations := 'Самоконтроль АД';
                        v_prescriptions := 'Лизиноприл 10 мг';
                    WHEN 2 THEN 
                        v_diagnosis := 'Панкреатит';
                        v_treatment := 'Диета, ферменты';
                        v_recommendations := 'УЗИ брюшной полости';
                        v_prescriptions := 'Панкреатин 25000 ЕД';
                    WHEN 3 THEN 
                        v_diagnosis := 'Артрит';
                        v_treatment := 'НПВС, физиотерапия';
                        v_recommendations := 'Консультация ревматолога';
                        v_prescriptions := 'Диклофенак 50 мг';
                    ELSE 
                        v_diagnosis := 'Пневмония';
                        v_treatment := 'Антибиотики, отхаркивающие';
                        v_recommendations := 'Рентген легких';
                        v_prescriptions := 'Азитромицин 500 мг';
                END CASE;
                
                -- Вставляем запись
                INSERT INTO medical_history (
                    patient_id, doctor_id, visit_date,
                    diagnosis, treatment, recommendations, prescriptions
                ) VALUES (
                    v_patient_id,
                    v_doctor_id,
                    v_visit_date,
                    v_diagnosis,
                    v_treatment,
                    v_recommendations,
                    v_prescriptions
                );
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    DBMS_OUTPUT.PUT_LINE('Не найдены пациенты или врачи для создания записи');
            END;
        END;
    END LOOP;
    
    COMMIT;
    
    -- Получаем и выводим количество записей
    SELECT COUNT(*) INTO v_record_count FROM medical_history;
    DBMS_OUTPUT.PUT_LINE('Таблица medical_history заполнена (' || v_record_count || ' записей)');
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при заполнении таблицы medical_history: ' || SQLERRM);
END;
/


-- Проверка количества записей в таблицах
DECLARE
    v_doctors_count NUMBER;
    v_patients_count NUMBER;
    v_available_tickets_count NUMBER;
    v_booked_tickets_count NUMBER;
    v_medical_history_count NUMBER;
BEGIN
    -- Получаем количество записей в каждой таблице
    SELECT COUNT(*) INTO v_doctors_count FROM doctors;
    SELECT COUNT(*) INTO v_patients_count FROM patients;
    SELECT COUNT(*) INTO v_available_tickets_count FROM available_tickets;
    SELECT COUNT(*) INTO v_booked_tickets_count FROM booked_tickets;
    SELECT COUNT(*) INTO v_medical_history_count FROM medical_history;
    
    -- Выводим результаты
    DBMS_OUTPUT.PUT_LINE('Проверка количества записей:');
    DBMS_OUTPUT.PUT_LINE('----------------------------------');
    DBMS_OUTPUT.PUT_LINE('doctors: ' || v_doctors_count);
    DBMS_OUTPUT.PUT_LINE('patients: ' || v_patients_count);
    DBMS_OUTPUT.PUT_LINE('available_tickets: ' || v_available_tickets_count);
    DBMS_OUTPUT.PUT_LINE('booked_tickets: ' || v_booked_tickets_count);
    DBMS_OUTPUT.PUT_LINE('medical_history: ' || v_medical_history_count);
    DBMS_OUTPUT.PUT_LINE('----------------------------------');
END;
