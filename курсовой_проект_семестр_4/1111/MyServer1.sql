-- 1. Создаем таблицу в системной схеме (например, SYS или отдельной схеме AUTH_SYSTEM)
-- Выполняется администратором БД
CREATE TABLE auth_system.user_credentials (
    user_id NUMBER GENERATED ALWAYS AS IDENTITY,
    username VARCHAR2(30) PRIMARY KEY,
    password_hash VARCHAR2(64) NOT NULL,
    user_type VARCHAR2(10) CHECK (user_type IN ('ADMIN', 'DOCTOR', 'PATIENT')),
    is_active NUMBER(1) DEFAULT 1
);

-- 2. Даем права доступа всем пользователям
GRANT SELECT, INSERT ON auth_system.user_credentials TO PUBLIC;

-- 3. Создаем пакет с процедурами авторизации (в системной схеме)
CREATE OR REPLACE PACKAGE auth_system.auth_pkg AS
    -- Регистрация (вызывается один раз для каждого пользователя)
    PROCEDURE register_user(
        p_username VARCHAR2,
        p_password VARCHAR2,
        p_user_type VARCHAR2
    );
    
    -- Проверка пароля (возвращает хеш для клиентской проверки)
    FUNCTION get_password_hash(
        p_username VARCHAR2
    ) RETURN VARCHAR2;
    
    -- Получение типа пользователя
    FUNCTION get_user_type(
        p_username VARCHAR2
    ) RETURN VARCHAR2;
END auth_pkg;
/

CREATE OR REPLACE PACKAGE BODY auth_system.auth_pkg AS
    PROCEDURE register_user(
        p_username VARCHAR2,
        p_password VARCHAR2,
        p_user_type VARCHAR2
    ) IS
    BEGIN
        INSERT INTO auth_system.user_credentials (username, password_hash, user_type)
        VALUES (p_username, STANDARD_HASH(p_password, 'SHA256'), p_user_type);
        COMMIT;
    END;
    
    FUNCTION get_password_hash(p_username VARCHAR2) RETURN VARCHAR2 IS
        v_hash VARCHAR2(64);
    BEGIN
        SELECT password_hash INTO v_hash
        FROM auth_system.user_credentials
        WHERE username = p_username AND is_active = 1;
        RETURN v_hash;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
    END;
    
    FUNCTION get_user_type(p_username VARCHAR2) RETURN VARCHAR2 IS
        v_type VARCHAR2(10);
    BEGIN
        SELECT user_type INTO v_type
        FROM auth_system.user_credentials
        WHERE username = p_username AND is_active = 1;
        RETURN v_type;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
    END;
END auth_pkg;
/

-- 4. Даем права на выполнение пакета всем пользователям
GRANT EXECUTE ON auth_system.auth_pkg TO PUBLIC;

-- 5. Пример клиентского кода (выполняется от имени каждого пользователя)
DECLARE
    v_username VARCHAR2(30) := 'doctor1';
    v_password VARCHAR2(100) := 'mypass123';
    v_db_hash VARCHAR2(64);
    v_client_hash VARCHAR2(64);
    v_user_type VARCHAR2(10);
BEGIN
    -- Получаем хеш из БД
    v_db_hash := auth_system.auth_pkg.get_password_hash(v_username);
    
    -- Вычисляем хеш на клиенте
    v_client_hash := STANDARD_HASH(v_password, 'SHA256');
    
    -- Проверяем совпадение хешей
    IF v_db_hash = v_client_hash THEN
        v_user_type := auth_system.auth_pkg.get_user_type(v_username);
        DBMS_OUTPUT.PUT_LINE('Успешный вход! Тип пользователя: ' || v_user_type);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Ошибка авторизации');
    END IF;
END;
/