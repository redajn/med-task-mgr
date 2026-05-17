# Med Task Manager API

REST API для трекера задач медицинского персонала.

## Stack

* Ruby 3.4+
* Rails API
* PostgreSQL 16


# Запуск

```bash
docker compose up
```

# Архитектурные заметки

Для рекуррентных задач используется модель Recurrence которая хранит правила повторов
Для девиантных задач - Occurrence. Создаётся при изменении времени на конкретное число и при смене статуса.

Для работы с задачами(Task) сделан базовый CRUD
* Список задач для пользователя
* Инфо о задаче в конкретный день(на текущем этапе может отличаться время и статус)
* Задачу можно создать как разовую, так и с рекурентным правилом:
  * daily - с выбором интервала
  * monthly - выбор даты раз в месяц
  * specific_dates - выбор нескольких дат
  * odd_even - четные или не четные дни
* Апдейт задачи:
  * Апдейт описания задачи или общего времени дня
  * Апдейт времени и статуса в конкретный день
  * Обновление правила повторов
* Удаление задачи
* Привязка и отвязка тега, если тег будет отсутствовать, то он будет создан

Для работы с тегами отдельный CRUD
* Список тегов юзера
* Создать тег
* Обновить тег
* Удалить тег

Теги имеют свойство system - такие теги не подлежат изменению и удалению.

В БД по умолчанию создаются базовые system теги - ["отчетность", "операции", "звонок"]

# API

## Создать задачу

```bash
curl -X POST http://localhost:3000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "title": "Daily patient обход",
    "description": "Morning rounds",
    "date": "2026-05-17",
    "start_time": "08:00",
    "end_time": "09:00",
    "recurrence": {
      "type": "daily",
      "config": {
        "interval": 1
      }
    }
  }'
```

---

## Список задач

```bash
curl -X GET \
"http://localhost:3000/api/v1/tasks?user_id=1&from=2026-05-01&to=2026-05-31"
```
## Фильтр по статусам
```bash
curl \
"http://localhost:3000/api/v1/tasks?user_id=1&from=2026-05-01&to=2026-05-07&statuses[]=done"
```
---

## Просмотр задачи

```bash
curl -X GET \
"http://localhost:3000/api/v1/tasks/1?date=2026-05-17"
```

---

## Обновить задачу

```bash
curl -X PATCH http://localhost:3000/api/v1/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Updated task"
  }'
```

---

## Обновить задачу на конкретный день
### Обновить статус

```bash
curl -X PATCH http://localhost:3000/api/v1/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{
    "date": "2026-05-17",
    "status": "done"
  }'
```
### Обновить время
```bash
curl -X PATCH http://localhost:3000/api/v1/tasks/1 \
-H"Content-Type: application/json" \
-d'{
    "date": "2026-05-15",
    "start_time": "12:00",
    "end_time": "14:00"
  }'
```

### Обновить правило повтора задачи

```bash
curl -X PATCH http://localhost:3000/api/v1/tasks/1 \
-H"Content-Type: application/json" \
-d'{
    "recurrence": {
      "type": "daily",
      "config": {
        "interval": 2
      }
    }
  }'
```
---

## Удалить задачу

```bash
curl -X DELETE \
"http://localhost:3000/api/v1/tasks/1"
```


---

# Tags

## Список тегов

```bash
curl -X GET \
"http://localhost:3000/api/v1/tags?user_id=1"
```

---

## Создать тег

```bash
curl -X POST http://localhost:3000/api/v1/tags \
  -H "Content-Type: application/json" \
  -d '{
    "name": "urgent",
    "user_id": 1
  }'
```

---

## Обновить тег

```bash
curl -X PATCH http://localhost:3000/api/v1/tags/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "high-priority"
  }'
```

---

## Удалить тег

```bash
curl -X DELETE \
"http://localhost:3000/api/v1/tags/1"
```

---

## Добавить тег к задаче

```bash
curl -X POST http://localhost:3000/api/v1/tasks/1/attach_tag \
  -H "Content-Type: application/json" \
  -d '{
    "tag_name": "urgent"
  }'
```

---

## Отвязать тег от задачи

```bash
curl -X DELETE http://localhost:3000/api/v1/tasks/1/detach_tag \
  -H "Content-Type: application/json" \
  -d '{
    "tag_id": 1
  }'
```

---
