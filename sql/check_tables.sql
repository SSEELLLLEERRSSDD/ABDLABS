-- Проверка типов данных в таблицах

-- Проверка t_sql_source_unstructured
SELECT 
    column_name, 
    data_type,
    character_maximum_length,
    numeric_precision
FROM information_schema.columns 
WHERE table_schema = 's_sql_dds' 
  AND table_name = 't_sql_source_unstructured'
ORDER BY ordinal_position;

-- Проверка t_sql_source_structured
SELECT 
    column_name, 
    data_type,
    character_maximum_length,
    numeric_precision
FROM information_schema.columns 
WHERE table_schema = 's_sql_dds' 
  AND table_name = 't_sql_source_structured'
ORDER BY ordinal_position;
