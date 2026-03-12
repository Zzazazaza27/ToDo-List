# ToDo List (iOS)

ToDo List — учебное iOS-приложение списка задач.

## Возможности

- Загрузка первоначального списка задач при первом запуске из API:
  - `https://dummyjson.com/todos`
- Хранение данных в **CoreData** (данные восстанавливаются при последующих запусках)
- CRUD:
  - создание
  - редактирование
  - удаление
- Поиск по задачам
- Отметка задачи как выполненной/не выполненной
- UI в тёмной теме (с кастомными ячейками и нижней панелью)

## Архитектура

Проект построен на **VIPER**:

- **View** — `UIViewController` + UIKit UI
- **Interactor** — бизнес-логика, работа с хранилищем/сетью
- **Presenter** — связывает View и Interactor
- **Entity** — модели
- **Router** — сборка модуля и навигация

Модули:

- `TodoList` — список задач
- `TodoDetail` — детальная страница задачи
- `TodoEdit` — создание/редактирование

## Потоки / Производительность

Все операции с данными (загрузка/создание/редактирование/удаление/поиск) выполняются в фоне (GCD/OperationQueue), чтобы UI оставался отзывчивым.

## Хранилище

- CoreData сущность: `TodoEntity`
  - `id: Int64`
  - `title: String`
  - `todoDescription: String?`
  - `createdAt: Date`
  - `completed: Bool`

CoreData-стек находится в `ToDo/Persistence.swift`.

## Сеть

Клиент загрузки dummyjson: `ToDo/Infrastructure/DummyJSONClient.swift`.

## Запуск проекта

Требования:

- Xcode
- iOS Simulator / устройство

Шаги:

1. Открой `ToDo/ToDo.xcodeproj`
2. Выбери схему `ToDo`
3. Запусти (`Cmd + R`)

## Тесты

Unit tests находятся в `ToDo/ToDoTests`.

Запуск:

- В Xcode: `Product` -> `Test` (`Cmd + U`)

## Примечания

- При первом запуске приложение пытается загрузить задачи из `https://dummyjson.com/todos`.
- Если данные уже сохранены в CoreData, повторная загрузка не выполняется.
