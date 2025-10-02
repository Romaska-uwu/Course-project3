





















-- Подключитесь как администратор (SYS/SYSTEM) и выполните:
GRANT CREATE PROCEDURE TO admin_user;
GRANT CREATE ANY PROCEDURE TO admin_user;
GRANT EXECUTE ON DBMS_CRYPTO TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.doctors TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.patients TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.available_tickets TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.medical_history TO admin_user;



CREATE OR REPLACE PACKAGE admin_doctors_pkg AS
    PROCEDURE add_doctor(
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2,
        p_login IN VARCHAR2,
        p_password IN VARCHAR2
    );
    
    PROCEDURE update_doctor(
        p_doctor_id IN NUMBER,
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2
    );
    
    PROCEDURE delete_doctor(
        p_doctor_id IN NUMBER
    );
END admin_doctors_pkg;
/

CREATE OR REPLACE PACKAGE BODY admin_doctors_pkg AS
    PROCEDURE add_doctor(
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2,
        p_login IN VARCHAR2,
        p_password IN VARCHAR2
    ) IS
    BEGIN
        INSERT INTO doctors (
            full_name, specialization, qualification, 
            work_experience, contact_phone, email, 
            login, password
        ) VALUES (
            p_full_name, p_specialization, p_qualification,
            p_work_experience, p_contact_phone, p_email,
            p_login, DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2)
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE update_doctor(
        p_doctor_id IN NUMBER,
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2
    ) IS
    BEGIN
        UPDATE doctors SET
            full_name = p_full_name,
            specialization = p_specialization,
            qualification = p_qualification,
            work_experience = p_work_experience,
            contact_phone = p_contact_phone,
            email = p_email
        WHERE doctor_id = p_doctor_id;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE delete_doctor(
        p_doctor_id IN NUMBER
    ) IS
    BEGIN
        DELETE FROM doctors WHERE doctor_id = p_doctor_id;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END admin_doctors_pkg;


















CREATE OR REPLACE PACKAGE admin_doctors_pkg AS
    PROCEDURE add_doctor(
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2,
        p_login IN VARCHAR2,
        p_password IN VARCHAR2
    );
    
    PROCEDURE update_doctor(
        p_doctor_id IN NUMBER,
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2
    );
    
    PROCEDURE delete_doctor(
        p_doctor_id IN NUMBER
    );
END admin_doctors_pkg;
/

CREATE OR REPLACE PACKAGE BODY admin_doctors_pkg AS
    PROCEDURE add_doctor(
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2,
        p_login IN VARCHAR2,
        p_password IN VARCHAR2
    ) IS
    BEGIN
        INSERT INTO doctors (
            full_name, specialization, qualification, 
            work_experience, contact_phone, email, 
            login, password
        ) VALUES (
            p_full_name, p_specialization, p_qualification,
            p_work_experience, p_contact_phone, p_email,
            p_login, DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2)
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE update_doctor(
        p_doctor_id IN NUMBER,
        p_full_name IN VARCHAR2,
        p_specialization IN VARCHAR2,
        p_qualification IN VARCHAR2,
        p_work_experience IN NUMBER,
        p_contact_phone IN VARCHAR2,
        p_email IN VARCHAR2
    ) IS
    BEGIN
        UPDATE doctors SET
            full_name = p_full_name,
            specialization = p_specialization,
            qualification = p_qualification,
            work_experience = p_work_experience,
            contact_phone = p_contact_phone,
            email = p_email
        WHERE doctor_id = p_doctor_id;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE delete_doctor(
        p_doctor_id IN NUMBER
    ) IS
    BEGIN
        DELETE FROM doctors WHERE doctor_id = p_doctor_id;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END admin_doctors_pkg;

-- Даем права другим ролям на использование пакета
GRANT EXECUTE ON admin_doctors_pkg TO app_admin_role;






-- Отзываем прямые права на таблицы
REVOKE ALL ON doctors FROM PUBLIC;
REVOKE ALL ON patients FROM PUBLIC;
REVOKE ALL ON available_tickets FROM PUBLIC;
REVOKE ALL ON booked_tickets FROM PUBLIC;
REVOKE ALL ON medical_history FROM PUBLIC;

