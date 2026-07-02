--Заполнения тестовыми данными (генерация 3 лет):
insert into dwh.dim_date (
	full_date, year, quarter, month, month_name, 
	week, day_of_week, day_name, is_weekend
)
select 
	d::DATE, 
	extract(year from d),
	extract(quarter from d),
	extract(month from d),
	to_char(d, 'Month'),
	extract(week from d),
	extract(dow from d),
	to_char(d, 'Day'),
	extract(dow from d) in (0,6)
from generate_series('2022-01-01'::DATE, '2024-12-31'::DATE, '1 day') as d;

--Заполнения dim_customers:
insert into dwh.dim_customers (customer_name, city, country, segment) values
('Anna Muller',		'Vienna',		'Austria',			'Consumer'),
('John Smith', 		'London',		'UK',				'Corporate'),
('Maria Garcia',	'Madrid',		'Spain',			'Consumer'),
('Ivan Petrov', 	'Prague', 		'Czech Republic',	'Home Office'),
('Sophie Dubois', 	'Paris', 		'France', 			'Corporate'),
('Luca Rossi', 		'Rome', 		'Italy', 			'Consumer'),
('Emma Jensen', 	'Copenhagen', 	'Denmark', 			'Home office'),
('Carlos Lima', 	'Lisbon', 		'Portugal', 		'Corporate'),
('Olga Novak', 		'Warsaw', 		'Poland', 			'Consumer'),
('Thomas Weber', 	'Berlin', 		'Germany', 			'Corporate');	

--Заполнение dim_products
insert into dwh.dim_products (product_name, category, sub_category, brand) values 
('Wireless Mouse Pro', 		'Electronics', 		'Accessories', 		'Logitech'),
('Mechanical Keyboard', 	'Electronics', 		'Accessories', 		'Keychron'),
('USB-C Hub 7 in 1', 		'Electronics', 		'Accessories', 		'Anker'),
('27" 4K Monitor', 			'Electronics', 		'Displays', 		'LG'),
('Noise Cancelling Headset','Electronics', 		'Audio', 			'Sony'),
('Office CHair Ergonomic', 	'Furniture', 		'Seating', 			'Herman Miller'),
('Standing Desk ', 			'Furniture', 		'Desks', 			'IKEA'),
('Desk Lamp LED',	 		'Furniture', 		'Lighting', 		'Xiaomi'),
('Notebook A5 Pack', 		'Office Supplies', 	'Stationery', 		'Moleskine'),
('Wireless Charger Pad', 	'Electronics', 		'Accessories', 		'Belkin');

--Генерация случайных продаж на основе данных dim-таблиц(500 строк):
truncate table dwh.fact_sales;

with d as (
	select array_agg(date_id) as arr from dwh.dim_date
),
c as (
	select array_agg(customer_id) as arr from dwh.dim_customers 
),
p as (
	select array_agg(product_id) as arr from dwh.dim_products 
), 
base as(
	select 
		gs, 
		(random() * 5 + 1)::int as qty,
		(random() * 200 + 20)::numeric(10,2) as price, 
		round((random() * 0.3)::numeric, 2) as disc
	from generate_series(1,500) as gs
)
insert into dwh.fact_sales (date_id, customer_id, product_id, quantity, unit_price, discount, revenue, profit)
select 
	d.arr[1 + floor(random() * array_length(d.arr,1))::int],
	c.arr[1 + floor(random() * array_length(c.arr,1))::int],
	p.arr[1 + floor(random() * array_length(p.arr,1))::int],
	base.qty, 
	base.price, 
	base.disc, 
	round((base.qty * base.price * (1 - base.disc))::numeric, 2),
	round((base.qty * base.price * (1 - base.disc) * 0.3)::numeric, 2)
from base 
cross join d 
cross join c 
cross join p;