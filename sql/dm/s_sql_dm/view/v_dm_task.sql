-- MySQL: Представление витрины данных
DROP VIEW IF EXISTS v_dm_task;

CREATE VIEW v_dm_task AS
SELECT 
    -- Ключи
    dm_id,
    order_id,
    
    -- Временные измерения
    order_date,
    delivery_date,
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    QUARTER(order_date) AS order_quarter,
    DAYNAME(order_date) AS order_day_of_week,
    
    -- Измерения (ID справочников)
    product_id,
    status_id,
    city_id,
    
    -- Факты
    quantity,
    price,
    total_amount,
    discount_percent,
    rating,
    
    -- Рассчитываемые метрики
    quantity * price AS gross_amount,
    total_amount - (quantity * price) AS discount_amount,
    CASE 
        WHEN rating >= 4 THEN 'High'
        WHEN rating >= 3 THEN 'Medium'
        WHEN rating IS NOT NULL THEN 'Low'
        ELSE 'Not Rated'
    END AS rating_category,
    
    -- Дополнительные атрибуты
    customer_email,
    CASE 
        WHEN customer_email IS NOT NULL THEN 'Yes'
        ELSE 'No'
    END AS has_email,
    
    -- SCD Type 2
    valid_from,
    valid_to,
    is_current,
    
    -- Метаданные
    created_at,
    updated_at

FROM t_dm_task;
