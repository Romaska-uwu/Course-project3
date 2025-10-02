-- Добавление записи в таблицу мецинских историй
CREATE OR REPLACE PROCEDURE add_medical_record(
    p_doctor_id IN NUMBER,
    p_patient_id IN NUMBER DEFAULT 26,
    p_diagnosis IN VARCHAR2,
    p_treatment IN CLOB DEFAULT NULL,
    p_recommendations IN CLOB DEFAULT NULL,
    p_prescriptions IN CLOB DEFAULT NULL
)
AS
BEGIN
    INSERT INTO medical_history (
        patient_id,
        doctor_id,
        visit_date,
        diagnosis,
        treatment,
        recommendations,
        prescriptions
    ) VALUES (
        p_patient_id,
        p_doctor_id,
        SYSDATE,
        p_diagnosis,
        p_treatment,
        p_recommendations,
        p_prescriptions
    );
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Запись успешно добавлена для пациента ID ' || p_patient_id);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при добавлении записи: ' || SQLERRM);
        RAISE;
END add_medical_record;

BEGIN
  add_medical_record(
    p_doctor_id => 65058,
    p_diagnosis => 'Острый бронхит',
    p_treatment => 'Антибиотики, обильное питье, постельный режим'
  );
END;

----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- процедура для изменение записи в медицинской истории
CREATE OR REPLACE PROCEDURE update_medical_record(
    p_record_id IN NUMBER,
    p_new_diagnosis IN VARCHAR2 DEFAULT NULL,
    p_new_treatment IN CLOB DEFAULT NULL,
    p_new_recommendations IN CLOB DEFAULT NULL,
    p_new_prescriptions IN CLOB DEFAULT NULL
)
AS
    v_updated_rows NUMBER;
BEGIN
    UPDATE medical_history
    SET 
        diagnosis = NVL(p_new_diagnosis, diagnosis),
        treatment = NVL(p_new_treatment, treatment),
        recommendations = NVL(p_new_recommendations, recommendations),
        prescriptions = NVL(p_new_prescriptions, prescriptions)
    WHERE 
        record_id = p_record_id
    RETURNING 
        patient_id, doctor_id 
    INTO 
        v_updated_rows, v_updated_rows;
    
    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Запись с ID ' || p_record_id || ' не найдена');
    END IF;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Запись ID ' || p_record_id || ' успешно обновлена');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при обновлении: ' || SQLERRM);
        RAISE;
END update_medical_record;

BEGIN
  update_medical_record(
    p_record_id => 284,
    p_new_diagnosis => 'Легкая простуда',
    p_new_treatment => 'Физиотерапия, ингаляции'
  );
END;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------

--Процедура удаления записи по ID
CREATE OR REPLACE PROCEDURE delete_medical_record(
    p_record_id IN NUMBER
)
AS
    v_patient_id NUMBER;
BEGIN
    -- Получаем ID пациента для сообщения
    SELECT patient_id INTO v_patient_id
    FROM medical_history
    WHERE record_id = p_record_id;
    
    DELETE FROM medical_history
    WHERE record_id = p_record_id;
    
    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Запись с ID ' || p_record_id || ' не найдена');
    END IF;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Запись ID ' || p_record_id || ' пациента ID ' || v_patient_id || ' удалена');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Запись не найдена');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Ошибка при удалении: ' || SQLERRM);
        RAISE;
END delete_medical_record;

EXEC delete_medical_record(284);


BEGIN
    -- 3. История болезни пациента (ID=26)
    DBMS_OUTPUT.PUT_LINE('3. ИСТОРИЯ БОЛЕЗНИ ПАЦИЕНТА (ID=26):');
    print_separator;
    view_patient_26_history;
    DBMS_OUTPUT.PUT_LINE(CHR(10));
END;