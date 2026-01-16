-- MySQL: Процедура для перекладки данных из staging в целевую таблицу
DELIMITER $$

DROP PROCEDURE IF EXISTS fn_dm_data_stg_to_dm_load$$

CREATE PROCEDURE fn_dm_data_stg_to_dm_load(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    DECLARE v_inserted_count INT DEFAULT 0;
    DECLARE v_deleted_count INT DEFAULT 0;
    
    -- Обработка ошибок
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Откат транзакции при ошибке
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error in fn_dm_data_stg_to_dm_load';
    END;
    
    -- Начало транзакции
    START TRANSACTION;
    
    -- Удаление данных за указанный период из целевой таблицы
    DELETE FROM t_dm_task
    WHERE order_date BETWEEN p_start_date AND p_end_date;
    
    SET v_deleted_count = ROW_COUNT();
    
    -- Вставка данных из staging таблицы
    INSERT INTO t_dm_task (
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
    SELECT 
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
    FROM t_dm_stg_task
    WHERE order_date BETWEEN p_start_date AND p_end_date;
    
    SET v_inserted_count = ROW_COUNT();
    
    -- Фиксация транзакции
    COMMIT;
    
    -- Вывод результата
    SELECT CONCAT(
        'MySQL Data Mart load completed. ',
        'Deleted: ', v_deleted_count, ' records. ',
        'Inserted: ', v_inserted_count, ' records. ',
        'Period: ', p_start_date, ' to ', p_end_date
    ) AS result;
    
END$$

DELIMITER ;