-- Даем права только на выполнение пакетов
GRANT EXECUTE ON admin_pkg TO app_admin_role;
GRANT EXECUTE ON doctor_pkg TO app_doctor_role;
GRANT EXECUTE ON patient_pkg TO app_patient_role;

-- Назначаем роли пользователям
GRANT app_admin_role TO admin_user;
GRANT app_doctor_role TO doctor_user;
GRANT app_patient_role TO patient_user;




-- Сначала предоставим необходимые права пользователю
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.doctors TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.patients TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.available_tickets TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.medical_history TO admin_user;

-- Создадим синонимы для удобства
CREATE OR REPLACE SYNONYM admin_user.doctors FOR sys.doctors;
CREATE OR REPLACE SYNONYM admin_user.patients FOR sys.patients;
CREATE OR REPLACE SYNONYM admin_user.available_tickets FOR sys.available_tickets;
CREATE OR REPLACE SYNONYM admin_user.booked_tickets FOR sys.booked_tickets;
CREATE OR REPLACE SYNONYM admin_user.medical_history FOR sys.medical_history;





select * from doctors




CREATE OR REPLACE PACKAGE doctor_pkg AS
    -- Функция аутентификации
    FUNCTION authenticate(p_login IN VARCHAR2, p_password IN VARCHAR2) RETURN BOOLEAN;
    
    -- Процедуры для работы с медицинскими записями
    PROCEDURE add_medical_record(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    );
    
    PROCEDURE update_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    );
    
    PROCEDURE delete_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER
    );
    
    -- Функции для получения данных
    FUNCTION get_medical_history(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER DEFAULT NULL,
        p_diagnosis IN VARCHAR2 DEFAULT NULL,
        p_order_by IN VARCHAR2 DEFAULT 'visit_date',
        p_order_dir IN VARCHAR2 DEFAULT 'ASC'
    ) RETURN SYS_REFCURSOR;
    
    FUNCTION get_patients(
        p_doctor_id IN NUMBER,
        p_gender IN VARCHAR2 DEFAULT NULL
    ) RETURN SYS_REFCURSOR;
    
    FUNCTION get_booked_tickets(
        p_doctor_id IN NUMBER
    ) RETURN SYS_REFCURSOR;
END doctor_pkg;
/

