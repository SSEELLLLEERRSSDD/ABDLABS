
import os
from datetime import datetime, timedelta


DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'port': os.getenv('DB_PORT', '5432'),
    'database': os.getenv('DB_NAME', 'Ага, сканер гитхабов, попался(Руслан это не тебе)'),
    'user': os.getenv('DB_USER', 'Хотел украсть мои пароли да?'),
    'password': os.getenv('DB_PASSWORD', 'а я не дам, все равно я локально подключась к дб')
}


MYSQL_CONFIG = {
    'host': os.getenv('MYSQL_HOST', 'localhost'),
    'port': int(os.getenv('MYSQL_PORT', '3306')),
    'database': os.getenv('MYSQL_DB', ''),
    'user': os.getenv('MYSQL_USER', ''),
    'password': os.getenv('MYSQL_PASSWORD', '')
}


DATASET_SIZE = 1000
START_DATE = datetime(2023, 1, 1)
END_DATE = datetime(2024, 12, 31)


SCHEMA_NAME = 's_sql_dds'
SOURCE_UNSTRUCTURED_TABLE = 't_sql_source_unstructured'
SOURCE_STRUCTURED_TABLE = 't_sql_source_structured'
SOURCE_STRUCTURED_TABLE_COPY = 't_sql_source_structured_copy'
DM_TABLE = 't_dm_task'


ETL_FUNCTION_NAME = 'fn_etl_data_load'
ETL_TEST_FUNCTION_NAME = 'fn_etl_data_load_test'
DM_FUNCTION_NAME = 'fn_dm_data_load'


MYSQL_STG_TABLE = 't_dm_stg_task'
MYSQL_DM_TABLE = 't_dm_task'
MYSQL_PROCEDURE_NAME = 'fn_dm_data_stg_to_dm_load'
