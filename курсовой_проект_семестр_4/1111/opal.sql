-- 1. Создаем таблицу пользователей (если еще не создана)
CREATE TABLE users (
    user_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    login VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(100) NOT NULL,
    full_name VARCHAR2(100) NOT NULL,
    user_type VARCHAR2(20) NOT NULL CHECK (user_type IN ('ADMIN', 'DOCTOR', 'PATIENT'))
);

-- 2. Таблица прав доступа
CREATE TABLE user_permissions (
    user_login VARCHAR2(50) PRIMARY KEY,
    can_view_patients NUMBER(1) DEFAULT 0,
    can_edit_doctors NUMBER(1) DEFAULT 0,
    can_manage_all NUMBER(1) DEFAULT 0,
    FOREIGN KEY (user_login) REFERENCES users(login)
);

-- 3. Заполняем тестовыми данными
-- Пароли: admin123, doctor123, patient123
INSERT INTO users (login, password, full_name, user_type) VALUES 
('admin', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('admin123'), 2), 'Главный Администратор', 'ADMIN'),
('doctor', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('doctor123'), 2), 'Доктор Иванов', 'DOCTOR'),
('patient', DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('patient123'), 2), 'Пациент Петров', 'PATIENT');

INSERT INTO user_permissions VALUES 
('admin', 1, 1, 1),
('doctor', 1, 0, 0),
('patient', 0, 0, 0);

COMMIT;

-- 4. Функция проверки прав
CREATE OR REPLACE FUNCTION check_permission(
    p_login IN VARCHAR2,
    p_permission IN VARCHAR2
) RETURN NUMBER AS
    v_result NUMBER;
BEGIN
    SELECT 
        CASE p_permission
            WHEN 'VIEW_PATIENTS' THEN can_view_patients
            WHEN 'EDIT_DOCTORS' THEN can_edit_doctors
            WHEN 'MANAGE_ALL' THEN can_manage_all
            ELSE 0
        END INTO v_result
    FROM user_permissions
    WHERE user_login = p_login;
    
    RETURN NVL(v_result, 0);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END;
/

-- 5. Процедура входа в систему
CREATE OR REPLACE PROCEDURE user_login(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_user_type VARCHAR2(20);
    v_full_name VARCHAR2(100);
    v_hashed_pwd VARCHAR2(100);
    v_count NUMBER;
BEGIN
    -- Хешируем введенный пароль
    v_hashed_pwd := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Проверяем существование пользователя
    SELECT user_type, full_name INTO v_user_type, v_full_name
    FROM users
    WHERE login = p_login AND password = v_hashed_pwd;
    
    -- Выводим приветствие
    DBMS_OUTPUT.PUT_LINE('Успешный вход! Добро пожаловать, ' || v_full_name || ' (' || v_user_type || ')');
    
    -- Проверяем и показываем права
    IF check_permission(p_login, 'VIEW_PATIENTS') = 1 THEN
        DBMS_OUTPUT.PUT_LINE('- Доступ к данным пациентов');
    END IF;
    
    IF check_permission(p_login, 'EDIT_DOCTORS') = 1 THEN
        DBMS_OUTPUT.PUT_LINE('- Редактирование врачей');
    END IF;
    
    IF check_permission(p_login, 'MANAGE_ALL') = 1 THEN
        DBMS_OUTPUT.PUT_LINE('- Полные административные права');
    END IF;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: неверный логин или пароль');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Системная ошибка: ' || SQLERRM);
END;
/

-- 6. Тестирование системы
BEGIN
    -- Правильные данные
    DBMS_OUTPUT.PUT_LINE('=== Тест с правильными данными ===');
    user_login('admin', 'admin123');
    user_login('doctor', 'doctor123');
    user_login('patient', 'patient123');
    
    -- Неправильные данные
    DBMS_OUTPUT.PUT_LINE('=== Тест с ошибками ===');
    user_login('admin', 'wrongpass');
    user_login('unknown', 'password');
END;
/

-- 7. Пример защищенной процедуры для просмотра пациентов
CREATE OR REPLACE PROCEDURE view_patients(
    p_requesting_user IN VARCHAR2
) AS
    v_cursor SYS_REFCURSOR;
BEGIN
    -- Проверяем права
    IF check_permission(p_requesting_user, 'VIEW_PATIENTS') = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: недостаточно прав');
        RETURN;
    END IF;
    
    -- Если права есть, показываем пациентов
    OPEN v_cursor FOR
    SELECT full_name FROM users WHERE user_type = 'PATIENT';
    
    DBMS_OUTPUT.PUT_LINE('Список пациентов:');
    DBMS_OUTPUT.PUT_LINE('----------------');
    
    DECLARE
        v_name VARCHAR2(100);
    BEGIN
        LOOP
            FETCH v_cursor INTO v_name;
            EXIT WHEN v_cursor%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(v_name);
        END LOOP;
        CLOSE v_cursor;
    END;
END;
/

-- 8. Тестирование защищенной процедуры
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Тест просмотра пациентов админом ===');
    view_patients('admin');
    
    DBMS_OUTPUT.PUT_LINE('=== Тест просмотра пациентов врачом ===');
    view_patients('doctor');
    
    DBMS_OUTPUT.PUT_LINE('=== Тест просмотра пациентов пациентом ===');
    view_patients('patient');
END;
/


drop table admins;

-- 1. Создаем таблицу ADMINS в текущей схеме
CREATE TABLE admins (
    admin_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    login VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(100) NOT NULL
);
/

-- 2. Заполняем тестовыми данными
BEGIN
    -- Администратор 1
    INSERT INTO admins (full_name, email, login, password)
    VALUES (
        'Иванов Иван Иванович',
        'admin1@clinic.ru',
        'admin1',
        DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('AdminPass123!'), 2)
    );
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Тестовые данные добавлены');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
        ROLLBACK;
END;
/

-- 3. Создаем процедуру входа в текущей схеме
CREATE OR REPLACE PROCEDURE admin_login(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_count NUMBER;
    v_admin_name VARCHAR2(100);
BEGIN
    -- Проверяем существование пользователя
    SELECT COUNT(*), MAX(full_name)
    INTO v_count, v_admin_name
    FROM admins
    WHERE login = p_login 
    AND password = DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Выводим результат
    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Успешный вход! Добро пожаловать, ' || v_admin_name || '!');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Ошибка: неверный логин или пароль');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Системная ошибка: ' || SQLERRM);
END admin_login;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

BEGIN
    -- Правильные данные
    DBMS_OUTPUT.PUT_LINE('Тест 1 - правильный логин/пароль:');
    admin_login('admin1', 'AdminPass123!');
    
    -- Неправильный пароль
    DBMS_OUTPUT.PUT_LINE('Тест 2 - неправильный пароль:');
    admin_login('admin1', 'WrongPassword');
    
    -- Несуществующий пользователь
    DBMS_OUTPUT.PUT_LINE('Тест 3 - несуществующий логин:');
    admin_login('unknown', 'SomePassword');
END;


