-- 1. Управление пациентами
-- 1.1. Добавление нового пациента
CREATE OR REPLACE PROCEDURE add_patient(
    p_full_name IN VARCHAR2,
    p_birth_date IN DATE,
    p_gender IN CHAR,
    p_address IN VARCHAR2 DEFAULT NULL,
    p_phone IN VARCHAR2 DEFAULT NULL,
    p_medical_card_number IN VARCHAR2,
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
)
AS
    v_patient_id NUMBER;
BEGIN
    INSERT INTO patients (
        full_name,
        birth_date,
        gender,
        address,
        phone,
        medical_card_number,
        login,
        password
    ) VALUES (
        p_full_name,
        p_birth_date,
        p_gender,
        p_address,
        p_phone,
        p_medical_card_number,
        p_login,
        p_password
    )
    RETURNING patient_id INTO v_patient_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Пациент успешно добавлен с ID: ' || v_patient_id);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении пациента: ' || SQLERRM);
        RAISE;
END add_patient;

-- 1.2. Редактирование пациента по ID
CREATE OR REPLACE PROCEDURE update_patient(
    p_patient_id IN NUMBER,
    p_full_name IN VARCHAR2 DEFAULT NULL,
    p_birth_date IN DATE DEFAULT NULL,
    p_gender IN CHAR DEFAULT NULL,
    p_address IN VARCHAR2 DEFAULT NULL,
    p_phone IN VARCHAR2 DEFAULT NULL,
    p_medical_card_number IN VARCHAR2 DEFAULT NULL,
    p_login IN VARCHAR2 DEFAULT NULL,
    p_password IN VARCHAR2 DEFAULT NULL
)
AS
    v_count NUMBER;
BEGIN
    -- Проверка существования пациента
    SELECT COUNT(*) INTO v_count FROM patients WHERE patient_id = p_patient_id;
    
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Пациент с ID ' || p_patient_id || ' не найден');
    END IF;
    
    UPDATE patients
    SET 
        full_name = NVL(p_full_name, full_name),
        birth_date = NVL(p_birth_date, birth_date),
        gender = NVL(p_gender, gender),
        address = NVL(p_address, address),
        phone = NVL(p_phone, phone),
        medical_card_number = NVL(p_medical_card_number, medical_card_number),
        login = NVL(p_login, login),
        password = NVL(p_password, password)
    WHERE 
        patient_id = p_patient_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Данные пациента ID ' || p_patient_id || ' успешно обновлены');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при обновлении пациента: ' || SQLERRM);
        RAISE;
END update_patient;

--1.3. Удаление пациента по ID
CREATE OR REPLACE PROCEDURE delete_patient(
    p_patient_id IN NUMBER
)
AS
    v_count NUMBER;
BEGIN
    -- Проверка существования пациента
    SELECT COUNT(*) INTO v_count FROM patients WHERE patient_id = p_patient_id;
    
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Пациент с ID ' || p_patient_id || ' не найден');
    END IF;
    
    DELETE FROM patients WHERE patient_id = p_patient_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Пациент ID ' || p_patient_id || ' успешно удален');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при удалении пациента: ' || SQLERRM);
        RAISE;
END delete_patient;

--1.4. Просмотр пациента по ID
CREATE OR REPLACE PROCEDURE get_patient_by_id(
    p_patient_id IN NUMBER
)
AS
    v_result SYS_REFCURSOR;
BEGIN
    OPEN v_result FOR
        SELECT 
            patient_id,
            full_name,
            TO_CHAR(birth_date, 'DD.MM.YYYY') AS birth_date,
            gender,
            address,
            phone,
            medical_card_number,
            login
        FROM 
            patients
        WHERE 
            patient_id = p_patient_id;
    
    DBMS_SQL.RETURN_RESULT(v_result);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Пациент с ID ' || p_patient_id || ' не найден');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
END get_patient_by_id;

--2. Управление врачами
--2.1. Добавление нового врача
CREATE OR REPLACE PROCEDURE add_doctor(
    p_full_name IN VARCHAR2,
    p_specialization IN VARCHAR2,
    p_qualification IN VARCHAR2 DEFAULT NULL,
    p_work_experience IN NUMBER DEFAULT NULL,
    p_contact_phone IN VARCHAR2 DEFAULT NULL,
    p_email IN VARCHAR2 DEFAULT NULL,
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
)
AS
    v_doctor_id NUMBER;
BEGIN
    INSERT INTO doctors (
        full_name,
        specialization,
        qualification,
        work_experience,
        contact_phone,
        email,
        login,
        password
    ) VALUES (
        p_full_name,
        p_specialization,
        p_qualification,
        p_work_experience,
        p_contact_phone,
        p_email,
        p_login,
        p_password
    )
    RETURNING doctor_id INTO v_doctor_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Врач успешно добавлен с ID: ' || v_doctor_id);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении врача: ' || SQLERRM);
        RAISE;
