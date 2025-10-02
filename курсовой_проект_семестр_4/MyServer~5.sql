-- Таблица для хранения политик доступа
CREATE TABLE opal_policies (
    policy_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    policy_name VARCHAR2(100) NOT NULL UNIQUE,
    policy_description VARCHAR2(500),
    policy_definition CLOB NOT NULL, -- JSON-политика
    created_at TIMESTAMP DEFAULT SYSTIMESTAMP,
    updated_at TIMESTAMP DEFAULT SYSTIMESTAMP,
    is_active NUMBER(1) DEFAULT 1 CHECK (is_active IN (0, 1))
);

-- Таблица для хранения атрибутов пользователей
CREATE TABLE opal_user_attributes (
    attribute_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id VARCHAR2(100) NOT NULL, -- Логин или ID пользователя
    attribute_name VARCHAR2(100) NOT NULL,
    attribute_value VARCHAR2(500) NOT NULL,
    valid_from TIMESTAMP DEFAULT SYSTIMESTAMP,
    valid_to TIMESTAMP,
    CONSTRAINT uq_user_attribute UNIQUE (user_id, attribute_name)
);

-- Индексы
CREATE INDEX idx_opal_user_attrs ON opal_user_attributes(user_id);



-- Функция проверки доступа
CREATE OR REPLACE FUNCTION check_opal_access(
    p_user_id IN VARCHAR2,
    p_resource IN VARCHAR2,
    p_action IN VARCHAR2
) RETURN NUMBER IS
    v_has_access NUMBER := 0;
    v_user_role VARCHAR2(100);
BEGIN
    -- Получаем роль пользователя (простой пример)
    SELECT attribute_value INTO v_user_role
    FROM opal_user_attributes
    WHERE user_id = p_user_id AND attribute_name = 'role'
    AND (valid_to IS NULL OR valid_to > SYSTIMESTAMP);
    
    -- Простые правила доступа (можно заменить на JSON-логику из opal_policies)
    IF (v_user_role = 'admin' AND p_action IN ('read', 'write', 'delete')) THEN
        v_has_access := 1;
    ELSIF (v_user_role = 'doctor' AND p_action IN ('read', 'write') 
           AND p_resource LIKE 'medical%') THEN
        v_has_access := 1;
    ELSIF (v_user_role = 'patient' AND p_action = 'read' 
           AND p_resource = 'medical_history') THEN
        v_has_access := 1;
    END IF;
    
    RETURN v_has_access;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END;
/

-- Пример политики в JSON формате
/*
{
  "resource": "medical_history",
  "actions": ["read"],
  "conditions": {
    "role": "patient",
    "patient_id": "equals user_id"
  }
}
*/


CREATE OR REPLACE TRIGGER trg_check_medical_history_access
BEFORE INSERT OR UPDATE OR DELETE ON medical_history
FOR EACH ROW
DECLARE
    v_user_id VARCHAR2(100) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_action VARCHAR2(10);
    v_access NUMBER;
BEGIN
    -- Определяем тип операции
    IF INSERTING THEN 
        v_action := 'write';
    ELSIF UPDATING THEN 
        v_action := 'write';
    ELSIF DELETING THEN 
        v_action := 'delete';
    END IF;
    
    -- Проверяем доступ
    BEGIN
        v_access := check_opal_access(v_user_id, 'medical_history', v_action);
    EXCEPTION
        WHEN OTHERS THEN
            v_access := 0;
    END;
    
    IF v_access = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Access denied: You don''t have permission for this action');
    END IF;
END;
/