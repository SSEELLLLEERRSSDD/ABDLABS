# Используем официальный Python образ
FROM python:3.11-slim

# Устанавливаем рабочую директорию
WORKDIR /app

# Устанавливаем системные зависимости
RUN apt-get update && apt-get install -y \
    gcc \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Копируем файл зависимостей
COPY requirements.txt .

# Устанавливаем Python зависимости
RUN pip install --no-cache-dir -r requirements.txt

# Копируем весь проект
COPY . .

# Создаем переменные окружения по умолчанию
ENV DB_HOST=localhost
ENV DB_PORT=5432
ENV DB_NAME=etl_database
ENV DB_USER=postgres
ENV DB_PASSWORD=postgres

# Запускаем тесты при сборке (опционально)
RUN pytest tests/ -v || true

# Команда по умолчанию
CMD ["python", "main.py"]
