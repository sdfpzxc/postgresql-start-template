# Автоматический перенос данных в первую нормальную форму

На занятии мы приводили заказы к 1НФ автоматическим скриптом: разбивали список позиций через **string_to_table**, извлекали поля через **split_part** и переносили результат командой **INSERT INTO ... SELECT**. Дома примените тот же приём к поступлениям товаров. Ориентир основной части — 20–25 минут.

---

### Подготовка
Откройте приложенный `hw06_start.sql` в Query Tool своей учебной базы и выполните подготовку один раз. Появятся схема `hw06`, три исходные строки `raw_deliveries` и пустая `delivery_lines_1nf`. При новом подключении выполните `SET search_path TO hw06`. Сохраняйте своё решение в `hw06.sql`.

Одна строка `raw_deliveries` описывает поступление от одного поставщика. В `items` перечислены позиции через точку с запятой. Каждая позиция имеет формат «номер товара | название | количество | цена за единицу». В пределах одного поступления товар встречается одной позицией. Цены одного товара в разных поступлениях могут различаться.

Целевая таблица уже подготовлена. Одна её строка описывает один товар в одном поступлении. Первичный ключ — сочетание **delivery_id** и **product_id**. Количество имеет тип integer, цена — numeric(10, 2).

### Что выполнить
1. Получите исходные строки и проверьте смысл разделителей «;» и «|».
2. Напишите один `INSERT INTO ... SELECT`, который переносит все позиции из `raw_deliveries` в `delivery_lines_1nf`. Данные поступления и поставщика берите из исходной строки. Поля товара извлекайте из каждой отдельной позиции. Приведите номер товара и количество к `integer`, цену — к `numeric(10, 2)`.
3. Получите результат с `delivery_id`, `product_id`, `product_title`, `quantity` и `unit_price`. Отсортируйте по `delivery_id`, затем `product_id`.
4. Отдельной выборкой получите все поступления товара `201`. Сверьте количества и две разные цены.
5. В комментариях к SQL ответьте: что описывает одна целевая строка; почему ключ состоит из двух полей; какое действие в скрипте разворачивает список позиций.

*Ручные `VALUES` с пятью готовыми позициями не выполняют условие автоматического переноса. Используйте исходное поле `items`. Повторный перенос в заполненную целевую таблицу будет отклонён первичным ключом; для основного результата достаточно одного успешного запуска.*

### Опора на пример с занятия
Для начала можно отдельно посмотреть, как список превращается в строки:
```sql
SELECT r.delivery_id, p.item FROM raw_deliveries AS r CROSS JOIN LATERAL string_to_table(r.items, ';') AS p(item);
```

## Код решения (файл `hw06.sql`)
```sql
-- ДЗ к паре 6. Подготовка выполняется один раз в учебной базе.
-- При повторном подключении выполните только SET search_path.
CREATE SCHEMA hw06;
SET search_path TO hw06;

CREATE TABLE raw_deliveries (
    delivery_id integer PRIMARY KEY,
    delivery_date date NOT NULL,
    supplier_id integer NOT NULL,
    supplier_name text NOT NULL,
    supplier_phone text,
    items text NOT NULL
);

CREATE TABLE delivery_lines_1nf (
    delivery_id integer NOT NULL,
    delivery_date date NOT NULL,
    supplier_id integer NOT NULL,
    supplier_name text NOT NULL,
    supplier_phone text,
    product_id integer NOT NULL,
    product_title text NOT NULL,
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10, 2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (delivery_id, product_id)
);

-- Формат позиции: product_id|product_title|quantity|unit_price
-- Разделитель позиций: ;
-- Имена и контакты вымышлены.
INSERT INTO raw_deliveries
    (delivery_id, delivery_date, supplier_id,
     supplier_name, supplier_phone, items)
VALUES
    (5001, '2026-11-16', 1, 'Север', '70000000001',
     '201|Тетрадь|10|45.50;202|Ручка|20|30.00'),
    (5002, '2026-11-17', 2, 'Вектор', '70000000002',
     '201|Тетрадь|5|44.00;203|Папка|8|120.00'),
    (5003, '2026-11-18', 1, 'Север', '70000000001',
     '202|Ручка|12|29.50');

SELECT * FROM raw_deliveries ORDER BY delivery_id;
SELECT * FROM delivery_lines_1nf;

INSERT INTO delivery_lines_1nf (
    delivery_id, delivery_date, supplier_id, supplier_name, supplier_phone, 
    product_id, product_title, quantity, unit_price
)
SELECT
    r.delivery_id,
    r.delivery_date,
    r.supplier_id,
    r.supplier_name,
    r.supplier_phone,
    split_part(p.item, '|', 1)::integer AS product_id,
    trim(split_part(p.item, '|', 2)) AS product_title,
    split_part(p.item, '|', 3)::integer AS quantity,
    split_part(p.item, '|', 4)::numeric(10, 2) AS unit_price
FROM raw_deliveries AS r
CROSS JOIN LATERAL string_to_table(r.items, ';') AS p(item);

SELECT delivery_id, product_id, product_title, quantity, unit_price
FROM delivery_lines_1nf
ORDER BY delivery_id, product_id;

SELECT *
FROM delivery_lines_1nf
WHERE product_id = 201;

-- Одна целевая строка описывает один товар в рамках одного конкретного поступления
-- Ключ состоит из двух полей (delivery_id, product_id), тк один и тот же товар может встречаться в разных поступлениях, и нам нужно однозначно идентифицировать позицию именно внутри конкретной поставки
-- Список позиций разворачивает функция string_to_table вместе с CROSS JOIN LATERAL
```
### Ответы на вопросы:

- Одна целевая строка описывает один товар в рамках одного конкретного поступления
- Ключ состоит из двух полей (delivery_id, product_id), тк один и тот же товар может встречаться в разных поступлениях, и нам нужно однозначно идентифицировать позицию именно внутри конкретной поставки
- Список позиций разворачивает функция string_to_table вместе с CROSS JOIN LATERAL

### Скриншоты:
<img width="727" height="249" alt="image" src="https://github.com/user-attachments/assets/63f7327f-bbd3-42f1-8a9f-a41bf60f3a32" />
