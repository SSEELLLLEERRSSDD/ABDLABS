-- Создание схемы
create schema if not exists s_sql_dds;

-- Альтернативная версия: все поля TEXT (для гарантированной загрузки "как есть")
drop table if exists s_sql_dds.t_sql_source_unstructured cascade;

create table s_sql_dds.t_sql_source_unstructured (
    order_id text,
    order_date text,
    product_name text,
    quantity text,
    price text,
    status text,
    customer_city text,
    customer_email text,
    rating text,
    discount_percent text,
    delivery_date text
);

comment on table s_sql_dds.t_sql_source_unstructured is 'Неструктурированные данные о заказах (все поля TEXT для загрузки "как есть")';
comment on column s_sql_dds.t_sql_source_unstructured.order_id is 'ID заказа (текст)';
comment on column s_sql_dds.t_sql_source_unstructured.order_date is 'Дата заказа (текст)';
comment on column s_sql_dds.t_sql_source_unstructured.product_name is 'Название продукта';
comment on column s_sql_dds.t_sql_source_unstructured.quantity is 'Количество (текст)';
comment on column s_sql_dds.t_sql_source_unstructured.price is 'Цена (текст)';
comment on column s_sql_dds.t_sql_source_unstructured.status is 'Статус заказа';
comment on column s_sql_dds.t_sql_source_unstructured.customer_city is 'Город клиента';
comment on column s_sql_dds.t_sql_source_unstructured.customer_email is 'Email клиента';
comment on column s_sql_dds.t_sql_source_unstructured.rating is 'Рейтинг (текст)';
comment on column s_sql_dds.t_sql_source_unstructured.discount_percent is 'Процент скидки (текст)';
comment on column s_sql_dds.t_sql_source_unstructured.delivery_date is 'Дата доставки (текст)';
