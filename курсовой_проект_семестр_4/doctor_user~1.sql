-- Теперь выполним тестовый блок
DECLARE
    v_doctor_id NUMBER;
    v_patient_id NUMBER;
    v_record_id NUMBER;
    v_ticket_id NUMBER;
    v_cursor SYS_REFCURSOR;
    v_full_name VARCHAR2(100);
    v_diagnosis VARCHAR2(200);
    v_gender VARCHAR2(1);
    v_date DATE;
    v_time VARCHAR2(5);
    v_status VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ФУНКЦИОНАЛА ВРАЧА ===');
    
    -- Получаем ID врача и пациента для тестов
    SELECT doctor_id INTO v_doctor_id FROM doctors WHERE ROWNUM = 1;
    SELECT patient_id INTO v_patient_id FROM patients WHERE ROWNUM = 1;
    
    DBMS_OUTPUT.PUT_LINE('Используем doctor_id: ' || v_doctor_id || ', patient_id: ' || v_patient_id);
    
    -- 1. Добавление записи в историю болезней
    DBMS_OUTPUT.PUT_LINE('1. Добавление записи в историю болезней...');
    doctor_pkg.add_medical_record(
        v_doctor_id,
        v_patient_id,
        NULL,
        SYSDATE,
        'Тестовый диагноз (врач)',
        'Тестовое лечение (врач)',
        'Тестовые рекомендации (врач)',
        'Тестовые назначения (врач)'
    );
    
    -- Получаем ID добавленной записи
    SELECT record_id INTO v_record_id 
    FROM medical_history 
    WHERE patient_id = v_patient_id AND doctor_id = v_doctor_id AND diagnosis = 'Тестовый диагноз (врач)';
    
    DBMS_OUTPUT.PUT_LINE('Добавлена запись с ID: ' || v_record_id);
    
    -- 2. Изменение записи
    DBMS_OUTPUT.PUT_LINE('2. Изменение записи в истории болезней...');
    doctor_pkg.update_medical_record(
        v_doctor_id,
        v_record_id,
        v_patient_id,
        NULL,
        SYSDATE,
        'Тестовый диагноз (врач, измененный)',
        'Тестовое лечение (врач, измененное)',
        'Тестовые рекомендации (врач, измененные)',
        'Тестовые назначения (врач, измененные)'
    );
    DBMS_OUTPUT.PUT_LINE('Запись изменена');
    
    -- 3. Просмотр истории болезней
    DBMS_OUTPUT.PUT_LINE('3. Просмотр истории болезней:');
    v_cursor := doctor_pkg.get_medical_history(v_doctor_id);
    LOOP
        FETCH v_cursor INTO v_record_id, v_patient_id, v_full_name, v_gender, 
                            v_date, v_diagnosis;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_record_id || ' | ' || v_patient_id || ' | ' || 
                             v_full_name || ' | ' || v_gender || ' | ' || 
                             TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_diagnosis);
    END LOOP;
    CLOSE v_cursor;
    
    -- 4. Поиск записи по ID (правильная версия)
DBMS_OUTPUT.PUT_LINE('4. Поиск записи по ID (' || v_record_id || '):');
v_cursor := doctor_pkg.get_medical_history(
    v_doctor_id,
    p_patient_id => v_patient_id
);
LOOP
    FETCH v_cursor INTO v_record_id, v_patient_id, v_full_name, v_gender, 
                        v_date, v_diagnosis;
    EXIT WHEN v_cursor%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE(v_record_id || ' | ' || v_patient_id || ' | ' || 
                         v_full_name || ' | ' || v_gender || ' | ' || 
                         TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_diagnosis);
END LOOP;
CLOSE v_cursor;
    
    -- 5. Сортировка истории болезней по дате
    DBMS_OUTPUT.PUT_LINE('5. Сортировка истории болезней по дате:');
    v_cursor := doctor_pkg.get_medical_history(
        v_doctor_id,
        p_order_by => 'visit_date',
        p_order_dir => 'DESC'
    );
    LOOP
        FETCH v_cursor INTO v_record_id, v_patient_id, v_full_name, v_gender, 
                            v_date, v_diagnosis;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_record_id || ' | ' || v_patient_id || ' | ' || 
                             v_full_name || ' | ' || v_gender || ' | ' || 
                             TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || v_diagnosis);
    END LOOP;
    CLOSE v_cursor;
    
    -- 6. Фильтрация пациентов по полу
    DBMS_OUTPUT.PUT_LINE('6. Фильтрация пациентов по полу (M):');
    v_cursor := doctor_pkg.get_patients(
        v_doctor_id,
        p_gender => 'M'
    );
    LOOP
        FETCH v_cursor INTO v_patient_id, v_full_name, v_gender;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_patient_id || ' | ' || v_full_name || ' | ' || v_gender);
    END LOOP;
    CLOSE v_cursor;
    
    -- 7. Просмотр заказанных талонов
    DBMS_OUTPUT.PUT_LINE('7. Просмотр заказанных талонов:');
    v_cursor := doctor_pkg.get_booked_tickets(v_doctor_id);
    LOOP
        FETCH v_cursor INTO v_ticket_id, v_patient_id, v_full_name, v_date, v_time, v_status;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_ticket_id || ' | ' || v_patient_id || ' | ' || 
                             v_full_name || ' | ' || TO_CHAR(v_date, 'DD.MM.YYYY') || ' | ' || 
                             v_time || ' | ' || v_status);
    END LOOP;
    CLOSE v_cursor;
    
    -- 8. Удаление записи
    DBMS_OUTPUT.PUT_LINE('8. Удаление записи с ID: ' || v_record_id);
    doctor_pkg.delete_medical_record(v_doctor_id, v_record_id);
    DBMS_OUTPUT.PUT_LINE('Запись удалена');
    
    DBMS_OUTPUT.PUT_LINE('=== ТЕСТИРОВАНИЕ ФУНКЦИОНАЛА ВРАЧА ЗАВЕРШЕНО ===');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка: ' || SQLERRM);
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
        ROLLBACK;
END;



