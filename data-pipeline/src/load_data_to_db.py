
import psycopg2
from psycopg2.extras import execute_values
import pandas as pd
from typing import Dict, Any


def load_data_to_db(df: pd.DataFrame, db_config: Dict[str, Any], 
                    schema: str, table: str) -> bool:

    try:
        conn = psycopg2.connect(**db_config)
        cursor = conn.cursor()
        
        print(f"Подключение к БД установлено")
        
        truncate_query = f"TRUNCATE TABLE {schema}.{table};"
        cursor.execute(truncate_query)
        print(f"Таблица {schema}.{table} очищена")
        
        df_clean = df.copy()
        
        for col in df_clean.columns:
            df_clean[col] = df_clean[col].apply(lambda x: str(x) if pd.notna(x) else None)
        
        columns = df_clean.columns.tolist()
        values = df_clean.values.tolist()
        
        print(f"Подготовлено записей для загрузки: {len(values)}")
        
        insert_query = f"""
            INSERT INTO {schema}.{table} ({', '.join(columns)})
            VALUES %s
        """
        
        execute_values(cursor, insert_query, values, page_size=100)
        
        conn.commit()
        
        cursor.execute(f"SELECT COUNT(*) FROM {schema}.{table}")
        count = cursor.fetchone()[0]
        
        print(f"Загружено {count} записей в {schema}.{table}")
        
        cursor.close()
        conn.close()
        
        return True
        
    except Exception as e:
        print(f"Ошибка при загрузке данных: {e}")
        import traceback
        print(f"Детали:\n{traceback.format_exc()}")
        
        if 'conn' in locals():
            conn.rollback()
            conn.close()
        return False


if __name__ == "__main__":

    from get_dataset import get_dataset
    import sys
    sys.path.append('../..')
    from config import DB_CONFIG, SCHEMA_NAME, SOURCE_UNSTRUCTURED_TABLE
    
    df = get_dataset(50)
    success = load_data_to_db(df, DB_CONFIG, SCHEMA_NAME, SOURCE_UNSTRUCTURED_TABLE)
    print(f"Загрузка завершена: {'успешно' if success else 'с ошибкой'}")
