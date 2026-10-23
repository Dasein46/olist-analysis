-- копии исходных таблиц из public.
CREATE SCHEMA IF NOT EXISTS raw;

-- подготовленные данные для загрузки в DWH.
CREATE SCHEMA IF NOT EXISTS staging;

-- аналитические витрины для отчётности.
CREATE SCHEMA IF NOT EXISTS mart;

-- таблицы измерений и фактов.
CREATE SCHEMA IF NOT EXISTS dwh;