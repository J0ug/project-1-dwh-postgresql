create schema if not exists dwh;

--Таблица дат:
create table dwh.dim_date (
	date_id 		SERIAL primary key, 
	full_date 		date not null unique, 
	year 			int, 
	quarter 		int, 
	month 			int, 
	month_name  	varchar(20), 
	week 			int, 
	day_of_week 	int, 
	day_name 		varchar(20), 
	is_weekend 		boolean
);

--Таблица клиентов:
create table dwh.dim_customers (
	customer_id 	serial primary key, 
	customer_name 	varchar(100), 
	city 			varchar(100),
	country 		varchar(100),
	segment 		varchar(50),
	valid_from 		date not null default current_date,
	valid_to 		date,
	is_current 		boolean default true
);

--Таблица продуктов:
create table dwh.dim_products (
	product_id		serial primary key, 
	product_name 	varchar(200), 
	category 		varchar(100),
	sub_category 	varchar(100),
	brand 			varchar(100)
);

--Табица фактов:
create table dwh.fact_sales (
	sale_id  		serial primary key, 
	date_id 		int references dwh.dim_date(date_id),
	customer_id 	int references dwh.dim_customers(customer_id),
	product_id 		int references dwh.dim_products(product_id),
	quantity 		int, 
	unit_price  	numeric(10,2),
	discount  		numeric(4,2), 
	revenue  		numeric(10,2), -- quantity * unit_price * (1-discount)
	profit 			numeric(10,2)	
	
);