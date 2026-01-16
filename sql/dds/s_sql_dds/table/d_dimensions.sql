-- Таблицы-справочники (Dimensions) для категориальных признаков

-- Справочник продуктов
drop table if exists s_sql_dds.d_product cascade;

create table s_sql_dds.d_product (
    product_id serial primary key,
    product_name varchar(100) not null unique,
    created_at timestamp default current_timestamp
);

comment on table s_sql_dds.d_product is 'Справочник продуктов';
comment on column s_sql_dds.d_product.product_id is 'Суррогатный ключ продукта';
comment on column s_sql_dds.d_product.product_name is 'Название продукта';

-- Справочник статусов
drop table if exists s_sql_dds.d_status cascade;

create table s_sql_dds.d_status (
    status_id serial primary key,
    status_name varchar(50) not null unique,
    created_at timestamp default current_timestamp
);

comment on table s_sql_dds.d_status is 'Справочник статусов заказов';
comment on column s_sql_dds.d_status.status_id is 'Суррогатный ключ статуса';
comment on column s_sql_dds.d_status.status_name is 'Название статуса';

-- Справочник городов
drop table if exists s_sql_dds.d_city cascade;

create table s_sql_dds.d_city (
    city_id serial primary key,
    city_name varchar(100) not null unique,
    created_at timestamp default current_timestamp
);

comment on table s_sql_dds.d_city is 'Справочник городов';
comment on column s_sql_dds.d_city.city_id is 'Суррогатный ключ города';
comment on column s_sql_dds.d_city.city_name is 'Название города';

-- Индексы для быстрого поиска по name
create index idx_d_product_name on s_sql_dds.d_product(product_name);
create index idx_d_status_name on s_sql_dds.d_status(status_name);
create index idx_d_city_name on s_sql_dds.d_city(city_name);

-- Заполнение справочников из t_sql_source_structured
insert into s_sql_dds.d_product (product_name)
select distinct product_name
from s_sql_dds.t_sql_source_structured
where product_name is not null
on conflict (product_name) do nothing;

insert into s_sql_dds.d_status (status_name)
select distinct status
from s_sql_dds.t_sql_source_structured
where status is not null
on conflict (status_name) do nothing;

insert into s_sql_dds.d_city (city_name)
select distinct customer_city
from s_sql_dds.t_sql_source_structured
where customer_city is not null
on conflict (city_name) do nothing;
