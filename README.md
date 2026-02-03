## Мои задачи — ToDo List iOS Application


Мои задачи — iOS-приложение для управления списком задач (ToDo List), реализованное на Swift + SwiftUI с использованием архитектуры VIPER, CoreData, многопоточности (GCD) и юнит-тестов.

## Возможности:
- Список задач с названием, описанием, датой создания и статусом выполнения
- Добавление новой задачи (с возможностью выбрать дату и время выполнения)
- Редактирование задачи (название, описание, статус)
- Удаление задач
- Отметка задачи как выполненной / невыполненной
- Поиск по задачам
- Сортировка: по дате создания (новые/старые сверху), по сроку выполнения
- Фильтр «только невыполненные»
- Поделиться задачей (текст в буфер / мессенджеры)
- Счетчик задач в футере
- Асинхронная загрузка и сохранение (данные не теряются при перезапуске)

## Скриншоты
![Главный экран](screenshots/main-screen.png)  
<img src="screenshots/main-screen.png" width="400" alt="Главный экран">

![Добавление новой задачи](screenshots/add-task.png)  
<img src="screenshots/add-task.png" width="400" alt="Добавление новой задачи">

![Контекстное меню](screenshots/context-menu.png)  
<img src="screenshots/context-menu.png" width="400" alt="Контекстное меню">

![Меню сортировки и фильтра](screenshots/sort-filter-menu.png)  
<img src="screenshots/sort-filter-menu.png" width="400" alt="Меню сортировки и фильтра">

![Поиск — нет задач](screenshots/search-empty.png)  
<img src="screenshots/search-empty.png" width="400" alt="Поиск — нет задач">

![Поиск — найденные задачи](screenshots/search-done.png)  
<img src="screenshots/search-done.png" width="400" alt="Поиск — done">

![Редактирование задачи](screenshots/edit-task.png)  
<img src="screenshots/edit-task.png" width="400" alt="Редактирование задачи">

## Технологии

- Swift 5+
- SwiftUI
- Core Data
- Combine (@Published, ObservableObject)
- GCD (асинхронные операции)
- URLSession + JSONDecoder
- Unit-тесты (XCTest)

## Архитектура

VIPER-подход:

- **View** — SwiftUI экраны и компоненты
- **Interactor** — бизнес-логика и работа с данными
- **Presenter** — управление состоянием и UI-логикой
- **Entity** — модели данных
- **Router** — навигация (заготовлен)

## Работа с API

При первом запуске приложение загружает список задач из:
```
https://dummyjson.com/todos
```
Данные:
- преобразуются в доменную модель ToDoItem,
- сохраняются в CoreData,
- при следующих запусках загружаются только из локального хранилища.

## Установка

1. Склонируй репозиторий:
   ```bash
   git clone https://github.com/helloGalina/TodoApp.git
   ```
2. Открой в Xcode: TodoApp.xcodeproj
3. Выбери симулятор (iPhone 16/17 Pro или любой другой)
4. Запусти: Cmd + R 

## Тесты
Проект содержит юнит-тесты для основных операций с задачами (создание, обновление, удаление, поиск).
Тесты используют in-memory хранилище Core Data — полностью изолированы.
Запуск тестов: Cmd + U
