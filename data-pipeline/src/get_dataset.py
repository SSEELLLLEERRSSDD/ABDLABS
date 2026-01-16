
import random
import pandas as pd
from datetime import datetime, timedelta
from typing import List, Dict, Any


def get_dataset(size: int = 1000, start_date: datetime = None, end_date: datetime = None) -> pd.DataFrame:

    if start_date is None:
        start_date = datetime(2023, 1, 1)
    if end_date is None:
        end_date = datetime(2024, 12, 31)
    
    data = []
    

    products = ['Laptop', 'Phone', 'Tablet', 'Monitor', 'Keyboard', 'Mouse', 'Headphones', 'Camera']
    statuses = ['Pending', 'Shipped', 'Delivered', 'Cancelled', 'Returned']
    cities = ['Moscow', 'Saint Petersburg', 'Novosibirsk', 'Yekaterinburg', 'Kazan']
    

    anomalies = {
        'null_values': True,
        'wrong_types': True,
        'duplicates': True,
        'negative_values': True,
        'future_dates': True,
        'invalid_formats': True,
        'outliers': True
    }
    
    for i in range(size):
        
        order_id = i + 1
        
        
        days_diff = (end_date - start_date).days
        random_days = random.randint(0, days_diff)
        order_date = start_date + timedelta(days=random_days)
        
        
        if anomalies['future_dates'] and random.random() < 0.05:
            order_date = datetime.now() + timedelta(days=random.randint(1, 365))
        
        product_name = random.choice(products)
        
        
        quantity = random.randint(1, 10)
        if anomalies['negative_values'] and random.random() < 0.05:
            quantity = -random.randint(1, 10)
        
        
        price = round(random.uniform(100, 5000), 2)
        if anomalies['outliers'] and random.random() < 0.03:
            price = round(random.uniform(50000, 100000), 2)
        if anomalies['negative_values'] and random.random() < 0.05:
            price = -round(random.uniform(100, 5000), 2)
        
        status = random.choice(statuses)
        customer_city = random.choice(cities)
        
        
        email = f"customer{order_id}@example.com"
        if anomalies['invalid_formats'] and random.random() < 0.08:
            
            email = random.choice([
                f"customer{order_id}",
                f"customer{order_id}@",
                f"@example.com",
                "invalid_email",
                ""
            ])
        
        
        rating = random.randint(1, 5)
        if anomalies['wrong_types'] and random.random() < 0.05:
            rating = None
        
        
        discount_percent = round(random.uniform(0, 30), 1)
        
        
        delivery_date = order_date + timedelta(days=random.randint(1, 14))
        
        record = {
            'order_id': order_id,
            'order_date': order_date.strftime('%Y-%m-%d'),
            'product_name': product_name,
            'quantity': quantity,
            'price': price,
            'status': status,
            'customer_city': customer_city,
            'customer_email': email,
            'rating': rating,
            'discount_percent': discount_percent,
            'delivery_date': delivery_date.strftime('%Y-%m-%d')
        }
        
        
        if anomalies['null_values'] and random.random() < 0.1:
            null_field = random.choice(['product_name', 'customer_city', 'customer_email', 'delivery_date'])
            record[null_field] = None
        
        data.append(record)
    
    df = pd.DataFrame(data)
    
    
    if anomalies['duplicates']:
        duplicate_indices = random.sample(range(len(df)), min(50, len(df) // 20))
        duplicates = df.iloc[duplicate_indices].copy()
        df = pd.concat([df, duplicates], ignore_index=True)
    
    
    df = df.sample(frac=1).reset_index(drop=True)
    
    print(f"Сгенерировано {len(df)} записей с аномалиями")
    print(f"Примеры аномалий:")
    print(f"  - NULL значения: {df.isnull().sum().sum()}")
    print(f"  - Отрицательные цены: {(df['price'] < 0).sum()}")
    print(f"  - Отрицательные количества: {(df['quantity'] < 0).sum()}")
    
    return df


if __name__ == "__main__":
    df = get_dataset(100)
    print("\nПервые 5 записей:")
    print(df.head())
    print("\nИнформация о данных:")
    print(df.info())
