
import sys
from pathlib import Path

# Добавляем путь к конфигу
sys.path.append(str(Path(__file__).parent.parent.parent))

from config import (
    DB_CONFIG, MYSQL_CONFIG, SCHEMA_NAME, SOURCE_UNSTRUCTURED_TABLE,
    ETL_FUNCTION_NAME, DM_FUNCTION_NAME, DATASET_SIZE, START_DATE, END_DATE,
    MYSQL_STG_TABLE, MYSQL_PROCEDURE_NAME
)
from get_dataset import get_dataset
from load_data_to_db import load_data_to_db
from fill_structured_table import fill_structured_table
from fill_dm_table import fill_dm_table
from mysql_transfer import transfer_to_mysql_staging, load_mysql_dm_table


def etl(include_mysql: bool = False):
    print("="*60)
    print("ЗАПУСК ETL ПРОЦЕССА")
    print("="*60)

    print("\n[1/5] ГЕНЕРАЦИЯ СИНТЕТИЧЕСКИХ ДАННЫХ")
    print("-"*60)
    try:
        df = get_dataset(size=DATASET_SIZE, start_date=START_DATE, end_date=END_DATE)
        print(f"✓ Данные успешно сгенерированы: {len(df)} записей")
    except Exception as e:
        print(f"✗ Ошибка при генерации данных: {e}")
        return False

    print("\n[2/5] ЗАГРУЗКА В НЕСТРУКТУРИРОВАННУЮ ТАБЛИЦУ")
    print("-"*60)
    try:
        success = load_data_to_db(
            df=df,
            db_config=DB_CONFIG,
            schema=SCHEMA_NAME,
            table=SOURCE_UNSTRUCTURED_TABLE
        )
        if not success:
            print("✗ Ошибка при загрузке данных в БД")
            return False
        print(f"✓ Данные загружены в {SCHEMA_NAME}.{SOURCE_UNSTRUCTURED_TABLE}")
    except Exception as e:
        print(f"✗ Ошибка при загрузке данных: {e}")
        return False

    print("\n[3/5] ТРАНСФОРМАЦИЯ И ЗАГРУЗКА В СТРУКТУРИРОВАННУЮ ТАБЛИЦУ")
    print("-"*60)
    try:
        success = fill_structured_table(
            db_config=DB_CONFIG,
            schema=SCHEMA_NAME,
            function_name=ETL_FUNCTION_NAME,
            start_date=START_DATE,
            end_date=END_DATE
        )
        if not success:
            print("✗ Ошибка при трансформации данных")
            return False
        print(f"✓ Данные трансформированы и загружены")
    except Exception as e:
        print(f"✗ Ошибка при трансформации данных: {e}")
        return False

    print("\n[4/5] ЗАГРУЗКА В DATA MART (POSTGRESQL)")
    print("-"*60)
    try:
        success = fill_dm_table(
            db_config=DB_CONFIG,
            schema=SCHEMA_NAME,
            function_name=DM_FUNCTION_NAME,
            start_date=START_DATE,
            end_date=END_DATE
        )
        if not success:
            print("✗ Ошибка при загрузке Data Mart")
            return False
        print(f"✓ Data Mart загружен")
    except Exception as e:
        print(f"✗ Ошибка при загрузке Data Mart: {e}")
        return False

    if include_mysql:
        print("\n[5/5] ПЕРЕКЛАДКА ДАННЫХ В MYSQL")
        print("-"*60)
        try:
            success1 = transfer_to_mysql_staging(
                pg_config=DB_CONFIG,
                mysql_config=MYSQL_CONFIG,
                pg_schema=SCHEMA_NAME,
                view_name='v_dm_task',
                mysql_table=MYSQL_STG_TABLE,
                start_date=START_DATE,
                end_date=END_DATE
            )
            
            if not success1:
                print("✗ Ошибка при переносе в MySQL staging")
                return False
            
     
            success2 = load_mysql_dm_table(
                mysql_config=MYSQL_CONFIG,
                procedure_name=MYSQL_PROCEDURE_NAME,
                start_date=START_DATE,
                end_date=END_DATE
            )
            
            if not success2:
                print("✗ Ошибка при загрузке MySQL Data Mart")
                return False
                
            print(f"✓ Данные успешно перенесены в MySQL")
        except Exception as e:
            print(f"✗ Ошибка при работе с MySQL: {e}")
            print("Примечание: Убедитесь, что MySQL запущен и настроен")
    else:
        print("\n[5/5] ПЕРЕКЛАДКА В MYSQL ПРОПУЩЕНА")
        print("-"*60)
        print("Используйте etl(include_mysql=True) для включения MySQL")
    
    print("\n" + "="*60)
    print("ETL ПРОЦЕСС ЗАВЕРШЕН УСПЕШНО")
    print("="*60)
    
    return True


if __name__ == "__main__":
    etl(include_mysql=False)  
