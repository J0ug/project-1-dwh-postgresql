# Проект 1: мини-DWH на PostgreSQL

## Описание
Аналитическое хранилище данных построенное на PostgreSQL 
по методологии Kimball (Star Schema).

## Архитектура
fact_sales → dim_customers (SCD Type 2)
           → dim_products
           → dim_date

## Стек
- PostgreSQL 14
- DBeaver
- Docker

## Что реализовано
- Star Schema: 1 факт-таблица + 3 dimension-таблицы
- SCD Type 2 для dim_customers
- 10 аналитических запросов (window functions, CTE, агрегации)

## Запросы
| # | Описание | Техники |
|---|---|---|
| 1 | Топ-5 клиентов по выручке | GROUP BY, SUM |
| 2 | Топ-3 товара по категориям | RANK(), PARTITION BY |
| 3 | Нарастающий итог по месяцам | SUM() OVER |
| 4 | Рост выручки MoM | LAG(), NULLIF |
| 5 | Средний чек по сегментам | AVG(), GROUP BY |
| 6 | Доля категории в выручке | SUM() OVER () |
| 7 | Продажи будни vs выходные | GROUP BY is_weekend |
| 8 | Клиенты с одной покупкой | HAVING COUNT(*) = 1 |
| 9 | Скользящее среднее за 7 дней | AVG() OVER (ROWS BETWEEN) |
| 10 | Квартильная сегментация клиентов | NTILE(4) |
