-- Функция для ETL процесса: очистка данных от аномалий и загрузка
create or replace function s_sql_dds.fn_etl_data_load(
    p_start_date date,
    p_end_date date
)
returns text
language plpgsql
as $$
declare
    v_inserted_count integer;
begin
    -- Очистка целевой таблицы
    truncate table s_sql_dds.t_sql_source_structured;
    
    -- Вставка очищенных и трансформированных данных
    with cleaned_data as (
        select
            -- Преобразование order_id из текста в число
            case
                when order_id ~ '^\-?[0-9]+$' then order_id::bigint
                else null
            end as order_id,
            
            -- Преобразование и валидация даты заказа
            case
                when order_date ~ '^\d{4}-\d{2}-\d{2}$' 
                     and order_date::date between '2000-01-01' and current_date
                then order_date::date
                else null
            end as order_date,
            
            -- Очистка названия продукта
            coalesce(nullif(trim(product_name), ''), 'Unknown') as product_name,
            
            -- Очистка количества (только положительные значения)
            case
                when quantity ~ '^\-?[0-9]+$' and quantity::bigint > 0 and quantity::bigint < 1000 
                then quantity::bigint
                else 1
            end as quantity,
            
            -- Очистка цены (только положительные, убираем выбросы)
            case
                when price ~ '^\-?[0-9]+\.?[0-9]*$' and price::numeric > 0 and price::numeric < 50000 
                then price::numeric
                when price ~ '^\-?[0-9]+\.?[0-9]*$' and price::numeric > 0 
                then 50000
                else 100
            end as price,
            
            -- Статус
            coalesce(nullif(trim(status), ''), 'Unknown') as status,
            
            -- Город
            coalesce(nullif(trim(customer_city), ''), 'Unknown') as customer_city,
            
            -- Email (валидация)
            case
                when customer_email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
                then customer_email
                else null
            end as customer_email,
            
            -- Рейтинг (только 1-5)
            case
                when rating ~ '^[0-9]+$' and rating::integer between 1 and 5 
                then rating::integer
                else null
            end as rating,
            
            -- Скидка (только 0-100)
            case
                when discount_percent ~ '^[0-9]+\.?[0-9]*$' 
                     and discount_percent::numeric between 0 and 100 
                then discount_percent::numeric
                else 0
            end as discount_percent,
            
            -- Дата доставки
            case
                when delivery_date ~ '^\d{4}-\d{2}-\d{2}$'
                     and delivery_date::date >= order_date::date
                     and delivery_date::date <= order_date::date + interval '90 days'
                then delivery_date::date
                else null
            end as delivery_date
            
        from s_sql_dds.t_sql_source_unstructured
        where order_date is not null
          and order_date ~ '^\d{4}-\d{2}-\d{2}$'
    ),
    
    -- Удаление дубликатов (оставляем первое вхождение)
    deduplicated_data as (
        select distinct on (order_id, order_date, product_name)
            *
        from cleaned_data
        where order_id is not null
        order by order_id, order_date, product_name
    ),
    
    -- Фильтрация по периоду
    filtered_data as (
        select *
        from deduplicated_data
        where order_date between p_start_date and p_end_date
          and order_date is not null
    )
    
    -- Вставка в целевую таблицу
    insert into s_sql_dds.t_sql_source_structured (
        order_id,
        order_date,
        product_name,
        quantity,
        price,
        total_amount,
        status,
        customer_city,
        customer_email,
        rating,
        discount_percent,
        delivery_date,
        is_valid,
        valid_from,
        valid_to,
        is_current
    )
    select
        order_id,
        order_date,
        product_name,
        quantity,
        price,
        -- Расчет общей суммы с учетом скидки
        round(quantity * price * (1 - discount_percent / 100.0), 2) as total_amount,
        status,
        customer_city,
        customer_email,
        rating,
        discount_percent,
        delivery_date,
        true as is_valid,
        order_date as valid_from,
        null as valid_to,
        true as is_current
    from filtered_data;
    
    -- Получение количества вставленных записей
    get diagnostics v_inserted_count = row_count;
    
    -- Обновление статистики
    analyze s_sql_dds.t_sql_source_structured;
    
    return format('ETL completed successfully. Inserted %s records for period %s to %s',
                  v_inserted_count, p_start_date, p_end_date);
                  
exception
    when others then
        raise exception 'ETL failed: %', sqlerrm;
end;
$$;

comment on function s_sql_dds.fn_etl_data_load(date, date) is 
'Функция ETL: очистка данных от аномалий и загрузка в структурированную таблицу за указанный период (работает с TEXT входными данными)';
