"""
Главный файл для запуска ETL процесса
"""
import sys
from pathlib import Path

# Добавляем путь к модулям
sys.path.append(str(Path(__file__).parent / 'data-pipeline' / 'src'))

from etl import etl


def main():
    """
    Точка входа в приложение
    """
    print("Запуск ETL приложения...")
    
    try:
        success = etl()
        if success:
            print("\nПриложение завершено успешно")
            sys.exit(0)
        else:
            print("\nПриложение завершено с ошибками")
            sys.exit(1)
    except KeyboardInterrupt:
        print("\n\nПриложение прервано пользователем")
        sys.exit(130)
    except Exception as e:
        print(f"\nНепредвиденная ошибка: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
