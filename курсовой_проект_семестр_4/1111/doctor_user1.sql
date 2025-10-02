-- 1. Процедура для просмотра всех пациентов
CREATE OR REPLACE PROCEDURE view_all_patients
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ПАЦИЕНТА                  Д.Р.       ПОЛ  ТЕЛЕФОН      МЕД.КАРТА');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR pat IN (
        SELECT patient_id, full_name, TO_CHAR(birth_date, 'DD.MM.YYYY') as birth_date, 
               gender, phone, medical_card_number
        FROM patients
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(pat.patient_id, 3) || '  ' || 
            RPAD(pat.full_name, 25) || '  ' || 
            pat.birth_date || '  ' || 
            pat.gender || '    ' || 
            RPAD(NVL(pat.phone, '-'), 12) || '  ' || 
            pat.medical_card_number
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 2. Процедура для просмотра всех пациентов с сортировкой по ФИО
CREATE OR REPLACE PROCEDURE view_all_patients_sorted
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ПАЦИЕНТА                  Д.Р.       ПОЛ  ТЕЛЕФОН      МЕД.КАРТА');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR pat IN (
        SELECT patient_id, full_name, TO_CHAR(birth_date, 'DD.MM.YYYY') as birth_date, 
               gender, phone, medical_card_number
        FROM patients
        ORDER BY full_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(pat.patient_id, 3) || '  ' || 
            RPAD(pat.full_name, 25) || '  ' || 
            pat.birth_date || '  ' || 
            pat.gender || '    ' || 
            RPAD(NVL(pat.phone, '-'), 12) || '  ' || 
            pat.medical_card_number
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 3. Процедура для просмотра истории болезни с фильтрацией по пациенту
CREATE OR REPLACE PROCEDURE view_patient_history(p_patient_id IN NUMBER)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ЗАПИСЬ  ДАТА        ВРАЧ                     СПЕЦИАЛИЗАЦИЯ  ДИАГНОЗ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR rec IN (
        SELECT m.record_id, TO_CHAR(m.visit_date, 'DD.MM.YYYY') as visit_date, 
               d.full_name as doctor_name, d.specialization,
               m.diagnosis
        FROM medical_history m
        JOIN doctors d ON m.doctor_id = d.doctor_id
        WHERE m.patient_id = p_patient_id
        ORDER BY m.visit_date DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(rec.record_id, 6) || '  ' || 
            rec.visit_date || '  ' || 
            RPAD(rec.doctor_name, 25) || '  ' || 
            RPAD(rec.specialization, 15) || '  ' || 
            NVL(rec.diagnosis, '-')
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


--  Процедура для просмотра истории болезни пациента с ID=26
CREATE OR REPLACE PROCEDURE view_patient_26_history
IS
BEGIN
    view_patient_history(26);
END;


-- 4. Процедура для просмотра заказанных талонов
CREATE OR REPLACE PROCEDURE view_doctor_tickets(p_doctor_id IN NUMBER)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ТАЛОН  ПАЦИЕНТ                  ДАТА        ВРЕМЯ  КАБИНЕТ  СТАТУС');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR tic IN (
        SELECT b.ticket_id, p.full_name as patient_name, 
               TO_CHAR(b.appointment_date, 'DD.MM.YYYY') as app_date,
               b.appointment_time, b.status
        FROM booked_tickets b
        JOIN patients p ON b.patient_id = p.patient_id
        WHERE b.doctor_id = p_doctor_id
        ORDER BY b.appointment_date, b.appointment_time
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(tic.ticket_id, 5) || '  ' || 
            RPAD(tic.patient_name, 25) || '  ' || 
            tic.app_date || '  ' || 
            tic.appointment_time || '  ' || 
            tic.status
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;



-- 5. Процедура для поиска пациентов по фамилии
CREATE OR REPLACE PROCEDURE search_patients_by_name(p_name_part IN VARCHAR2)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ПАЦИЕНТА                  Д.Р.       ПОЛ  ТЕЛЕФОН');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR pat IN (
        SELECT patient_id, full_name, TO_CHAR(birth_date, 'DD.MM.YYYY') as birth_date, 
               gender, phone
        FROM patients
        WHERE UPPER(full_name) LIKE '%' || UPPER(p_name_part) || '%'
        ORDER BY full_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(pat.patient_id, 3) || '  ' || 
            RPAD(pat.full_name, 25) || '  ' || 
            pat.birth_date || '  ' || 
            pat.gender || '    ' || 
            NVL(pat.phone, '-')
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 6. Процедура для сортировки пациентов по дате рождения
CREATE OR REPLACE PROCEDURE view_patients_sorted_by_birthdate
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('Сортировка пациентов по дате рождения (год -> месяц -> день)');
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ПАЦИЕНТА                  ДАТА РОЖД.  ПОЛ  ТЕЛЕФОН');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR rec IN (
        SELECT 
            patient_id, 
            full_name, 
            birth_date,
            TO_CHAR(birth_date, 'DD.MM.YYYY') as birth_date_str,
            gender, 
            phone
        FROM patients
        ORDER BY 
            EXTRACT(YEAR FROM birth_date) DESC,  -- Сначала по году (новые -> старые)
            EXTRACT(MONTH FROM birth_date),      -- Затем по месяцу
            EXTRACT(DAY FROM birth_date)         -- Затем по дню
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(rec.patient_id, 3) || '  ' || 
            RPAD(rec.full_name, 25) || '  ' || 
            rec.birth_date_str || '  ' || 
            rec.gender || '    ' || 
            NVL(rec.phone, '-')
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;


-- 7. Процедура для фильтрации пациентов по полу
CREATE OR REPLACE PROCEDURE filter_patients_by_gender(p_gender IN CHAR)
IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('ID  ФИО ПАЦИЕНТА                  Д.Р.       ТЕЛЕФОН      МЕД.КАРТА');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    FOR pat IN (
        SELECT patient_id, full_name, TO_CHAR(birth_date, 'DD.MM.YYYY') as birth_date, 
               phone, medical_card_number
        FROM patients
        WHERE gender = p_gender
        ORDER BY full_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            LPAD(pat.patient_id, 3) || '  ' || 
            RPAD(pat.full_name, 25) || '  ' || 
            pat.birth_date || '  ' || 
            RPAD(NVL(pat.phone, '-'), 12) || '  ' || 
            pat.medical_card_number
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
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
    -- 1. Просмотр всех пациентов
    DBMS_OUTPUT.PUT_LINE('1. СПИСОК ВСЕХ ПАЦИЕНТОВ:');
    print_separator;
    view_all_patients;
    DBMS_OUTPUT.PUT_LINE(CHR(10)); -- Пустая строка
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 2. Просмотр пациентов с сортировкой
    DBMS_OUTPUT.PUT_LINE('2. СПИСОК ПАЦИЕНТОВ (СОРТИРОВКА ПО ФИО):');
    print_separator;
    view_all_patients_sorted;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 3. История болезни пациента (ID=26)
    DBMS_OUTPUT.PUT_LINE('3. ИСТОРИЯ БОЛЕЗНИ ПАЦИЕНТА (ID=26):');
    print_separator;
    view_patient_26_history;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 4. Заказанные талоны врача (ID=65058)
    DBMS_OUTPUT.PUT_LINE('4. ЗАКАЗАННЫЕ ТАЛОНЫ ВРАЧА (ID=65058):');
    print_separator;
    view_doctor_tickets(65058);
    DBMS_OUTPUT.PUT_LINE(CHR(10));
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 5. Поиск пациентов по фамилии
    DBMS_OUTPUT.PUT_LINE('5. РЕЗУЛЬТАТЫ ПОИСКА ПАЦИЕНТОВ ПО ФАМИЛИИ "ИВАНОВ":');
    print_separator;
    search_patients_by_name('Григорьев');
    DBMS_OUTPUT.PUT_LINE(CHR(10));
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 6. Сортировка пациентов по дате рождения
    DBMS_OUTPUT.PUT_LINE('6. СПИСОК ПАЦИЕНТОВ (СОРТИРОВКА ПО ДАТЕ РОЖДЕНИЯ):');
    print_separator;
    view_patients_sorted_by_birthdate;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- 7. Фильтрация пациентов по полу (Ж)
    DBMS_OUTPUT.PUT_LINE('7. СПИСОК ПАЦИЕНТОВ (ПОЛ: ЖЕНСКИЙ):');
    print_separator;
    filter_patients_by_gender('Ж');
    DBMS_OUTPUT.PUT_LINE(CHR(10));
END;