END add_doctor;
/

--2.2. Редактирование врача по ID
CREATE OR REPLACE PROCEDURE update_doctor(
    p_doctor_id IN NUMBER,
    p_full_name IN VARCHAR2 DEFAULT NULL,
    p_specialization IN VARCHAR2 DEFAULT NULL,
    p_qualification IN VARCHAR2 DEFAULT NULL,
    p_work_experience IN NUMBER DEFAULT NULL,
    p_contact_phone IN VARCHAR2 DEFAULT NULL,
    p_email IN VARCHAR2 DEFAULT NULL,
    p_login IN VARCHAR2 DEFAULT NULL,
    p_password IN VARCHAR2 DEFAULT NULL
)
AS
    v_count NUMBER;
BEGIN
    -- Проверка существования врача
    SELECT COUNT(*) INTO v_count FROM doctors WHERE doctor_id = p_doctor_id;
    
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Врач с ID ' || p_doctor_id || ' не найден');
    END IF;
    
    UPDATE doctors
    SET 
        full_name = NVL(p_full_name, full_name),
        specialization = NVL(p_specialization, specialization),
        qualification = NVL(p_qualification, qualification),
        work_experience = NVL(p_work_experience, work_experience),
        contact_phone = NVL(p_contact_phone, contact_phone),
        email = NVL(p_email, email),
        login = NVL(p_login, login),
        password = NVL(p_password, password)
    WHERE 
        doctor_id = p_doctor_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Данные врача ID ' || p_doctor_id || ' успешно обновлены');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при обновлении врача: ' || SQLERRM);
        RAISE;
END update_doctor;

--2.3. Удаление врача по ID
CREATE OR REPLACE PROCEDURE delete_doctor(
    p_doctor_id IN NUMBER
)
AS
    v_count NUMBER;
BEGIN
    -- Проверка существования врача
    SELECT COUNT(*) INTO v_count FROM doctors WHERE doctor_id = p_doctor_id;
    
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Врач с ID ' || p_doctor_id || ' не найден');
    END IF;
    
    DELETE FROM doctors WHERE doctor_id = p_doctor_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Врач ID ' || p_doctor_id || ' успешно удален');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при удалении врача: ' || SQLERRM);
        RAISE;
END delete_doctor;

--2.4. Просмотр врача по ID
CREATE OR REPLACE PROCEDURE get_doctor_by_id(
    p_doctor_id IN NUMBER
)
AS
    v_result SYS_REFCURSOR;
BEGIN
    OPEN v_result FOR
        SELECT 
            doctor_id,
            full_name,
            specialization,
            qualification,
            work_experience,
            contact_phone,
            email,
            login
        FROM 
            doctors
        WHERE 
            doctor_id = p_doctor_id;
    
    DBMS_SQL.RETURN_RESULT(v_result);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Врач с ID ' || p_doctor_id || ' не найден');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
END get_doctor_by_id;

--3. Управление свободными талонами
-- 3.1. Добавление свободного талона
CREATE OR REPLACE PROCEDURE add_available_ticket(
    p_doctor_id IN NUMBER,
    p_appointment_date IN DATE,
    p_appointment_time IN VARCHAR2,
    p_cabinet_number IN VARCHAR2
)
AS
    v_count NUMBER;
    v_ticket_id NUMBER;
BEGIN
    -- Проверка существования врача
    SELECT COUNT(*) INTO v_count FROM doctors WHERE doctor_id = p_doctor_id;
    
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Врач с ID ' || p_doctor_id || ' не найден');
    END IF;
    
    INSERT INTO available_tickets (
        doctor_id,
        appointment_date,
        appointment_time,
        cabinet_number
    ) VALUES (
        p_doctor_id,
        p_appointment_date,
        p_appointment_time,
        p_cabinet_number
    )
    RETURNING ticket_id INTO v_ticket_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Свободный талон успешно добавлен с ID: ' || v_ticket_id);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении талона: ' || SQLERRM);
        RAISE;
END add_available_ticket;
/

--3.2. Редактирование свободного талона по ID
CREATE OR REPLACE PROCEDURE update_available_ticket(
    p_ticket_id IN NUMBER,
    p_doctor_id IN NUMBER DEFAULT NULL,
    p_appointment_date IN DATE DEFAULT NULL,
    p_appointment_time IN VARCHAR2 DEFAULT NULL,
    p_cabinet_number IN VARCHAR2 DEFAULT NULL
)
AS
    v_count NUMBER;
