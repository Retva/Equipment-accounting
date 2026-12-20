# Учёт оборудования

Мобильное приложение для инвентаризации техники  
(ПП 02.01 / ПМ.02, группа **П-4-23**, Костин Евгений Сергеевич).

## Показать преподавателю на телефоне

1. Соберите APK: `flutter build apk --release`
2. Установите файл `build/app/outputs/flutter-apk/app-release.apk` на Android
3. Подробно: [КАК_УСТАНОВИТЬ_НА_ТЕЛЕФОН.md](КАК_УСТАНОВИТЬ_НА_ТЕЛЕФОН.md)

На телефоне приложение работает **автономно**: данные сохраняются локально, интернет не обязателен.

## Функции

1. Список оборудования  
2. Добавление  
3. Редактирование  
4. Поиск (название / инв. № / штрихкод)  
5. Закрепление за сотрудником  
6. Местоположение: корпус / кабинет / склад  
7. Перемещение  
8. Неисправности и ремонты  
9. Инвентаризация  
10. История операций  
11. Отчёты  
12. Статистика по состоянию  

## Архитектура (для защиты ПМ.02)

```
Flutter UI → InventoryStore → (локально SharedPreferences | REST API) → FastAPI → PostgreSQL
```

Документация по компетенциям: папка [`docs/`](docs/).

## Запуск на ПК (опционально, с PostgreSQL)

```bash
docker compose up -d
cd backend
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
cd ..
flutter run -d chrome
```

PostgreSQL: порт **5433**. Swagger: http://127.0.0.1:8000/docs

## Тесты

```bash
flutter analyze
flutter test
cd backend && python -m pytest -q
```
