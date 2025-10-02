-- 1. Проверка и удаление существующей таблицы (если можно)
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE audit_log';
   DBMS_OUTPUT.PUT_LINE('Таблица audit_log удалена');
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE = -942 THEN
         DBMS_OUTPUT.PUT_LINE('Таблица audit_log не существует, создаем новую');
      ELSE
         DBMS_OUTPUT.PUT_LINE('Ошибка при удалении таблицы: ' || SQLERRM);
      END IF;
END;
/

-- 2. Создание таблицы аудита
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

-- 3. Создание триггера (если есть права)
-- Если прав нет, запросите у DBA выполнить эту часть:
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
                     ',"specialization":"' || :OLD.specialization || '"}';
        INSERT INTO audit_log (table_name, record_id, operation, old_value, changed_by)
        VALUES ('doctors', :OLD.doctor_id, v_operation, v_old_val, USER);
    END IF;
END;
/