CREATE OR REPLACE PACKAGE BODY doctor_pkg AS
    FUNCTION authenticate(p_login IN VARCHAR2, p_password IN VARCHAR2) RETURN BOOLEAN IS
        v_count NUMBER;
        v_hashed_password VARCHAR2(100);
    BEGIN
        v_hashed_password := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
        
        SELECT COUNT(*) INTO v_count
        FROM doctors
        WHERE login = p_login AND password = v_hashed_password;
        
        RETURN v_count = 1;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN FALSE;
    END;
    
    PROCEDURE add_medical_record(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    ) IS
    BEGIN
        INSERT INTO medical_history (
            patient_id, doctor_id, ticket_id,
            visit_date, diagnosis, treatment,
            recommendations, prescriptions
        ) VALUES (
            p_patient_id, p_doctor_id, p_ticket_id,
            p_visit_date, p_diagnosis, p_treatment,
            p_recommendations, p_prescriptions
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE update_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    ) IS
    BEGIN
        UPDATE medical_history SET
            patient_id = p_patient_id,
            ticket_id = p_ticket_id,
            visit_date = p_visit_date,
            diagnosis = p_diagnosis,
            treatment = p_treatment,
            recommendations = p_recommendations,
            prescriptions = p_prescriptions
        WHERE record_id = p_record_id AND doctor_id = p_doctor_id;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE delete_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER
    ) IS
    BEGIN
        DELETE FROM medical_history
        WHERE record_id = p_record_id AND doctor_id = p_doctor_id;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    FUNCTION get_medical_history(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER DEFAULT NULL,
        p_diagnosis IN VARCHAR2 DEFAULT NULL,
        p_order_by IN VARCHAR2 DEFAULT 'visit_date',
        p_order_dir IN VARCHAR2 DEFAULT 'ASC'
    ) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
        v_sql VARCHAR2(2000);
    BEGIN
        v_sql := 'SELECT m.record_id, m.patient_id, p.full_name, p.gender, 
                         m.visit_date, m.diagnosis
                  FROM medical_history m
                  JOIN patients p ON m.patient_id = p.patient_id
                  WHERE m.doctor_id = :doctor_id';
                  
        IF p_patient_id IS NOT NULL THEN
            v_sql := v_sql || ' AND m.patient_id = :patient_id';
        END IF;
        
        IF p_diagnosis IS NOT NULL THEN
            v_sql := v_sql || ' AND UPPER(m.diagnosis) LIKE ''%'' || UPPER(:diagnosis) || ''%''';
        END IF;
        
        v_sql := v_sql || ' ORDER BY ' || p_order_by || ' ' || p_order_dir;
        
        IF p_patient_id IS NOT NULL AND p_diagnosis IS NOT NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_patient_id, p_diagnosis;
        ELSIF p_patient_id IS NOT NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_patient_id;
        ELSIF p_diagnosis IS NOT NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_diagnosis;
        ELSE
            OPEN v_cursor FOR v_sql USING p_doctor_id;
        END IF;
        
        RETURN v_cursor;
    END;
    
    FUNCTION get_patients(
        p_doctor_id IN NUMBER,
        p_gender IN VARCHAR2 DEFAULT NULL
    ) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
    BEGIN
        IF p_gender IS NOT NULL THEN
            OPEN v_cursor FOR
                SELECT DISTINCT p.patient_id, p.full_name, p.gender
                FROM patients p
                JOIN medical_history m ON p.patient_id = m.patient_id
                WHERE m.doctor_id = p_doctor_id AND p.gender = p_gender
                FETCH FIRST 100 ROWS ONLY;
        ELSE
            OPEN v_cursor FOR
                SELECT DISTINCT p.patient_id, p.full_name, p.gender
                FROM patients p
                JOIN medical_history m ON p.patient_id = m.patient_id
                WHERE m.doctor_id = p_doctor_id
                FETCH FIRST 100 ROWS ONLY;
        END IF;
        
        RETURN v_cursor;
    END;
    
    FUNCTION get_booked_tickets(
        p_doctor_id IN NUMBER
    ) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
            SELECT t.ticket_id, t.patient_id, p.full_name, 
                   t.appointment_date, t.appointment_time, t.status
            FROM booked_tickets t
            JOIN patients p ON t.patient_id = p.patient_id
            WHERE t.doctor_id = p_doctor_id
            ORDER BY t.appointment_date, t.appointment_time
            FETCH FIRST 100 ROWS ONLY;
        
        RETURN v_cursor;
    END;
END doctor_pkg;








-- Подключитесь как администратор (SYS/SYSTEM) и выполните:

-- 1. Даем права на выполнение пакета
GRANT EXECUTE ON doctor_pkg TO doctor_user;

-- 2. Создаем синонимы для удобства работы
CREATE OR REPLACE SYNONYM doctor_user.doctors FOR sys.doctors;
CREATE OR REPLACE SYNONYM doctor_user.patients FOR sys.patients;
CREATE OR REPLACE SYNONYM doctor_user.medical_history FOR sys.medical_history;
CREATE OR REPLACE SYNONYM doctor_user.booked_tickets FOR sys.booked_tickets;

-- 3. Даем минимально необходимые права на таблицы
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.doctors TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.patients TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.medical_history TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO doctor_user;

-- 4. Дополнительные системные привилегии
GRANT CREATE PROCEDURE TO doctor_user;
GRANT CREATE SESSION TO doctor_user;
GRANT EXECUTE ON DBMS_CRYPTO TO doctor_user;

-- 5. Назначаем роль (если используется)
GRANT app_doctor_role TO doctor_user;

COMMIT;



-- Подключитесь как администратор (SYS/SYSTEM) и выполните:

-- Даем права на выполнение пакета
GRANT EXECUTE ON doctor_pkg TO doctor_user;

-- Создаем синонимы для удобства работы
CREATE OR REPLACE SYNONYM doctor_user.doctors FOR sys.doctors;
CREATE OR REPLACE SYNONYM doctor_user.patients FOR sys.patients;
CREATE OR REPLACE SYNONYM doctor_user.medical_history FOR sys.medical_history;
CREATE OR REPLACE SYNONYM doctor_user.booked_tickets FOR sys.booked_tickets;

-- Даем минимально необходимые права на таблицы
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.doctors TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.patients TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.medical_history TO doctor_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO doctor_user;

