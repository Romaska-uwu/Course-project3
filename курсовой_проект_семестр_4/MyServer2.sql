-- Создание таблицы для журналирования изменений
CREATE TABLE audit_log (
    log_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name VARCHAR2(30) NOT NULL,
    record_id NUMBER NOT NULL,
    operation VARCHAR2(10) NOT NULL,
    old_value CLOB,
    new_value CLOB,
    changed_by VARCHAR2(30) NOT NULL,
    change_date TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

-- Триггеры для журналирования изменений в таблицах

-- Для таблицы doctors
CREATE OR REPLACE TRIGGER trg_doctors_audit
AFTER INSERT OR UPDATE OR DELETE ON doctors
FOR EACH ROW
DECLARE
    v_operation VARCHAR2(10);
    v_old_val CLOB;
    v_new_val CLOB;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
        v_new_val := '{"doctor_id":' || :NEW.doctor_id || 
                    ',"full_name":"' || :NEW.full_name || 
                    '","specialization":"' || :NEW.specialization || '"}';
        INSERT INTO audit_log (table_name, record_id, operation, new_value, changed_by)
        VALUES ('doctors', :NEW.doctor_id, v_operation, v_new_val, USER);
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
        v_old_val := '{"doctor_id":' || :OLD.doctor_id || 
                     ',"full_name":"' || :OLD.full_name || 
                     '","specialization":"' || :OLD.specialization || '"}';
        v_new_val := '{"doctor_id":' || :NEW.doctor_id || 
                    ',"full_name":"' || :NEW.full_name || 
                    '","specialization":"' || :NEW.specialization || '"}';
        INSERT INTO audit_log (table_name, record_id, operation, old_value, new_value, changed_by)
        VALUES ('doctors', :NEW.doctor_id, v_operation, v_old_val, v_new_val, USER);
    ELSIF DELETING THEN
        v_operation := 'DELETE';
        v_old_val := '{"doctor_id":' || :OLD.doctor_id || 
                     ',"full_name":"' || :OLD.full_name || 
                     '","specialization":"' || :OLD.specialization || '"}';
        INSERT INTO audit_log (table_name, record_id, operation, old_value, changed_by)
        VALUES ('doctors', :OLD.doctor_id, v_operation, v_old_val, USER);
    END IF;
END;
/
GRANT CREATE TABLE TO admin_user;
GRANT CREATE TRIGGER TO admin_user;
GRANT CREATE SEQUENCE TO admin_user; -- Для IDENTITY колонки
GRANT UNLIMITED TABLESPACE TO admin_user; -- Если нужно место для табли


-- Администратор должен выполнить:
GRANT CREATE TRIGGER TO admin_user;
GRANT SELECT, INSERT, UPDATE ON doctors TO admin_user; -- если нужно
GRANT SELECT, INSERT ON audit_log TO admin_user; -- если audit_log в другой схеме