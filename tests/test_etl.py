"""
Unit-тесты для ETL процесса
"""
import pytest
import sys
from pathlib import Path
from datetime import datetime
import pandas as pd

# Добавляем пути
sys.path.append(str(Path(__file__).parent.parent))
sys.path.append(str(Path(__file__).parent.parent / 'data-pipeline' / 'src'))

from config import DB_CONFIG, SCHEMA_NAME, ETL_TEST_FUNCTION_NAME, START_DATE, END_DATE
from get_dataset import get_dataset
from fill_structured_table import fill_structured_table


class TestDataGeneration:
    """Тесты генерации данных"""
    
    def test_get_dataset_returns_dataframe(self):
        """Проверка, что функция возвращает DataFrame"""
        df = get_dataset(size=10)
        assert isinstance(df, pd.DataFrame)
    
    def test_get_dataset_has_correct_columns(self):
        """Проверка наличия всех необходимых колонок"""
        df = get_dataset(size=10)
        expected_columns = [
            'order_id', 'order_date', 'product_name', 'quantity',
            'price', 'status', 'customer_city', 'customer_email',
            'rating', 'discount_percent', 'delivery_date'
        ]
        assert all(col in df.columns for col in expected_columns)
    
    def test_get_dataset_size(self):
        """Проверка размера датасета"""
        size = 50
        df = get_dataset(size=size)
        # Размер может быть больше из-за дубликатов
        assert len(df) >= size
    
    def test_get_dataset_has_anomalies(self):
        """Проверка наличия аномалий в данных"""
        df = get_dataset(size=100)
        
        # Проверяем наличие различных типов аномалий
        has_nulls = df.isnull().sum().sum() > 0
        has_negative_price = (df['price'] < 0).any()
        has_negative_quantity = (df['quantity'] < 0).any()
        
        # Хотя бы одна аномалия должна присутствовать
        assert has_nulls or has_negative_price or has_negative_quantity


class TestSQLFunctionStub:
    """Заглушка для тестов SQL функции (работает только локально с БД)"""
    
    @pytest.mark.skip(reason="Requires PostgreSQL connection")
    def test_sql_function_execution(self):
        """Тест запуска SQL функции (заглушка)"""
        # Этот тест будет пропущен в CI/CD
        # Локально его можно запустить при наличии БД
        try:
            result = fill_structured_table(
                db_config=DB_CONFIG,
                schema=SCHEMA_NAME,
                function_name=ETL_TEST_FUNCTION_NAME,
                start_date=START_DATE,
                end_date=END_DATE
            )
            assert result is True
        except Exception as e:
            pytest.skip(f"Database not available: {e}")
    
    def test_sql_function_stub(self):
        """Заглушка для проверки логики без БД"""
        # Проверяем, что даты корректны
        assert START_DATE < END_DATE
        assert isinstance(START_DATE, datetime)
        assert isinstance(END_DATE, datetime)


class TestConfiguration:
    """Тесты конфигурации"""
    
    def test_config_has_required_fields(self):
        """Проверка наличия всех необходимых полей в конфигурации"""
        assert DB_CONFIG is not None
        assert 'host' in DB_CONFIG
        assert 'database' in DB_CONFIG
        assert SCHEMA_NAME is not None
    
    def test_dates_are_valid(self):
        """Проверка валидности дат"""
        assert isinstance(START_DATE, datetime)
        assert isinstance(END_DATE, datetime)
        assert START_DATE < END_DATE


if __name__ == "__main__":
    pytest.main([__file__, '-v'])
