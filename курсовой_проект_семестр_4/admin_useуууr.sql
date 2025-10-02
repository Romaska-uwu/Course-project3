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
/

-- 4. Тестируем процедуру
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
/















