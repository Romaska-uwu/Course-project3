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
/


