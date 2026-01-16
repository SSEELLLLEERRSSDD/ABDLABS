-- Функция загрузки данных в Data Mart (витрину)
create or replace function s_sql_dds.fn_dm_data_load(
    p_start_date date,
    p_end_date date
)
returns text
language plpgsql
as $$
declare
    v_inserted_count integer;
begin
    -- Очистка таблицы за указанный период
    delete from s_sql_dds.t_dm_task
    where order_date between p_start_date and p_end_date;
    
    -- Вставка данных с JOIN на справочники
    insert into s_sql_dds.t_dm_task (
        order_id,
        order_date,
        delivery_date,
        product_id,
        status_id,
        city_id,
        quantity,
        price,
        total_amount,
        discount_percent,
        rating,
        customer_email,
        valid_from,
        valid_to,
        is_current
    )
    select 
        src.order_id,
        src.order_date,
        src.delivery_date,
        
        -- JOIN на справочники для получения ID
        dp.product_id,
        ds.status_id,
        dc.city_id,
        
        -- Факты
        src.quantity,
        src.price,
        src.total_amount,
        src.discount_percent,
        src.rating,
        src.customer_email,
        
        -- SCD Type 2
        src.valid_from,
        src.valid_to,
        src.is_current
        
    from s_sql_dds.t_sql_source_structured src
    
    -- JOIN на справочники по name для получения ID
    left join s_sql_dds.d_product dp 
        on src.product_name = dp.product_name
    left join s_sql_dds.d_status ds 
        on src.status = ds.status_name
    left join s_sql_dds.d_city dc 
        on src.customer_city = dc.city_name
    
    where src.order_date between p_start_date and p_end_date
      and src.is_valid = true;
    
    -- Получение количества вставленных записей
    get diagnostics v_inserted_count = row_count;
    
    -- Обновление статистики
    analyze s_sql_dds.t_dm_task;
    
    return format('Data Mart load completed successfully. Inserted %s records for period %s to %s',
                  v_inserted_count, p_start_date, p_end_date);
                  
exception
    when others then
        raise exception 'Data Mart load failed: %', sqlerrm;
end;
$$;

comment on function s_sql_dds.fn_dm_data_load(date, date) is 
'Функция загрузки данных в Data Mart с JOIN на справочники за указанный период';