-- Дополнительные системные привилегии
GRANT CREATE PROCEDURE TO doctor_user;
GRANT CREATE SESSION TO doctor_user;
GRANT EXECUTE ON DBMS_CRYPTO TO doctor_user;

COMMIT;





-- Индексы для таблицы doctors
CREATE INDEX idx_doctors_specialization ON doctors(specialization);
CREATE INDEX idx_doctors_full_name ON doctors(full_name);

-- Индексы для таблицы patients
CREATE INDEX idx_patients_full_name ON patients(full_name);
CREATE INDEX idx_patients_gender ON patients(gender);
CREATE INDEX idx_patients_medical_card ON patients(medical_card_number);

-- Индексы для таблицы available_tickets
CREATE INDEX idx_avail_tickets_doctor_date ON available_tickets(doctor_id, appointment_date);
CREATE INDEX idx_avail_tickets_date ON available_tickets(appointment_date);

-- Индексы для таблицы booked_tickets
CREATE INDEX idx_booked_tickets_patient ON booked_tickets(patient_id);
CREATE INDEX idx_booked_tickets_doctor ON booked_tickets(doctor_id);
CREATE INDEX idx_booked_tickets_status ON booked_tickets(status);
CREATE INDEX idx_booked_tickets_date ON booked_tickets(appointment_date);

-- Индексы для таблицы medical_history
CREATE INDEX idx_medhist_patient ON medical_history(patient_id);
CREATE INDEX idx_medhist_doctor ON medical_history(doctor_id);
CREATE INDEX idx_medhist_date ON medical_history(visit_date);
CREATE INDEX idx_medhist_diagnosis ON medical_history(diagnosis);





-- Даем права на выполнение пакета
GRANT EXECUTE ON doctor_pkg TO app_doctor_role;

-- Даем права на просмотр данных
GRANT SELECT ON medical_history TO app_doctor_role;
GRANT SELECT ON booked_tickets TO app_doctor_role;
GRANT SELECT ON patients TO app_doctor_role;

CREATE OR REPLACE PACKAGE doctor_pkg AS
    -- Добавление записи в историю болезней
    PROCEDURE add_medical_record(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    );
    
    -- Обновление записи в истории болезней
    PROCEDURE update_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    );
    
    -- Удаление записи из истории болезней
    PROCEDURE delete_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER
    );
    
    -- Получение истории болезней с фильтрами и сортировкой
    FUNCTION get_medical_history(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER DEFAULT NULL,
        p_diagnosis IN VARCHAR2 DEFAULT NULL,
        p_date_from IN DATE DEFAULT NULL,
        p_date_to IN DATE DEFAULT NULL,
        p_order_by IN VARCHAR2 DEFAULT 'visit_date',
        p_order_dir IN VARCHAR2 DEFAULT 'DESC'
    ) RETURN SYS_REFCURSOR;
    
    -- Получение списка пациентов врача
    FUNCTION get_patients(
        p_doctor_id IN NUMBER,
        p_gender IN VARCHAR2 DEFAULT NULL,
        p_age_from IN NUMBER DEFAULT NULL,
        p_age_to IN NUMBER DEFAULT NULL
    ) RETURN SYS_REFCURSOR;
    
    -- Получение заказанных талонов врача
    FUNCTION get_booked_tickets(
        p_doctor_id IN NUMBER,
        p_date_from IN DATE DEFAULT NULL,
        p_date_to IN DATE DEFAULT NULL,
        p_status IN VARCHAR2 DEFAULT NULL
    ) RETURN SYS_REFCURSOR;
END doctor_pkg;
/

