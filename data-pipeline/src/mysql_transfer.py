
import psycopg2
import mysql.connector
from datetime import datetime
from typing import Dict, Any
import pandas as pd


def transfer_to_mysql_staging(pg_config: Dict[str, Any], mysql_config: Dict[str, Any],
                               pg_schema: str, view_name: str, 
                               mysql_table: str, start_date: datetime, 
                               end_date: datetime) -> bool:
    pg_conn = None
    mysql_conn = None
    
    try:
        print(f"\n[TRANSFER] Перекладка данных PostgreSQL → MySQL")
        print(f"Источник: {pg_schema}.{view_name}")
        print(f"Назначение: MySQL.{mysql_table}")
        print(f"Период: {start_date.date()} - {end_date.date()}")
        

        pg_conn = psycopg2.connect(**pg_config)
        pg_cursor = pg_conn.cursor()
        

        query = f"""
            SELECT 
                order_id, order_date, delivery_date,
                product_id, status_id, city_id,
                quantity, price, total_amount,
                discount_percent, rating, customer_email,
                valid_from, valid_to, is_current
            FROM {pg_schema}.{view_name}
            WHERE order_date BETWEEN %s AND %s
        """
        
        pg_cursor.execute(query, (start_date.date(), end_date.date()))
        rows = pg_cursor.fetchall()
        
        print(f"Прочитано из PostgreSQL: {len(rows)} записей")
        
        if len(rows) == 0:
            print("Нет данных для переноса")
            pg_cursor.close()
            pg_conn.close()
            return True
        

        mysql_conn = mysql.connector.connect(**mysql_config)
        mysql_cursor = mysql_conn.cursor()
        

        delete_query = f"""
            DELETE FROM {mysql_table}
            WHERE order_date BETWEEN %s AND %s
        """
        mysql_cursor.execute(delete_query, (start_date.date(), end_date.date()))
        deleted_count = mysql_cursor.rowcount
        print(f"Удалено старых записей из MySQL staging: {deleted_count}")
        

        insert_query = f"""
            INSERT INTO {mysql_table} (
                order_id, order_date, delivery_date,
                product_id, status_id, city_id,
                quantity, price, total_amount,
                discount_percent, rating, customer_email,
                valid_from, valid_to, is_current
            ) VALUES (
                %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s
            )
        """
        
        mysql_cursor.executemany(insert_query, rows)
        mysql_conn.commit()
        
        inserted_count = mysql_cursor.rowcount
        print(f"Вставлено в MySQL staging: {inserted_count} записей")
        

        pg_cursor.close()
        pg_conn.close()
        mysql_cursor.close()
        mysql_conn.close()
        
        return True
        
    except Exception as e:
        print(f"Ошибка при переносе данных в MySQL: {e}")
        if pg_conn:
            pg_conn.close()
        if mysql_conn:
            mysql_conn.rollback()
            mysql_conn.close()
        return False


def load_mysql_dm_table(mysql_config: Dict[str, Any], procedure_name: str,
                        start_date: datetime, end_date: datetime) -> bool:
    try:
        print(f"\n[MYSQL LOAD] Запуск процедуры {procedure_name}")
        print(f"Период: {start_date.date()} - {end_date.date()}")
        
        conn = mysql.connector.connect(**mysql_config)
        cursor = conn.cursor()
        
        cursor.callproc(procedure_name, [start_date.date(), end_date.date()])
        
        for result in cursor.stored_results():
            row = result.fetchone()
            if row:
                print(f"Результат: {row[0]}")
        
        conn.commit()
        
        cursor.execute("SELECT COUNT(*) FROM t_dm_task")
        count = cursor.fetchone()[0]
        print(f"Всего записей в MySQL Data Mart: {count}")
        
        cursor.close()
        conn.close()
        
        return True
        
    except Exception as e:
        print(f"Ошибка при загрузке MySQL Data Mart: {e}")
        if 'conn' in locals():
            conn.rollback()
            conn.close()
        return False


if __name__ == "__main__":
    import sys
    sys.path.append('../..')
    from config import (DB_CONFIG, MYSQL_CONFIG, SCHEMA_NAME, 
                       MYSQL_STG_TABLE, MYSQL_PROCEDURE_NAME, 
                       START_DATE, END_DATE)

    success1 = transfer_to_mysql_staging(
        DB_CONFIG, MYSQL_CONFIG, SCHEMA_NAME, 'v_dm_task',
        MYSQL_STG_TABLE, START_DATE, END_DATE
    )
    

    if success1:
        success2 = load_mysql_dm_table(
            MYSQL_CONFIG, MYSQL_PROCEDURE_NAME,
            START_DATE, END_DATE
        )
    
    print(f"\nПерекладка завершена: {'успешно' if success1 and success2 else 'с ошибкой'}")
