-- Процедура для просмотра всех врачей
CREATE OR REPLACE PROCEDURE view_all_doctors
IS
BEGIN
    FOR doc IN (
        SELECT doctor_id, full_name, specialization, qualification 
        FROM doctors
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(doc.doctor_id || ' | ' || doc.full_name || ' | ' || 
                            doc.specialization || ' | ' || doc.qualification);
    END LOOP;
END;


-- Процедура для просмотра всех врачей с сортировкой по ФИО
CREATE OR REPLACE PROCEDURE view_all_doctors_sorted
IS
BEGIN
    FOR doc IN (
        SELECT doctor_id, full_name, specialization, qualification 
        FROM doctors
        ORDER BY full_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(doc.doctor_id || ' | ' || doc.full_name || ' | ' || 
                            doc.specialization || ' | ' || doc.qualification);
    END LOOP;
END;


-- Процедура для просмотра свободных талонов с фильтрацией по специальности
CREATE OR REPLACE PROCEDURE view_available_tickets(p_specialization IN VARCHAR2 DEFAULT NULL)
IS
BEGIN
    FOR tic IN (
        SELECT t.ticket_id, d.full_name, d.specialization, 
               t.appointment_date, t.appointment_time, t.cabinet_number
        FROM available_tickets t
        JOIN doctors d ON t.doctor_id = d.doctor_id
        WHERE d.specialization = p_specialization OR p_specialization IS NULL
        ORDER BY t.appointment_date, t.appointment_time
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(tic.ticket_id || ' | ' || tic.full_name || ' | ' || 
                            tic.specialization || ' | ' || tic.appointment_date || ' | ' || 
                            tic.appointment_time || ' | ' || tic.cabinet_number);
    END LOOP;
END;


CREATE OR REPLACE PROCEDURE view_patient_tickets(
    p_patient_id IN NUMBER
)
IS
    v_patient_exists NUMBER;
BEGIN
    -- Проверяем существование пациента
    SELECT COUNT(*) INTO v_patient_exists
    FROM patients
    WHERE patient_id = p_patient_id;
    
    IF v_patient_exists = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Пациент с ID ' || p_patient_id || ' не найден.');
        RETURN;
    END IF;
    DBMS_OUTPUT.PUT_LINE('ID талона | Дата приема | Время | Врач | Кабинет | Статус');
    DBMS_OUTPUT.PUT_LINE('-----------------------------------------------------------');
    
    FOR ticket IN (
        SELECT 
            bt.ticket_id,
            TO_CHAR(bt.appointment_date, 'DD.MM.YYYY') AS appointment_date,
            bt.appointment_time,
            d.full_name AS doctor_name,
            bt.status
        FROM 
            booked_tickets bt
        JOIN 
            doctors d ON bt.doctor_id = d.doctor_id
        WHERE 
            bt.patient_id = p_patient_id
        ORDER BY 
            bt.appointment_date DESC, 
            bt.appointment_time
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            ticket.ticket_id || ' | ' ||
            ticket.appointment_date || ' | ' ||
            ticket.appointment_time || ' | ' ||
            ticket.doctor_name || ' | ' ||
            ticket.status
        );
    END LOOP;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
END view_patient_tickets;


-- Процедура для поиска врачей по фамилии
CREATE OR REPLACE PROCEDURE search_doctors_by_name(p_name_part IN VARCHAR2)
IS
BEGIN
    FOR doc IN (
        SELECT doctor_id, full_name, specialization
        FROM doctors
        WHERE UPPER(full_name) LIKE '%' || UPPER(p_name_part) || '%'
        ORDER BY full_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(doc.doctor_id || ' | ' || doc.full_name || ' | ' || 
                            doc.specialization);
    END LOOP;
END;


-- Процедура для просмотра талонов пациента с сортировкой
CREATE OR REPLACE PROCEDURE view_patient_tickets_sorted(
    p_patient_id IN NUMBER,
    p_sort_order IN VARCHAR2 DEFAULT 'ASC'
)
IS
BEGIN
    IF p_sort_order = 'ASC' THEN
        FOR tic IN (
            SELECT ticket_id, appointment_date, appointment_time
            FROM booked_tickets
            WHERE patient_id = p_patient_id
            ORDER BY appointment_date, appointment_time
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(tic.ticket_id || ' | ' || tic.appointment_date || ' | ' || 
                                tic.appointment_time);
        END LOOP;
    ELSE
        FOR tic IN (
            SELECT ticket_id, appointment_date, appointment_time
            FROM booked_tickets
            WHERE patient_id = p_patient_id
            ORDER BY appointment_date DESC, appointment_time DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(tic.ticket_id || ' | ' || tic.appointment_date || ' | ' || 
                                tic.appointment_time);
        END LOOP;
    END IF;
END;


-- Процедура для просмотра истории болезни пациента
CREATE OR REPLACE PROCEDURE view_medical_history(p_patient_id IN NUMBER)
IS
BEGIN
    FOR rec IN (
        SELECT m.record_id, m.visit_date, d.full_name AS doctor_name, 
               d.specialization, m.diagnosis, m.treatment, 
               m.recommendations, m.prescriptions
        FROM medical_history m
        JOIN doctors d ON m.doctor_id = d.doctor_id
        WHERE m.patient_id = p_patient_id
        ORDER BY m.visit_date DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(rec.record_id || ' | ' || rec.visit_date || ' | ' || 
                            rec.doctor_name || ' | ' || rec.specialization || ' | ' || 
                            rec.diagnosis || ' | ' || rec.treatment || ' | ' || 
                            rec.recommendations || ' | ' || rec.prescriptions);
    END LOOP;
END;
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Настройка вывода
SET SERVEROUTPUT ON SIZE 1000000;
SET LINESIZE 200;
SET PAGESIZE 100;
SET FEEDBACK OFF;
SET VERIFY OFF;

-- Процедура для вывода разделителя
CREATE OR REPLACE PROCEDURE print_separator IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Вызов процедур с форматированием
BEGIN
    -- 1. Просмотр всех врачей
    DBMS_OUTPUT.PUT_LINE('1. СПИСОК ВСЕХ ВРАЧЕЙ:');
    print_separator;
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ВРАЧА                     СПЕЦИАЛИЗАЦИЯ      КВАЛИФИКАЦИЯ');
    print_separator;
    view_all_doctors;
    print_separator;
    DBMS_OUTPUT.PUT_LINE(CHR(10)); -- Пустая строка
    END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 2. Просмотр врачей с сортировкой
    DBMS_OUTPUT.PUT_LINE('2. СПИСОК ВРАЧЕЙ (СОРТИРОВКА ПО ФИО):');
    print_separator;
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ВРАЧА                     СПЕЦИАЛИЗАЦИЯ      КВАЛИФИКАЦИЯ');
    print_separator;
    view_all_doctors_sorted;
    print_separator;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
    END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 3. Свободные талоны терапевтов(с фильтрацией)
    DBMS_OUTPUT.PUT_LINE('3. СВОБОДНЫЕ ТАЛОНЫ ТЕРАПЕВТОВ:');
    print_separator;
    DBMS_OUTPUT.PUT_LINE('ID  ВРАЧ                         СПЕЦ.   ДАТА        ВРЕМЯ  КАБ.');
    print_separator;
    view_available_tickets('Терапевт');
    print_separator;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
        END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 4. Все свободные талоны
    DBMS_OUTPUT.PUT_LINE('4. ВСЕ СВОБОДНЫЕ ТАЛОНЫ:');
    print_separator;
    DBMS_OUTPUT.PUT_LINE('ID  ВРАЧ                         СПЕЦ.   ДАТА        ВРЕМЯ  КАБ.');
    print_separator;
    view_available_tickets;
    print_separator;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
        END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 5. Талоны пациента
    DBMS_OUTPUT.PUT_LINE('5. ТАЛОНЫ ПАЦИЕНТА (ID=26):');
    print_separator;
    DBMS_OUTPUT.PUT_LINE('ID  ДАТА ВИЗИТА       ВРАЧ                     ДИАГНОЗ              ЛЕЧЕНИЕ');
    print_separator;
    view_patient_tickets(26);
    print_separator;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
        END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 6. Поиск врачей
    DBMS_OUTPUT.PUT_LINE('6. РЕЗУЛЬТАТЫ ПОИСКА ВРАЧЕЙ ПО ФАМИЛИИ "ИВАНОВ":');
    print_separator;
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ВРАЧА                     СПЕЦИАЛИЗАЦИЯ');
    print_separator;
    search_doctors_by_name('Иванов');
    print_separator;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
        END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 7. История болезни
    DBMS_OUTPUT.PUT_LINE('7. ИСТОРИЯ БОЛЕЗНИ ПАЦИЕНТА (ID=26):');
    print_separator;
    DBMS_OUTPUT.PUT_LINE('ID  ДАТА        ВРАЧ                     СПЕЦ.      ДИАГНОЗ              ЛЕЧЕНИЕ');
    print_separator;
    view_medical_history(26);
    print_separator;
END;



