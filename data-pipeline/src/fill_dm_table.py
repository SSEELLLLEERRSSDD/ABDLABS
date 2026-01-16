
import psycopg2
from datetime import datetime
from typing import Dict, Any


def fill_dm_table(db_config: Dict[str, Any], schema: str, 
                  function_name: str, start_date: datetime, 
                  end_date: datetime) -> bool:
    try:
        
        conn = psycopg2.connect(**db_config)
        cursor = conn.cursor()
        
        print(f"Запуск функции {schema}.{function_name}")
        print(f"Период: {start_date.date()} - {end_date.date()}")
        
        
        query = f"SELECT {schema}.{function_name}(%s::date, %s::date);"
        cursor.execute(query, (start_date.date(), end_date.date()))
        
        result = cursor.fetchone()
        
        conn.commit()
        
        print(f"Функция выполнена успешно. Результат: {result[0] if result else 'OK'}")
        
        
        cursor.execute(f"SELECT COUNT(*) FROM {schema}.t_dm_task")
        count = cursor.fetchone()[0]
        print(f"Всего записей в Data Mart: {count}")
        
        cursor.close()
        conn.close()
        
        return True
        
    except Exception as e:
        print(f"Ошибка при загрузке Data Mart: {e}")
        if 'conn' in locals():
            conn.rollback()
            conn.close()
        return False


if __name__ == "__main__":
    
    import sys
    sys.path.append('../..')
    from config import DB_CONFIG, SCHEMA_NAME, START_DATE, END_DATE
    
    success = fill_dm_table(
        DB_CONFIG, 
        SCHEMA_NAME, 
        'fn_dm_data_load',
        START_DATE,
        END_DATE
    )
    print(f"Загрузка Data Mart завершена: {'успешно' if success else 'с ошибкой'}")
