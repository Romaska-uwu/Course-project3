select * from doctors;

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



--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------




-- 1. Процедура для просмотра каталога врачей
CREATE OR REPLACE PROCEDURE admin_view_doctors(
    p_specialization IN VARCHAR2 DEFAULT NULL,
    p_sort_by IN VARCHAR2 DEFAULT 'name'
)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('КАТАЛОГ ВРАЧЕЙ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ВРАЧА                  СПЕЦИАЛИЗАЦИЯ      КВАЛИФИКАЦИЯ  ОПЫТ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR doc IN (
        SELECT doctor_id, full_name, specialization, qualification, work_experience
        FROM doctors
        WHERE p_specialization IS NULL OR specialization = p_specialization
        ORDER BY 
            CASE p_sort_by
                WHEN 'id' THEN TO_CHAR(doctor_id)
                WHEN 'name' THEN full_name
                WHEN 'specialization' THEN specialization
                WHEN 'experience' THEN TO_CHAR(work_experience, '09')
                ELSE full_name
            END
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(doc.doctor_id, 3) || '  ' || 
            RPAD(doc.full_name, 22) || '  ' || 
            RPAD(doc.specialization, 18) || '  ' || 
            RPAD(NVL(doc.qualification, '-'), 12) || '  ' || 
            doc.work_experience || ' лет'
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 2. Процедура для просмотра каталога пациентов
CREATE OR REPLACE PROCEDURE admin_view_patients(
    p_gender IN CHAR DEFAULT NULL,
    p_sort_by IN VARCHAR2 DEFAULT 'name'
)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('КАТАЛОГ ПАЦИЕНТОВ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ПАЦИЕНТА                  Д.Р.       ПОЛ  ТЕЛЕФОН      МЕД.КАРТА');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR pat IN (
        SELECT patient_id, full_name, birth_date, gender, phone, medical_card_number
        FROM patients
        WHERE p_gender IS NULL OR gender = p_gender
        ORDER BY 
            CASE p_sort_by
                WHEN 'id' THEN TO_CHAR(patient_id)
                WHEN 'name' THEN full_name
                WHEN 'birthdate' THEN TO_CHAR(birth_date, 'YYYYMMDD')
                WHEN 'card' THEN medical_card_number
                ELSE full_name
            END
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(pat.patient_id, 3) || '  ' || 
            RPAD(pat.full_name, 25) || '  ' || 
            TO_CHAR(pat.birth_date, 'DD.MM.YYYY') || '  ' || 
            pat.gender || '    ' || 
            RPAD(NVL(pat.phone, '-'), 12) || '  ' || 
            pat.medical_card_number
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 3. Процедура для просмотра свободных талонов
CREATE OR REPLACE PROCEDURE admin_view_available_tickets(
    p_doctor_id IN NUMBER DEFAULT NULL,
    p_date_from IN DATE DEFAULT NULL,
    p_date_to IN DATE DEFAULT NULL
)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('СВОБОДНЫЕ ТАЛОНЫ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('ID  ВРАЧ                         СПЕЦ.   ДАТА        ВРЕМЯ  КАБ.');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR tic IN (
        SELECT t.ticket_id, d.full_name, d.specialization, 
               t.appointment_date, t.appointment_time, t.cabinet_number
        FROM available_tickets t
        JOIN doctors d ON t.doctor_id = d.doctor_id
        WHERE (p_doctor_id IS NULL OR t.doctor_id = p_doctor_id)
          AND (p_date_from IS NULL OR t.appointment_date >= p_date_from)
          AND (p_date_to IS NULL OR t.appointment_date <= p_date_to)
        ORDER BY t.appointment_date, t.appointment_time
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(tic.ticket_id, 3) || '  ' || 
            RPAD(tic.full_name, 25) || '  ' || 
            RPAD(tic.specialization, 7) || '  ' || 
            TO_CHAR(tic.appointment_date, 'DD.MM.YYYY') || '  ' || 
            tic.appointment_time || '  ' || 
            tic.cabinet_number
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 4. Процедура для просмотра заказанных талонов
CREATE OR REPLACE PROCEDURE admin_view_booked_tickets(
    p_doctor_id IN NUMBER DEFAULT NULL,
    p_patient_id IN NUMBER DEFAULT NULL,
    p_status IN VARCHAR2 DEFAULT NULL,
    p_date_from IN DATE DEFAULT NULL,
    p_date_to IN DATE DEFAULT NULL
)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ЗАКАЗАННЫЕ ТАЛОНЫ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('ID  ПАЦИЕНТ                  ВРАЧ                     ДАТА        ВРЕМЯ  СТАТУС');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR tic IN (
        SELECT b.ticket_id, p.full_name as patient_name, d.full_name as doctor_name,
               b.appointment_date, b.appointment_time, b.status
        FROM booked_tickets b
        JOIN patients p ON b.patient_id = p.patient_id
        JOIN doctors d ON b.doctor_id = d.doctor_id
        WHERE (p_doctor_id IS NULL OR b.doctor_id = p_doctor_id)
          AND (p_patient_id IS NULL OR b.patient_id = p_patient_id)
          AND (p_status IS NULL OR b.status = p_status)
          AND (p_date_from IS NULL OR b.appointment_date >= p_date_from)
          AND (p_date_to IS NULL OR b.appointment_date <= p_date_to)
        ORDER BY b.appointment_date, b.appointment_time
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(tic.ticket_id, 3) || '  ' || 
            RPAD(tic.patient_name, 22) || '  ' || 
            RPAD(tic.doctor_name, 22) || '  ' || 
            TO_CHAR(tic.appointment_date, 'DD.MM.YYYY') || '  ' || 
            tic.appointment_time || '  ' || 
            tic.status
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 5. Процедура для просмотра истории болезни
CREATE OR REPLACE PROCEDURE admin_view_medical_history(
    p_patient_id IN NUMBER DEFAULT NULL,
    p_doctor_id IN NUMBER DEFAULT NULL,
    p_date_from IN DATE DEFAULT NULL,
    p_date_to IN DATE DEFAULT NULL
)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ИСТОРИЯ БОЛЕЗНИ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('ID  ПАЦИЕНТ                  ВРАЧ                     ДАТА        ДИАГНОЗ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR rec IN (
        SELECT m.record_id, p.full_name as patient_name, d.full_name as doctor_name,
               m.visit_date, m.diagnosis
        FROM medical_history m
        JOIN patients p ON m.patient_id = p.patient_id
        JOIN doctors d ON m.doctor_id = d.doctor_id
        WHERE (p_patient_id IS NULL OR m.patient_id = p_patient_id)
          AND (p_doctor_id IS NULL OR m.doctor_id = p_doctor_id)
          AND (p_date_from IS NULL OR m.visit_date >= p_date_from)
          AND (p_date_to IS NULL OR m.visit_date <= p_date_to)
        ORDER BY m.visit_date DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(rec.record_id, 3) || '  ' || 
            RPAD(rec.patient_name, 22) || '  ' || 
            RPAD(rec.doctor_name, 22) || '  ' || 
            TO_CHAR(rec.visit_date, 'DD.MM.YYYY') || '  ' || 
            NVL(rec.diagnosis, '-')
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 6. Процедура для поиска свободного талона по ID
CREATE OR REPLACE PROCEDURE admin_find_ticket_by_id(p_ticket_id IN NUMBER)
IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count 
    FROM available_tickets 
    WHERE ticket_id = p_ticket_id;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Талон с ID ' || p_ticket_id || ' не найден');
        RETURN;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('ИНФОРМАЦИЯ О ТАЛОНЕ ID: ' || p_ticket_id);
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR tic IN (
        SELECT t.ticket_id, d.full_name as doctor_name, d.specialization,
               t.appointment_date, t.appointment_time, t.cabinet_number
        FROM available_tickets t
        JOIN doctors d ON t.doctor_id = d.doctor_id
        WHERE t.ticket_id = p_ticket_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Талон ID: ' || tic.ticket_id);
        DBMS_OUTPUT.PUT_LINE('Врач: ' || tic.doctor_name || ' (' || tic.specialization || ')');
        DBMS_OUTPUT.PUT_LINE('Дата: ' || TO_CHAR(tic.appointment_date, 'DD.MM.YYYY'));
        DBMS_OUTPUT.PUT_LINE('Время: ' || tic.appointment_time);
        DBMS_OUTPUT.PUT_LINE('Кабинет: ' || tic.cabinet_number);
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 7. Процедура для поиска врача по ID
CREATE OR REPLACE PROCEDURE admin_find_doctor_by_id(p_doctor_id IN NUMBER)
IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count 
    FROM doctors 
    WHERE doctor_id = p_doctor_id;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Врач с ID ' || p_doctor_id || ' не найден');
        RETURN;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('ИНФОРМАЦИЯ О ВРАЧЕ ID: ' || p_doctor_id);
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR doc IN (
        SELECT doctor_id, full_name, specialization, qualification, 
               work_experience, contact_phone, email
        FROM doctors
        WHERE doctor_id = p_doctor_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('ID: ' || doc.doctor_id);
        DBMS_OUTPUT.PUT_LINE('ФИО: ' || doc.full_name);
        DBMS_OUTPUT.PUT_LINE('Специализация: ' || doc.specialization);
        DBMS_OUTPUT.PUT_LINE('Квалификация: ' || NVL(doc.qualification, '-'));
        DBMS_OUTPUT.PUT_LINE('Опыт работы: ' || doc.work_experience || ' лет');
        DBMS_OUTPUT.PUT_LINE('Телефон: ' || NVL(doc.contact_phone, '-'));
        DBMS_OUTPUT.PUT_LINE('Email: ' || NVL(doc.email, '-'));
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 8. Процедура для поиска пациента по ID
CREATE OR REPLACE PROCEDURE admin_find_patient_by_id(p_patient_id IN NUMBER)
IS
    v_count NUMBER;
BEGIN
    -- Проверяем существование пациента
    SELECT COUNT(*) INTO v_count 
    FROM patients 
    WHERE patient_id = p_patient_id;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Пациент с ID ' || p_patient_id || ' не найден');
        RETURN;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('ИНФОРМАЦИЯ О ПАЦИЕНТЕ ID: ' || p_patient_id);
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    -- Используем явный курсор для избежания конфликтов имен
    FOR rec IN (
        SELECT 
            patient_id, 
            full_name, 
            TO_CHAR(birth_date, 'DD.MM.YYYY') as birth_date_str,
            gender, 
            address, 
            phone, 
            medical_card_number
            -- Убрано email, так как его нет в таблице
        FROM patients
        WHERE patient_id = p_patient_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('ID: ' || rec.patient_id);
        DBMS_OUTPUT.PUT_LINE('ФИО: ' || rec.full_name);
        DBMS_OUTPUT.PUT_LINE('Дата рождения: ' || rec.birth_date_str);
        DBMS_OUTPUT.PUT_LINE('Пол: ' || rec.gender);
        DBMS_OUTPUT.PUT_LINE('Адрес: ' || NVL(rec.address, '-'));
        DBMS_OUTPUT.PUT_LINE('Телефон: ' || NVL(rec.phone, '-'));
        DBMS_OUTPUT.PUT_LINE('Мед. карта: ' || rec.medical_card_number);
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 9. Процедура для сортировки по дате и времени
CREATE OR REPLACE PROCEDURE admin_sort_by_datetime(
    p_table IN VARCHAR2,
    p_order IN VARCHAR2 DEFAULT 'ASC'
)
IS
BEGIN
    IF p_table = 'AVAILABLE_TICKETS' THEN
        DBMS_OUTPUT.PUT_LINE('СВОБОДНЫЕ ТАЛОНЫ (СОРТИРОВКА ПО ДАТЕ И ВРЕМЕНИ ' || p_order || ')');
        DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
        
        FOR tic IN (
            SELECT t.ticket_id, d.full_name, t.appointment_date, t.appointment_time
            FROM available_tickets t
            JOIN doctors d ON t.doctor_id = d.doctor_id
            ORDER BY 
                CASE WHEN p_order = 'ASC' THEN t.appointment_date END ASC,
                CASE WHEN p_order = 'ASC' THEN t.appointment_time END ASC,
                CASE WHEN p_order = 'DESC' THEN t.appointment_date END DESC,
                CASE WHEN p_order = 'DESC' THEN t.appointment_time END DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(
                LPAD(tic.ticket_id, 5) || '  ' || 
                RPAD(tic.full_name, 25) || '  ' || 
                TO_CHAR(tic.appointment_date, 'DD.MM.YYYY') || '  ' || 
                tic.appointment_time
            );
        END LOOP;
    ELSIF p_table = 'BOOKED_TICKETS' THEN
        DBMS_OUTPUT.PUT_LINE('ЗАКАЗАННЫЕ ТАЛОНЫ (СОРТИРОВКА ПО ДАТЕ И ВРЕМЕНИ ' || p_order || ')');
        DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
        
        FOR tic IN (
            SELECT b.ticket_id, p.full_name as patient_name, b.appointment_date, b.appointment_time
            FROM booked_tickets b
            JOIN patients p ON b.patient_id = p.patient_id
            ORDER BY 
                CASE WHEN p_order = 'ASC' THEN b.appointment_date END ASC,
                CASE WHEN p_order = 'ASC' THEN b.appointment_time END ASC,
                CASE WHEN p_order = 'DESC' THEN b.appointment_date END DESC,
                CASE WHEN p_order = 'DESC' THEN b.appointment_time END DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(
                LPAD(tic.ticket_id, 5) || '  ' || 
                RPAD(tic.patient_name, 25) || '  ' || 
                TO_CHAR(tic.appointment_date, 'DD.MM.YYYY') || '  ' || 
                tic.appointment_time
            );
        END LOOP;
    ELSE
        DBMS_OUTPUT.PUT_LINE('Неподдерживаемая таблица для сортировки');
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 10. Процедура для сортировки по ФИО
CREATE OR REPLACE PROCEDURE admin_sort_by_name(
    p_table IN VARCHAR2,
    p_order IN VARCHAR2 DEFAULT 'ASC'
)
IS
BEGIN
    IF p_table = 'DOCTORS' THEN
        DBMS_OUTPUT.PUT_LINE('ВРАЧИ (СОРТИРОВКА ПО ФИО ' || p_order || ')');
        DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
        
        FOR doc IN (
            SELECT doctor_id, full_name, specialization
            FROM doctors
            ORDER BY 
                CASE WHEN p_order = 'ASC' THEN full_name END ASC,
                CASE WHEN p_order = 'DESC' THEN full_name END DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(
                LPAD(doc.doctor_id, 5) || '  ' || 
                RPAD(doc.full_name, 25) || '  ' || 
                doc.specialization
            );
        END LOOP;
    ELSIF p_table = 'PATIENTS' THEN
        DBMS_OUTPUT.PUT_LINE('ПАЦИЕНТЫ (СОРТИРОВКА ПО ФИО ' || p_order || ')');
        DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
        
        FOR pat IN (
            SELECT patient_id, full_name, medical_card_number
            FROM patients
            ORDER BY 
                CASE WHEN p_order = 'ASC' THEN full_name END ASC,
                CASE WHEN p_order = 'DESC' THEN full_name END DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(
                LPAD(pat.patient_id, 5) || '  ' || 
                RPAD(pat.full_name, 25) || '  ' || 
                pat.medical_card_number
            );
        END LOOP;
    ELSE
        DBMS_OUTPUT.PUT_LINE('Неподдерживаемая таблица для сортировки');
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 11. Процедура для фильтрации по специальности
CREATE OR REPLACE PROCEDURE admin_filter_by_specialization(p_specialization IN VARCHAR2)
IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count 
    FROM doctors 
    WHERE specialization = p_specialization;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Врачи со специализацией "' || p_specialization || '" не найдены');
        RETURN;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('ВРАЧИ СПЕЦИАЛЬНОСТИ: ' || p_specialization);
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ВРАЧА                  КВАЛИФИКАЦИЯ  ОПЫТ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR doc IN (
        SELECT doctor_id, full_name, qualification, work_experience
        FROM doctors
        WHERE specialization = p_specialization
        ORDER BY full_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(doc.doctor_id, 3) || '  ' || 
            RPAD(doc.full_name, 22) || '  ' || 
            RPAD(NVL(doc.qualification, '-'), 12) || '  ' || 
            doc.work_experience || ' лет'
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;



----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Настройка вывода
SET SERVEROUTPUT ON SIZE 1000000;
SET LINESIZE 200;
SET PAGESIZE 100;
SET FEEDBACK OFF;
SET VERIFY OFF;


-- 1. Просмотр всех врачей (с фильтрацией по специализации и сортировкой)
BEGIN
    DBMS_OUTPUT.PUT_LINE('1. Все врачи (сортировка по имени):');
   -- admin_view_doctors();
    
    DBMS_OUTPUT.PUT_LINE('1.1 Терапевты (сортировка по опыту):');
    admin_view_doctors(p_specialization => 'Терапевт', p_sort_by => 'experience');
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 2. Просмотр пациентов (с фильтрацией по полу и сортировкой)
BEGIN
    DBMS_OUTPUT.PUT_LINE('2. Все пациенты:');
    --admin_view_patients();
    
    DBMS_OUTPUT.PUT_LINE('2.1 Пациенты-женщины (сортировка по дате рождения):');
   admin_view_patients(p_gender => 'Ж', p_sort_by => 'birthdate');
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 3. Просмотр свободных талонов (с фильтрацией по врачу и датам)
BEGIN
    DBMS_OUTPUT.PUT_LINE('3. Все свободные талоны:');
    --admin_view_available_tickets();
    
    DBMS_OUTPUT.PUT_LINE('3.1 Свободные талоны врача ID=69164:');
    admin_view_available_tickets(p_doctor_id => 69164);
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 4. Просмотр заказанных талонов (с различными фильтрами)
BEGIN
    DBMS_OUTPUT.PUT_LINE('4. Все заказанные талоны:');
    admin_view_booked_tickets();
    
    DBMS_OUTPUT.PUT_LINE('4.1 Заказанные талоны врача ID=65058:');
    admin_view_booked_tickets(p_doctor_id => 65058);
    
    DBMS_OUTPUT.PUT_LINE('4.2 Заказанные талоны пациента ID=26:');
    admin_view_booked_tickets(p_patient_id => 26);
    
    DBMS_OUTPUT.PUT_LINE('4.3 Активные талоны:');
    admin_view_booked_tickets(p_status => 'отменен');
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 5. Просмотр истории болезни (с фильтрами)
BEGIN
    DBMS_OUTPUT.PUT_LINE('5. Вся история болезни:');
    admin_view_medical_history();
    
    DBMS_OUTPUT.PUT_LINE('5.1 История болезни пациента ID=26:');
    admin_view_medical_history(p_patient_id => 26);
    
    DBMS_OUTPUT.PUT_LINE('5.2 История болезни за последний месяц:');
    admin_view_medical_history(p_date_from => ADD_MONTHS(SYSDATE, -1));
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 6. Поиск свободного талона по ID
BEGIN
    DBMS_OUTPUT.PUT_LINE('6. Поиск свободного талона:');
    admin_find_ticket_by_id(100); -- Подставьте реальный ID талона
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 7. Поиск врача по ID
BEGIN
    DBMS_OUTPUT.PUT_LINE('7. Поиск врача по ID:');
    admin_find_doctor_by_id(65058); -- Подставьте реальный ID врача
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 8. Поиск пациента по ID
BEGIN
    DBMS_OUTPUT.PUT_LINE('8. Поиск пациента по ID:');
    admin_find_patient_by_id(26); -- Подставьте реальный ID пациента
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 9. Сортировка по дате и времени
BEGIN
    DBMS_OUTPUT.PUT_LINE('9. Сортировка по дате и времени:');
    admin_sort_by_datetime('AVAILABLE_TICKETS', 'DESC');
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 10. Сортировка по ФИО
BEGIN
    DBMS_OUTPUT.PUT_LINE('10. Сортировка по ФИО:');
    admin_sort_by_name('DOCTORS', 'ASC');
    admin_sort_by_name('PATIENTS', 'DESC');
END;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- 11. Фильтрация по специальности
BEGIN
    DBMS_OUTPUT.PUT_LINE('11. Фильтрация по специальности:');
    admin_filter_by_specialization('Терапевт');
END;
