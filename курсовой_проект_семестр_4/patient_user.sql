-- 1. Проверяем, что таблица patients существует (из вашего исходного кода)
-- Она уже должна быть создана с полями:
-- patient_id, full_name, birth_date, gender, address, phone, 
-- medical_card_number, login, password

-- 2. Создаем процедуру входа для пациентов
CREATE OR REPLACE PROCEDURE patient_login(
    p_login IN VARCHAR2,
    p_password IN VARCHAR2
) AS
    v_patient_id NUMBER;
    v_full_name VARCHAR2(100);
    v_hashed_pwd VARCHAR2(100);
    v_medical_card VARCHAR2(20);
BEGIN
    -- Хешируем введенный пароль
    v_hashed_pwd := DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), 2);
    
    -- Ищем пациента
    SELECT patient_id, full_name, medical_card_number
    INTO v_patient_id, v_full_name, v_medical_card
    FROM patients
    WHERE login = p_login 
    AND password = v_hashed_pwd;
    
    -- Если найдено (не было исключения NO_DATA_FOUND)
    DBMS_OUTPUT.PUT_LINE('Успешный вход! Добро пожаловать, ' || v_full_name || '!');
    DBMS_OUTPUT.PUT_LINE('Ваш номер медкарты: ' || v_medical_card);
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: неверный логин или пароль');
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка системы: найдено несколько пациентов с таким логином');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Системная ошибка: ' || SQLERRM);
END patient_login;
/

-- 3. Даем права на выполнение процедуры пациенту
GRANT EXECUTE ON patient_login TO patient_user;

-- 4. Тестируем
BEGIN
    -- Тест 1: Правильные данные (используйте реальные данные из вашей таблицы patients)
    DBMS_OUTPUT.PUT_LINE('=== Тест 1: Правильный логин/пароль ===');
    patient_login('semenovav', 'patient1'); -- Замените на реальные данные
    
    -- Тест 2: Неправильный пароль
    DBMS_OUTPUT.PUT_LINE('=== Тест 2: Неправильный пароль ===');
    patient_login('semenovav', 'wrongpass');
    
    -- Тест 3: Несуществующий логин
    DBMS_OUTPUT.PUT_LINE('=== Тест 3: Несуществующий логин ===');
    patient_login('unknown', 'patient1');
END;
/

select * FROM patients;



