-- Таблица для структурированных (очищенных) данных
drop table if exists s_sql_dds.t_sql_source_structured;

create table s_sql_dds.t_sql_source_structured (
    id bigserial primary key,
    order_id bigint not null,
    order_date date not null,
    product_name varchar(100) not null,
    quantity bigint not null check (quantity > 0),
    price numeric(10, 2) not null check (price > 0),
    total_amount numeric(12, 2),
    status varchar(50) not null,
    customer_city varchar(100) not null,
    customer_email varchar(255),
    rating integer check (rating between 1 and 5),
    discount_percent numeric(5, 2) check (discount_percent between 0 and 100),
    delivery_date date,
    is_valid boolean default true,
    created_at timestamp default current_timestamp,
    valid_from date not null,
    valid_to date,
    is_current boolean default true
);

-- Индексы для оптимизации
create index idx_order_date on s_sql_dds.t_sql_source_structured(order_date);
create index idx_order_id on s_sql_dds.t_sql_source_structured(order_id);
create index idx_product_name on s_sql_dds.t_sql_source_structured(product_name);
create index idx_valid_from_to on s_sql_dds.t_sql_source_structured(valid_from, valid_to);
create index idx_is_current on s_sql_dds.t_sql_source_structured(is_current);

comment on table s_sql_dds.t_sql_source_structured is 'Структурированные и очищенные данные о заказах (Type 2 SCD)';
comment on column s_sql_dds.t_sql_source_structured.id is 'Суррогатный ключ';
comment on column s_sql_dds.t_sql_source_structured.order_id is 'ID заказа (бизнес-ключ)';
comment on column s_sql_dds.t_sql_source_structured.order_date is 'Дата заказа';
comment on column s_sql_dds.t_sql_source_structured.product_name is 'Название продукта';
comment on column s_sql_dds.t_sql_source_structured.quantity is 'Количество (положительное)';
comment on column s_sql_dds.t_sql_source_structured.price is 'Цена за единицу (положительная)';
comment on column s_sql_dds.t_sql_source_structured.total_amount is 'Общая сумма с учетом скидки';
comment on column s_sql_dds.t_sql_source_structured.status is 'Статус заказа';
comment on column s_sql_dds.t_sql_source_structured.customer_city is 'Город клиента';
comment on column s_sql_dds.t_sql_source_structured.customer_email is 'Email клиента (валидный)';
comment on column s_sql_dds.t_sql_source_structured.rating is 'Рейтинг (1-5)';
comment on column s_sql_dds.t_sql_source_structured.discount_percent is 'Процент скидки (0-100)';
comment on column s_sql_dds.t_sql_source_structured.delivery_date is 'Дата доставки';
comment on column s_sql_dds.t_sql_source_structured.is_valid is 'Признак валидности записи';
comment on column s_sql_dds.t_sql_source_structured.created_at is 'Время создания записи';
comment on column s_sql_dds.t_sql_source_structured.valid_from is 'Дата начала действия записи';
comment on column s_sql_dds.t_sql_source_structured.valid_to is 'Дата окончания действия записи';
comment on column s_sql_dds.t_sql_source_structured.is_current is 'Признак текущей версии записи';

-- Создание копии таблицы для тестов
drop table if exists s_sql_dds.t_sql_source_structured_copy;

create table s_sql_dds.t_sql_source_structured_copy (like s_sql_dds.t_sql_source_structured including all);

comment on table s_sql_dds.t_sql_source_structured_copy is 'Копия структурированной таблицы для тестирования';