CREATE OR REPLACE PACKAGE BODY doctor_pkg AS
    PROCEDURE add_medical_record(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    ) IS
    BEGIN
        INSERT INTO medical_history (
            patient_id, doctor_id, ticket_id, visit_date,
            diagnosis, treatment, recommendations, prescriptions
        ) VALUES (
            p_patient_id, p_doctor_id, p_ticket_id, p_visit_date,
            p_diagnosis, p_treatment, p_recommendations, p_prescriptions
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE update_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER,
        p_patient_id IN NUMBER,
        p_ticket_id IN NUMBER,
        p_visit_date IN DATE,
        p_diagnosis IN VARCHAR2,
        p_treatment IN CLOB,
        p_recommendations IN CLOB,
        p_prescriptions IN CLOB
    ) IS
    BEGIN
        UPDATE medical_history SET
            patient_id = p_patient_id,
            ticket_id = p_ticket_id,
            visit_date = p_visit_date,
            diagnosis = p_diagnosis,
            treatment = p_treatment,
            recommendations = p_recommendations,
            prescriptions = p_prescriptions
        WHERE record_id = p_record_id AND doctor_id = p_doctor_id;
        
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Запись не найдена или не принадлежит врачу');
        END IF;
        
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE delete_medical_record(
        p_doctor_id IN NUMBER,
        p_record_id IN NUMBER
    ) IS
    BEGIN
        DELETE FROM medical_history 
        WHERE record_id = p_record_id AND doctor_id = p_doctor_id;
        
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Запись не найдена или не принадлежит врачу');
        END IF;
        
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    FUNCTION get_medical_history(
        p_doctor_id IN NUMBER,
        p_patient_id IN NUMBER DEFAULT NULL,
        p_diagnosis IN VARCHAR2 DEFAULT NULL,
        p_date_from IN DATE DEFAULT NULL,
        p_date_to IN DATE DEFAULT NULL,
        p_order_by IN VARCHAR2 DEFAULT 'visit_date',
        p_order_dir IN VARCHAR2 DEFAULT 'DESC'
    ) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
        v_sql VARCHAR2(4000);
        v_order_clause VARCHAR2(100);
    BEGIN
        -- Проверка параметров сортировки
        IF p_order_by NOT IN ('record_id', 'visit_date', 'diagnosis') THEN
            p_order_by := 'visit_date';
        END IF;
        
        IF p_order_dir NOT IN ('ASC', 'DESC') THEN
            p_order_dir := 'DESC';
        END IF;
        
        v_order_clause := ' ORDER BY ' || p_order_by || ' ' || p_order_dir;
        
        v_sql := 'SELECT m.record_id, m.patient_id, p.full_name, p.gender, 
                         m.visit_date, m.diagnosis
                  FROM medical_history m
                  JOIN patients p ON m.patient_id = p.patient_id
                  WHERE m.doctor_id = :doctor_id';
                  
        IF p_patient_id IS NOT NULL THEN
            v_sql := v_sql || ' AND m.patient_id = :patient_id';
        END IF;
        
        IF p_diagnosis IS NOT NULL THEN
            v_sql := v_sql || ' AND UPPER(m.diagnosis) LIKE ''%'' || UPPER(:diagnosis) || ''%''';
        END IF;
        
        IF p_date_from IS NOT NULL THEN
            v_sql := v_sql || ' AND m.visit_date >= :date_from';
        END IF;
        
        IF p_date_to IS NOT NULL THEN
            v_sql := v_sql || ' AND m.visit_date <= :date_to';
        END IF;
        
        v_sql := v_sql || v_order_clause;
        
        -- Открываем курсор с динамическим SQL
        IF p_patient_id IS NULL AND p_diagnosis IS NULL AND 
           p_date_from IS NULL AND p_date_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id;
        ELSIF p_patient_id IS NOT NULL AND p_diagnosis IS NULL AND 
              p_date_from IS NULL AND p_date_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_patient_id;
        ELSIF p_patient_id IS NULL AND p_diagnosis IS NOT NULL AND 
              p_date_from IS NULL AND p_date_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_diagnosis;
        ELSIF p_patient_id IS NULL AND p_diagnosis IS NULL AND 
              p_date_from IS NOT NULL AND p_date_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_date_from;
        ELSIF p_patient_id IS NULL AND p_diagnosis IS NULL AND 
              p_date_from IS NULL AND p_date_to IS NOT NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_date_to;
        ELSE
            -- Самый общий случай со всеми параметрами
            OPEN v_cursor FOR v_sql USING 
                p_doctor_id, p_patient_id, p_diagnosis, p_date_from, p_date_to;
        END IF;
        
        RETURN v_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            IF v_cursor%ISOPEN THEN
                CLOSE v_cursor;
            END IF;
            RAISE;
    END;
    
    FUNCTION get_patients(
        p_doctor_id IN NUMBER,
        p_gender IN VARCHAR2 DEFAULT NULL,
        p_age_from IN NUMBER DEFAULT NULL,
        p_age_to IN NUMBER DEFAULT NULL
    ) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
        v_sql VARCHAR2(4000);
    BEGIN
        v_sql := 'SELECT DISTINCT p.patient_id, p.full_name, p.gender
                  FROM patients p
                  JOIN medical_history m ON p.patient_id = m.patient_id
                  WHERE m.doctor_id = :doctor_id';
                  
        IF p_gender IS NOT NULL THEN
            v_sql := v_sql || ' AND p.gender = :gender';
        END IF;
        
        IF p_age_from IS NOT NULL THEN
            v_sql := v_sql || ' AND MONTHS_BETWEEN(SYSDATE, p.birth_date)/12 >= :age_from';
        END IF;
        
        IF p_age_to IS NOT NULL THEN
            v_sql := v_sql || ' AND MONTHS_BETWEEN(SYSDATE, p.birth_date)/12 <= :age_to';
        END IF;
        
        v_sql := v_sql || ' ORDER BY p.full_name';
        
        IF p_gender IS NULL AND p_age_from IS NULL AND p_age_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id;
        ELSIF p_gender IS NOT NULL AND p_age_from IS NULL AND p_age_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_gender;
        ELSIF p_gender IS NULL AND p_age_from IS NOT NULL AND p_age_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_age_from;
        ELSIF p_gender IS NULL AND p_age_from IS NULL AND p_age_to IS NOT NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_age_to;
        ELSE
            OPEN v_cursor FOR v_sql USING 
                p_doctor_id, p_gender, p_age_from, p_age_to;
        END IF;
        
        RETURN v_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            IF v_cursor%ISOPEN THEN
                CLOSE v_cursor;
            END IF;
            RAISE;
    END;
    
    FUNCTION get_booked_tickets(
        p_doctor_id IN NUMBER,
        p_date_from IN DATE DEFAULT NULL,
        p_date_to IN DATE DEFAULT NULL,
        p_status IN VARCHAR2 DEFAULT NULL
    ) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
        v_sql VARCHAR2(4000);
    BEGIN
        v_sql := 'SELECT b.ticket_id, b.patient_id, p.full_name, 
                         b.appointment_date, b.appointment_time, b.status
                  FROM booked_tickets b
                  JOIN patients p ON b.patient_id = p.patient_id
                  WHERE b.doctor_id = :doctor_id';
                  
        IF p_status IS NOT NULL THEN
            v_sql := v_sql || ' AND b.status = :status';
        END IF;
        
        IF p_date_from IS NOT NULL THEN
            v_sql := v_sql || ' AND b.appointment_date >= :date_from';
        END IF;
        
        IF p_date_to IS NOT NULL THEN
            v_sql := v_sql || ' AND b.appointment_date <= :date_to';
        END IF;
        
        v_sql := v_sql || ' ORDER BY b.appointment_date, b.appointment_time';
        
        IF p_status IS NULL AND p_date_from IS NULL AND p_date_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id;
        ELSIF p_status IS NOT NULL AND p_date_from IS NULL AND p_date_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_status;
        ELSIF p_status IS NULL AND p_date_from IS NOT NULL AND p_date_to IS NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_date_from;
        ELSIF p_status IS NULL AND p_date_from IS NULL AND p_date_to IS NOT NULL THEN
            OPEN v_cursor FOR v_sql USING p_doctor_id, p_date_to;
        ELSE
            OPEN v_cursor FOR v_sql USING 
                p_doctor_id, p_status, p_date_from, p_date_to;
        END IF;
        
        RETURN v_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            IF v_cursor%ISOPEN THEN
                CLOSE v_cursor;
            END IF;
            RAISE;
    END;