DECLARE
    v_patient_id NUMBER := 5; -- ID тестового пациента
    v_doctor_id NUMBER;
    v_ticket_id NUMBER;
    v_available_ticket_id NUMBER;
    v_record_id NUMBER;
    v_cursor SYS_REFCURSOR;
    v_full_name VARCHAR2(100);
    v_specialization VARCHAR2(50);
    v_date DATE;
    v_time VARCHAR2(5);
    v_status VARCHAR2(20);
    v_diagnosis VARCHAR2(200);
    v_counter NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ФУНКЦИОНАЛА ПАЦИЕНТА (ID=' || v_patient_id || ') ===');
    
    -- 1. Добавление талона (бронирование)
    DBMS_OUTPUT.PUT_LINE('1. Бронирование талона...');
    
    BEGIN
        -- Получаем ID свободного талона
        SELECT ticket_id, doctor_id INTO v_available_ticket_id, v_doctor_id 
        FROM available_tickets 
        WHERE ROWNUM = 1;
        
        -- Бронируем талон
        patient_pkg.book_ticket(v_patient_id, v_available_ticket_id);
        
        -- Получаем ID забронированного талона
        SELECT ticket_id INTO v_ticket_id 
        FROM booked_tickets 
        WHERE patient_id = v_patient_id AND status = 'подтвержден' AND ROWNUM = 1;
        
        DBMS_OUTPUT.PUT_LINE('Успешно: Забронирован талон с ID: ' || v_ticket_id);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка: Нет доступных талонов для бронирования');
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при бронировании: ' || SQLERRM);
    END;
    
    -- 2. Просмотр заказанных талонов (первые 100)
    DBMS_OUTPUT.PUT_LINE('2. Просмотр заказанных талонов (первые 100):');
    BEGIN
        v_cursor := patient_pkg.get_booked_tickets(v_patient_id);
        v_counter := 0;
        LOOP
            BEGIN
                FETCH v_cursor INTO v_ticket_id, v_doctor_id, v_full_name, v_specialization, 
                                    v_date, v_time, v_status;
                EXIT WHEN v_cursor%NOTFOUND OR v_counter >= 100;
                
                DBMS_OUTPUT.PUT_LINE(
                    v_ticket_id || ' | ' || 
                    v_doctor_id || ' | ' || 
                    v_full_name || ' | ' || 
                    v_specialization || ' | ' || 
                    TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || 
                    v_time || ' | ' || 
                    v_status
                );
                v_counter := v_counter + 1;
            EXCEPTION
                WHEN OTHERS THEN
                    DBMS_OUTPUT.PUT_LINE('Ошибка при обработке записи: ' || SQLERRM);
                    EXIT;
            END;
        END LOOP;
        CLOSE v_cursor;
        DBMS_OUTPUT.PUT_LINE('Выведено записей: ' || v_counter);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при получении талонов: ' || SQLERRM);
            IF v_cursor%ISOPEN THEN
                CLOSE v_cursor;
            END IF;
    END;
    
    -- 3. Отмена талона (если был забронирован)
    IF v_ticket_id IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('3. Отмена талона с ID: ' || v_ticket_id);
        BEGIN
            patient_pkg.cancel_ticket(v_patient_id, v_ticket_id);
            DBMS_OUTPUT.PUT_LINE('Успешно: Талон отменен');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Ошибка при отмене талона: ' || SQLERRM);
        END;
    END IF;
    
    -- 4. Просмотр врачей (первые 100)
    DBMS_OUTPUT.PUT_LINE('4. Просмотр врачей (первые 100):');
    BEGIN
        v_cursor := patient_pkg.get_doctors();
        v_counter := 0;
        LOOP
            FETCH v_cursor INTO v_doctor_id, v_full_name, v_specialization;
            EXIT WHEN v_cursor%NOTFOUND OR v_counter >= 100;
            DBMS_OUTPUT.PUT_LINE(v_doctor_id || ' | ' || v_full_name || ' | ' || v_specialization);
            v_counter := v_counter + 1;
        END LOOP;
        CLOSE v_cursor;
        DBMS_OUTPUT.PUT_LINE('Выведено записей: ' || v_counter);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при получении списка врачей: ' || SQLERRM);
            IF v_cursor%ISOPEN THEN
                CLOSE v_cursor;
            END IF;
    END;
    
    -- 5. Просмотр свободных талонов (первые 100)
    DBMS_OUTPUT.PUT_LINE('5. Просмотр свободных талонов (первые 100):');
    BEGIN
        v_cursor := patient_pkg.get_available_tickets();
        v_counter := 0;
        LOOP
            FETCH v_cursor INTO v_ticket_id, v_doctor_id, v_full_name, v_specialization, 
                                v_date, v_time;
            EXIT WHEN v_cursor%NOTFOUND OR v_counter >= 100;
            DBMS_OUTPUT.PUT_LINE(v_ticket_id || ' | ' || v_doctor_id || ' | ' || 
                                 v_full_name || ' | ' || v_specialization || ' | ' || 
                                 TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_time);
            v_counter := v_counter + 1;
        END LOOP;
        CLOSE v_cursor;
        DBMS_OUTPUT.PUT_LINE('Выведено записей: ' || v_counter);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при получении свободных талонов: ' || SQLERRM);
            IF v_cursor%ISOPEN THEN
                CLOSE v_cursor;
            END IF;
    END;
    
    -- 6. Просмотр истории болезней (первые 100)
    DBMS_OUTPUT.PUT_LINE('6. Просмотр истории болезней (первые 100):');
    BEGIN
        v_cursor := patient_pkg.get_medical_history(v_patient_id);
        v_counter := 0;
        LOOP
            FETCH v_cursor INTO v_record_id, v_doctor_id, v_full_name, v_specialization, 
                                v_date, v_diagnosis;
            EXIT WHEN v_cursor%NOTFOUND OR v_counter >= 100;
            DBMS_OUTPUT.PUT_LINE(v_record_id || ' | ' || v_doctor_id || ' | ' || 
                                 v_full_name || ' | ' || v_specialization || ' | ' || 
                                 TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_diagnosis);
            v_counter := v_counter + 1;
        END LOOP;
        CLOSE v_cursor;
        DBMS_OUTPUT.PUT_LINE('Выведено записей: ' || v_counter);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Ошибка при получении истории болезней: ' || SQLERRM);
            IF v_cursor%ISOPEN THEN
                CLOSE v_cursor;
            END IF;
    END;
    
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ЗАВЕРШЕНО ===');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Критическая ошибка: ' || SQLERRM);
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
END;