BEGIN
    -- Проверка существования талона
    SELECT COUNT(*) INTO v_count FROM available_tickets WHERE ticket_id = p_ticket_id;
    
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'Талон с ID ' || p_ticket_id || ' не найден');
    END IF;
    
    -- Проверка существования врача, если указан новый doctor_id
    IF p_doctor_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count FROM doctors WHERE doctor_id = p_doctor_id;
        
        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'Врач с ID ' || p_doctor_id || ' не найден');
        END IF;
    END IF;
    
    UPDATE available_tickets
    SET 
        doctor_id = NVL(p_doctor_id, doctor_id),
        appointment_date = NVL(p_appointment_date, appointment_date),
        appointment_time = NVL(p_appointment_time, appointment_time),
        cabinet_number = NVL(p_cabinet_number, cabinet_number)
    WHERE 
        ticket_id = p_ticket_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Талон ID ' || p_ticket_id || ' успешно обновлен');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при обновлении талона: ' || SQLERRM);
        RAISE;
END update_available_ticket;

--3.3. Удаление свободного талона по ID
CREATE OR REPLACE PROCEDURE delete_available_ticket(
    p_ticket_id IN NUMBER
)
AS
    v_count NUMBER;
BEGIN
    -- Проверка существования талона
    SELECT COUNT(*) INTO v_count FROM available_tickets WHERE ticket_id = p_ticket_id;
    
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20007, 'Талон с ID ' || p_ticket_id || ' не найден');
    END IF;
    
    DELETE FROM available_tickets WHERE ticket_id = p_ticket_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Талон ID ' || p_ticket_id || ' успешно удален');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при удалении талона: ' || SQLERRM);
        RAISE;
END delete_available_ticket;

--3.4. Просмотр свободного талона по ID
CREATE OR REPLACE PROCEDURE get_available_ticket_by_id(
    p_ticket_id IN NUMBER
)
AS
    v_result SYS_REFCURSOR;
BEGIN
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
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Талон с ID ' || p_ticket_id || ' не найден');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
END get_available_ticket_by_id;


-- 1.1. Добавление нового пациента
BEGIN
  add_patient(
    p_full_name => 'Кантарович Виктория Сергеевна',
    p_birth_date => TO_DATE('15.05.1985', 'DD.MM.YYYY'),
    p_gender => 'M',
    p_address => 'г. Москва, ул. Ленина, д. 10',
    p_phone => '+79991234567',
    p_medical_card_number => 'MC12345678',
    p_login => 'ivanov_ii',
    p_password => 'securepass123'
  );
END;
/

-- 1.2. Редактирование пациента по ID 
BEGIN
  update_patient(
    p_patient_id => 302,
    p_phone => '+79998765432',
    p_address => 'г. Москва, ул. Пушкина, д. 15'
  );
END;
/

-- 1.3. Удаление пациента по ID (например, ID=1)
BEGIN
  delete_patient(p_patient_id => 302);
END;
/

-- 1.4. Просмотр пациента по ID (например, ID=1)
BEGIN
  get_patient_by_id(p_patient_id => 302);
END;
/


-- 2.1. Добавление нового врача
BEGIN
  add_doctor(
    p_full_name => 'Петрова Мария Сергеевна',
    p_specialization => 'Терапевт',
    p_qualification => 'Высш. кат.', -- Сокращенная форма (11 символов)
    p_work_experience => 10,
    p_contact_phone => '+79987654321',
    p_email => 'petrova@clinic.ru',
    p_login => 'petrova_ms',
    p_password => 'doctorpass456'
  );
END;
/

-- 2.2. Редактирование врача по ID (например, ID=1)
BEGIN
  update_doctor(
    p_doctor_id => 176490,
    p_email => 'petrova_new@clinic.ru',
    p_contact_phone => '+79987651234'
  );
END;
/

-- 2.3. Удаление врача по ID (например, ID=1)
BEGIN
  delete_doctor(p_doctor_id => 176490);
END;
/

-- 2.4. Просмотр врача по ID (например, ID=1)
BEGIN
  get_doctor_by_id(p_doctor_id => 176490);
END;
/


-- 3.1. Добавление свободного талона
BEGIN
  add_available_ticket(
    p_doctor_id => 65058,
    p_appointment_date => TO_DATE('20.06.2023', 'DD.MM.YYYY'),
    p_appointment_time => '09:00',
    p_cabinet_number => '101'
  );
END;
/

-- 3.2. Редактирование свободного талона по ID 
BEGIN
  update_available_ticket(
    p_ticket_id =>  272696,
    p_appointment_time => '10:00',
    p_cabinet_number => '102'
  );
END;
/

-- 3.3. Удаление свободного талона по ID 
BEGIN
  delete_available_ticket(p_ticket_id =>  272696);
END;
/

-- 3.4. Просмотр свободного талона по ID 
BEGIN
  get_available_ticket_by_id(p_ticket_id =>  272696);
END;
/