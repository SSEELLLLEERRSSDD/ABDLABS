-- MySQL: Целевая таблица Data Mart
DROP TABLE IF EXISTS t_dm_task;

CREATE TABLE t_dm_task (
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
    INDEX idx_dm_order_date (order_date),
    INDEX idx_dm_order_id (order_id),
    INDEX idx_dm_product_id (product_id),
    INDEX idx_dm_status_id (status_id),
    INDEX idx_dm_city_id (city_id),
    INDEX idx_dm_valid_from_to (valid_from, valid_to),
    INDEX idx_dm_is_current (is_current),
    
    -- Ограничения
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_price CHECK (price > 0),
    CONSTRAINT chk_rating CHECK (rating IS NULL OR (rating BETWEEN 1 AND 5)),
    CONSTRAINT chk_discount CHECK (discount_percent BETWEEN 0 AND 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Data Mart: таблица фактов';
