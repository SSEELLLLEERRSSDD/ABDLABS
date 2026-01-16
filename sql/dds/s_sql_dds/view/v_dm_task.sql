-- Представление (VIEW) - витрина данных
-- Денормализованное представление с именами из справочников
drop view if exists s_sql_dds.v_dm_task cascade;

create or replace view s_sql_dds.v_dm_task as
select 
    -- Ключи
    dm.dm_id,
    dm.order_id,
    
    -- Временные измерения
    dm.order_date,
    dm.delivery_date,
    extract(year from dm.order_date) as order_year,
    extract(month from dm.order_date) as order_month,
    extract(quarter from dm.order_date) as order_quarter,
    to_char(dm.order_date, 'Day') as order_day_of_week,
    
    -- Измерения с декодированием (JOIN на справочники)
    dm.product_id,
    dp.product_name,
    
    dm.status_id,
    ds.status_name,
    
    dm.city_id,
    dc.city_name,
    
    -- Факты (количественные признаки)
    dm.quantity,
    dm.price,
    dm.total_amount,
    dm.discount_percent,
    dm.rating,
    
    -- Рассчитываемые метрики
    dm.quantity * dm.price as gross_amount,
    dm.total_amount - (dm.quantity * dm.price) as discount_amount,
    case 
        when dm.rating >= 4 then 'High'
        when dm.rating >= 3 then 'Medium'
        when dm.rating is not null then 'Low'
        else 'Not Rated'
    end as rating_category,
    
    -- Дополнительные атрибуты
    dm.customer_email,
    case 
        when dm.customer_email is not null then 'Yes'
        else 'No'
    end as has_email,
    
    -- SCD Type 2
    dm.valid_from,
    dm.valid_to,
    dm.is_current,
    
    -- Метаданные
    dm.created_at,
    dm.updated_at

from s_sql_dds.t_dm_task dm

-- JOIN на справочники для денормализации
left join s_sql_dds.d_product dp on dm.product_id = dp.product_id
left join s_sql_dds.d_status ds on dm.status_id = ds.status_id
left join s_sql_dds.d_city dc on dm.city_id = dc.city_id;

comment on view s_sql_dds.v_dm_task is 
'Витрина данных: денормализованное представление таблицы фактов с декодированием справочников и расчетными метриками';
