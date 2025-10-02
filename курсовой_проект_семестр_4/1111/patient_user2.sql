-- процедура бронирования талона
CREATE OR REPLACE PROCEDURE book_ticket_by_patient(
    p_ticket_id IN NUMBER,
    p_patient_id IN NUMBER DEFAULT 26,
    p_status IN VARCHAR2 DEFAULT 'Подтвержден'
)
AUTHID CURRENT_USER  -- Выполняется с правами вызывающего пользователя
AS
    v_doctor_id          NUMBER;
    v_appointment_date   DATE;
    v_appointment_time   VARCHAR2(5);
    v_cabinet_number     VARCHAR2(10);
    v_patient_exists     NUMBER;
BEGIN
    -- Проверка, что пациент существует
    SELECT COUNT(*) INTO v_patient_exists
    FROM patients
    WHERE patient_id = p_patient_id;
    
    IF v_patient_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Пациент с ID ' || p_patient_id || ' не найден.');
    END IF;

    -- Проверка, что талон доступен
    BEGIN
        SELECT doctor_id, appointment_date, appointment_time, cabinet_number
        INTO v_doctor_id, v_appointment_date, v_appointment_time, v_cabinet_number
        FROM available_tickets
        WHERE ticket_id = p_ticket_id
        FOR UPDATE;  -- Блокируем запись на время транзакции
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'Талон с ID ' || p_ticket_id || ' не найден или уже забронирован.');
    END;

    -- Перенос талона в booked_tickets
    INSERT INTO booked_tickets (
        patient_id,
        doctor_id,
        appointment_date,
        appointment_time,
        status,
        creation_date
    ) VALUES (
        p_patient_id,
        v_doctor_id,
        v_appointment_date,
        v_appointment_time,
        p_status,
        SYSDATE
    );

    -- Удаление из available_tickets
    DELETE FROM available_tickets 
    WHERE ticket_id = p_ticket_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Талон успешно забронирован для пациента ' || p_patient_id || '!');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при бронировании: ' || SQLERRM);
        RAISE;
END book_ticket_by_patient;

EXEC book_ticket_by_patient(p_ticket_id => 272697); --188381  8197 190686  3443
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

--просмотр конкретного талона в списке свободных таонов как подтверждение что он есть
CREATE OR REPLACE PROCEDURE find_in_available_tickets(
    p_ticket_id IN NUMBER
) AS
    v_result SYS_REFCURSOR;
    v_count NUMBER := 0;
BEGIN
    -- Сначала проверяем наличие записи
    SELECT COUNT(*) INTO v_count
    FROM available_tickets
    WHERE ticket_id = p_ticket_id;
    
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Талон с ID ' || p_ticket_id || ' не найден в свободных талонах.');
        RETURN;
    END IF;
    
    -- Если запись есть, открываем курсор
    OPEN v_result FOR
        SELECT 
            at.ticket_id,
            d.full_name AS doctor_name,
            d.specialization,
            TO_CHAR(at.appointment_date, 'DD.MM.YYYY') AS appointment_date,
            at.appointment_time,
            at.cabinet_number
        FROM 
            available_tickets at
        JOIN 
            doctors d ON at.doctor_id = d.doctor_id
        WHERE 
            at.ticket_id = p_ticket_id;
    
    DBMS_SQL.RETURN_RESULT(v_result);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
END find_in_available_tickets;

EXEC find_in_available_tickets(3443);
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- просмотр талонов у пациента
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

--удаление (отмена) талона
CREATE OR REPLACE PROCEDURE cancel_patient_ticket(
    p_ticket_id IN NUMBER,
    p_patient_id IN NUMBER DEFAULT 26
)
AUTHID CURRENT_USER
AS
    v_doctor_id          NUMBER;
    v_appointment_date   DATE;
    v_appointment_time   VARCHAR2(5);
    v_ticket_exists      NUMBER;
    v_status             VARCHAR2(20);
BEGIN
    -- Проверка, что талон существует у пациента
    SELECT COUNT(*) INTO v_ticket_exists
    FROM booked_tickets
    WHERE ticket_id = p_ticket_id
    AND patient_id = p_patient_id;
    
    IF v_ticket_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Талон с ID ' || p_ticket_id || ' не найден у пациента ' || p_patient_id || ' или не принадлежит ему.');
    END IF;
    
    -- Получаем информацию о талоне
    SELECT 
        doctor_id, 
        appointment_date, 
        appointment_time, 
        status
    INTO 
        v_doctor_id, 
        v_appointment_date, 
        v_appointment_time, 
        v_status
    FROM booked_tickets
    WHERE ticket_id = p_ticket_id
    AND patient_id = p_patient_id
    FOR UPDATE;  -- Блокируем запись на время транзакции
    
    -- Проверяем статус талона
    IF v_status = 'Отменен' THEN
        RAISE_APPLICATION_ERROR(-20004, 'Талон уже был отменен ранее.');
    END IF;
    
    -- Переносим талон обратно в available_tickets
    INSERT INTO available_tickets (
        ticket_id,
        doctor_id,
        appointment_date,
        appointment_time
    ) VALUES (
        p_ticket_id,
        v_doctor_id,
        v_appointment_date,
        v_appointment_time
    );
    
    -- Удаляем из booked_tickets
    DELETE FROM booked_tickets 
    WHERE ticket_id = p_ticket_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Талон ' || p_ticket_id || ' успешно отменен и возвращен в список доступных.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при отмене талона: ' || SQLERRM);
        RAISE;
END cancel_patient_ticket;

-- Пример вызова процедуры для отмены талона с ID 3443 у пациента с ID 26
BEGIN
    DBMS_OUTPUT.PUT_LINE('Попытка отменить талон...');
    cancel_patient_ticket(p_ticket_id => 116);
END;
