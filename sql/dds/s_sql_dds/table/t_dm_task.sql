-- Таблица фактов (Data Mart) - схема звезда
drop table if exists s_sql_dds.t_dm_task cascade;

create table s_sql_dds.t_dm_task (
    -- Суррогатный ключ
    dm_id bigserial primary key,
    
    -- Бизнес-ключ из источника
    order_id bigint not null,
    
    -- Временные измерения
    order_date date not null,
    delivery_date date,
    
    -- Foreign keys на справочники (измерения)
    product_id integer,
    status_id integer,
    city_id integer,
    
    -- Факты (количественные признаки)
    quantity bigint not null,
    price numeric(10, 2) not null,
    total_amount numeric(12, 2),
    discount_percent numeric(5, 2),
    rating integer,
    
    -- Дополнительные атрибуты
    customer_email varchar(255),
    
    -- Type 2 SCD поля
    valid_from date not null,
    valid_to date,
    is_current boolean default true,
    
    -- Метаданные
    created_at timestamp default current_timestamp,
    updated_at timestamp default current_timestamp,
    
    -- Ограничения
    constraint fk_product foreign key (product_id) references s_sql_dds.d_product(product_id),
    constraint fk_status foreign key (status_id) references s_sql_dds.d_status(status_id),
    constraint fk_city foreign key (city_id) references s_sql_dds.d_city(city_id),
    constraint chk_quantity check (quantity > 0),
    constraint chk_price check (price > 0),
    constraint chk_rating check (rating is null or (rating between 1 and 5)),
    constraint chk_discount check (discount_percent between 0 and 100)
);

-- Индексы для оптимизации запросов
create index idx_dm_task_order_date on s_sql_dds.t_dm_task(order_date);
create index idx_dm_task_order_id on s_sql_dds.t_dm_task(order_id);
create index idx_dm_task_product_id on s_sql_dds.t_dm_task(product_id);
create index idx_dm_task_status_id on s_sql_dds.t_dm_task(status_id);
create index idx_dm_task_city_id on s_sql_dds.t_dm_task(city_id);
create index idx_dm_task_valid_from_to on s_sql_dds.t_dm_task(valid_from, valid_to);
create index idx_dm_task_is_current on s_sql_dds.t_dm_task(is_current);

comment on table s_sql_dds.t_dm_task is 'Таблица фактов (Data Mart) - схема звезда с денормализованными измерениями';
comment on column s_sql_dds.t_dm_task.dm_id is 'Суррогатный ключ витрины';
comment on column s_sql_dds.t_dm_task.order_id is 'ID заказа (бизнес-ключ)';
comment on column s_sql_dds.t_dm_task.order_date is 'Дата заказа';
comment on column s_sql_dds.t_dm_task.delivery_date is 'Дата доставки';
comment on column s_sql_dds.t_dm_task.product_id is 'FK на справочник продуктов';
comment on column s_sql_dds.t_dm_task.status_id is 'FK на справочник статусов';
comment on column s_sql_dds.t_dm_task.city_id is 'FK на справочник городов';
comment on column s_sql_dds.t_dm_task.quantity is 'Количество';
comment on column s_sql_dds.t_dm_task.price is 'Цена за единицу';
comment on column s_sql_dds.t_dm_task.total_amount is 'Общая сумма с учетом скидки';
comment on column s_sql_dds.t_dm_task.discount_percent is 'Процент скидки';
comment on column s_sql_dds.t_dm_task.rating is 'Рейтинг заказа';
comment on column s_sql_dds.t_dm_task.customer_email is 'Email клиента';
comment on column s_sql_dds.t_dm_task.valid_from is 'Дата начала действия записи';
comment on column s_sql_dds.t_dm_task.valid_to is 'Дата окончания действия записи';
comment on column s_sql_dds.t_dm_task.is_current is 'Признак текущей версии записи';