END doctor_pkg;

GRANT SELECT, INSERT, UPDATE, DELETE ON available_tickets TO app_patient_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON booked_tickets TO app_patient_role;
GRANT SELECT ON doctors TO app_patient_role;
GRANT SELECT ON medical_history TO app_patient_role;

GRANT EXECUTE ON patient_pkg TO app_patient_role;







-- Даем права на оздание пакетов
GRANT CREATE PROCEDURE TO patient_user;
GRANT CREATE ANY PROCEDURE TO patient_user;

-- Даем права на таблицы (если они в другой схеме, например SYS)
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.available_tickets TO patient_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO patient_user;
GRANT SELECT ON sys.doctors TO patient_user;
GRANT SELECT ON sys.medical_history TO patient_user;
GRANT SELECT ON sys.patients TO patient_user;

-- Даем права на использование SYS_REFCURSOR
GRANT EXECUTE ON SYS.UTL_RAW TO patient_user;
GRANT EXECUTE ON SYS.DBMS_CRYPTO TO patient_user;







-- Даем права на таблицы (если они в схеме SYS)
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.available_tickets TO patient_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO patient_user;
GRANT SELECT ON sys.doctors TO patient_user;
GRANT SELECT ON sys.medical_history TO patient_user;
GRANT SELECT ON sys.patients TO patient_user;

