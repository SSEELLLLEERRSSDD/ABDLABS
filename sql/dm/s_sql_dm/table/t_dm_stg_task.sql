-- MySQL: Staging таблица для промежуточной загрузки из PostgreSQL
DROP TABLE IF EXISTS t_dm_stg_task;

CREATE TABLE t_dm_stg_task (
    -- Суррогатный ключ
    dm_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    
    -- Бизнес-ключ
    order_id BIGINT NOT NULL,
    
    -- Временные измерения
    order_date DATE NOT NULL,
    delivery_date DATE,
    
    -- Foreign keys на справочники
    product_id INT,
    status_id INT,
    city_id INT,
    
    -- Факты
    quantity BIGINT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    total_amount DECIMAL(12, 2),
    discount_percent DECIMAL(5, 2),
    rating INT,
    
    -- Дополнительные атрибуты
    customer_email VARCHAR(255),
    
    -- SCD Type 2
    valid_from DATE NOT NULL,
    valid_to DATE,
    is_current BOOLEAN DEFAULT TRUE,
    
    -- Метаданные
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Индексы
    INDEX idx_stg_order_date (order_date),
    INDEX idx_stg_order_id (order_id),
    INDEX idx_stg_product_id (product_id),
    INDEX idx_stg_status_id (status_id),
    INDEX idx_stg_city_id (city_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Staging таблица для загрузки данных из PostgreSQL';