-- Даем права на выполнение пакета
GRANT EXECUTE ON sys.patient_pkg TO patient_user;

-- Дополнительные системные привилегии
GRANT CREATE SESSION TO patient_user;
GRANT EXECUTE ON DBMS_CRYPTO TO patient_user;

-- Создаем синонимы для удобства
CREATE OR REPLACE SYNONYM available_tickets FOR sys.available_tickets;
CREATE OR REPLACE SYNONYM booked_tickets FOR sys.booked_tickets;
CREATE OR REPLACE SYNONYM doctors FOR sys.doctors;
CREATE OR REPLACE SYNONYM medical_history FOR sys.medical_history;
CREATE OR REPLACE SYNONYM patients FOR sys.patients;




-- 1. Даем права на таблицы (предполагая, что они в схеме SYS)
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.available_tickets TO patient_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON sys.booked_tickets TO patient_user;
GRANT SELECT ON sys.doctors TO patient_user;
GRANT SELECT ON sys.medical_history TO patient_user;
GRANT SELECT ON sys.patients TO patient_user;

-- 2. Даем права на выполнение пакета patient_pkg
GRANT EXECUTE ON sys.patient_pkg TO patient_user;

-- 3. Даем необходимые системные привилегии
GRANT CREATE SESSION TO patient_user;
GRANT CREATE SYNONYM TO patient_user;
GRANT EXECUTE ON DBMS_CRYPTO TO patient_user


SELECT * FROM booked_tickets WHERE patient_id = 5


































































-- Процедура импорта данных из CSV
CREATE OR REPLACE PROCEDURE import_from_csv(
    p_table_name IN VARCHAR2,
    p_file_path IN VARCHAR2,
    p_result OUT VARCHAR2
) AS
    v_file UTL_FILE.FILE_TYPE;
    v_line VARCHAR2(4000);
    v_values DBMS_SQL.VARCHAR2_TABLE;
    v_columns DBMS_SQL.VARCHAR2_TABLE;
    v_col_count NUMBER;
    v_sql VARCHAR2(4000);
    v_cursor NUMBER;
    v_rows NUMBER := 0;
BEGIN
    -- Открытие файла
    v_file := UTL_FILE.FOPEN('DATA_DIR', p_file_path, 'R');
    
    -- Чтение заголовка (названия столбцов)
    UTL_FILE.GET_LINE(v_file, v_line);
    v_col_count := REGEXP_COUNT(v_line, ',') + 1;
    
    FOR i IN 1..v_col_count LOOP
        v_columns(i) := REGEXP_SUBSTR(v_line, '[^,]+', 1, i);
    END LOOP;
    
    -- Подготовка SQL для вставки
    v_sql := 'INSERT INTO ' || p_table_name || ' (';
    FOR i IN 1..v_col_count LOOP
        IF i > 1 THEN v_sql := v_sql || ','; END IF;
        v_sql := v_sql || v_columns(i);
    END LOOP;
    v_sql := v_sql || ') VALUES (';
    FOR i IN 1..v_col_count LOOP
        IF i > 1 THEN v_sql := v_sql || ','; END IF;
        v_sql := v_sql || ':' || i;
    END LOOP;
    v_sql := v_sql || ')';
    
    -- Открытие курсора
    v_cursor := DBMS_SQL.OPEN_CURSOR;
    DBMS_SQL.PARSE(v_cursor, v_sql, DBMS_SQL.NATIVE);
    
    -- Привязка переменных
    FOR i IN 1..v_col_count LOOP
        DBMS_SQL.BIND_VARIABLE(v_cursor, ':' || i, v_values(i));
    END LOOP;
    
    -- Чтение данных
    BEGIN
        LOOP
            UTL_FILE.GET_LINE(v_file, v_line);
            EXIT WHEN v_line IS NULL;
            
            FOR i IN 1..v_col_count LOOP
                v_values(i) := REGEXP_SUBSTR(v_line, '[^,]+', 1, i);
            END LOOP;
            
            -- Выполнение вставки
            FOR i IN 1..v_col_count LOOP
                DBMS_SQL.BIND_VARIABLE(v_cursor, ':' || i, v_values(i));
            END LOOP;
            
            v_rows := v_rows + DBMS_SQL.EXECUTE(v_cursor);
        END LOOP;
        
        COMMIT;
        p_result := 'Успешно импортировано ' || v_rows || ' строк';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            COMMIT;
            p_result := 'Успешно импортировано ' || v_rows || ' строк';
    END;
    
    -- Закрытие файла и курсора
    UTL_FILE.FCLOSE(v_file);
    DBMS_SQL.CLOSE_CURSOR(v_cursor);
EXCEPTION
    WHEN OTHERS THEN
        IF UTL_FILE.IS_OPEN(v_file) THEN UTL_FILE.FCLOSE(v_file); END IF;
        IF DBMS_SQL.IS_OPEN(v_cursor) THEN DBMS_SQL.CLOSE_CURSOR(v_cursor); END IF;
        ROLLBACK;
        p_result := 'Ошибка при импорте: ' || SQLERRM;
END;
/

-- Процедура экспорта данных в CSV
CREATE OR REPLACE PROCEDURE export_to_csv(
    p_table_name IN VARCHAR2,
    p_file_path IN VARCHAR2,
    p_result OUT VARCHAR2
) AS
    v_file UTL_FILE.FILE_TYPE;
    v_cursor SYS_REFCURSOR;
    v_col_count NUMBER;
    v_col_desc DBMS_SQL.DESC_TAB;
    v_line VARCHAR2(4000);
    v_value VARCHAR2(4000);
    v_rows NUMBER := 0;
BEGIN
    -- Открытие файла
    v_file := UTL_FILE.FOPEN('DATA_DIR', p_file_path, 'W', 32767);
    
    -- Получение информации о столбцах
    OPEN v_cursor FOR 'SELECT * FROM ' || p_table_name || ' WHERE ROWNUM < 1';
    DBMS_SQL.DESCRIBE_COLUMNS(DBMS_SQL.TO_CURSOR_NUMBER(v_cursor), v_col_count, v_col_desc);
    CLOSE v_cursor;
    
    -- Запись заголовка
    FOR i IN 1..v_col_count LOOP
        IF i > 1 THEN v_line := v_line || ','; END IF;
        v_line := v_line || v_col_desc(i).col_name;
    END LOOP;
    UTL_FILE.PUT_LINE(v_file, v_line);
    
    -- Запись данных
    OPEN v_cursor FOR 'SELECT * FROM ' || p_table_name;
    LOOP
        FETCH v_cursor INTO v_line; -- Здесь нужна более сложная логика для получения всех столбцов
        EXIT WHEN v_cursor%NOTFOUND;
        
        v_line := '';
        FOR i IN 1..v_col_count LOOP
            IF i > 1 THEN v_line := v_line || ','; END IF;
            -- Здесь нужно получить значение каждого столбца
            -- Это упрощенный пример, в реальности нужно обрабатывать разные типы данных
            v_line := v_line || v_value;
        END LOOP;
        
        UTL_FILE.PUT_LINE(v_file, v_line);
        v_rows := v_rows + 1;
    END LOOP;
    CLOSE v_cursor;
    
    UTL_FILE.FCLOSE(v_file);
    p_result := 'Успешно экспортировано ' || v_rows || ' строк';
EXCEPTION
    WHEN OTHERS THEN
        IF UTL_FILE.IS_OPEN(v_file) THEN UTL_FILE.FCLOSE(v_file); END IF;
        IF v_cursor%ISOPEN THEN CLOSE v_cursor; END IF;
        p_result := 'Ошибка при экспорте: ' || SQLERRM;
END;
