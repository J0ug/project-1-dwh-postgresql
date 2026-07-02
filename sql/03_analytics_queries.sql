select
	dc.customer_name,
	sum(f.revenue) as all_revenue
from dwh.fact_sales f
join dwh.dim_customers dc on f.customer_id = dc.customer_id 
group by dc.customer_name
order by sum(f.revenue) desc 
limit 5;

--Топ 3 товара по выручке в каждой категории
select product_name, rank 
from 
(select 
	product_name,
	rank() over (partition by category order by all_revenue desc) as rank
from 
(select 
	dp.product_name, 
	dp.category,
	sum(t.revenue) as all_revenue
from dwh.fact_sales t 
join dwh.dim_products dp on t.product_id = dp.product_id 
group by dp.category, dp.product_name) as t) as p
where rank<=3;

--Выручка по месяцам с нарастающим итогом
select 
	year, 
	month, 
	monthly_revenue, 
	sum(monthly_revenue) over (order by year, month) as cumulative_revenue
from (
	select 
		dd.year, 
		dd.month, 
		sum(t.revenue) as monthly_revenue
	from dwh.fact_sales t 
	join dwh.dim_date dd  on t.date_id  = dd.date_id 
	group by dd.year, dd.month 
)as monthly 
order by year, month;
--Рост выручки месяц к месяцу в %
select year, month, past_revenue, monthly_revenue, round((monthly_revenue - past_revenue)/past_revenue*100, 2) as percent_revenue
from 
(select 
	lag(monthly_revenue, 1, 1) over(order by year, month) as past_revenue,
	monthly_revenue,
	year, 
	month
from ( 
	select 
		dd.year, 
		dd.month, 
		sum(t.revenue) as monthly_revenue
	from dwh.fact_sales t 
	join dwh.dim_date dd on t.date_id  = dd.date_id 
	group by dd.year, dd.month 
) as monthly 
order by year, month) as past;

--Средний чек по сегментам клиентов
select 
	dc.segment, 
	round(avg(t.revenue), 2) as avg_check
from dwh.fact_sales t 
join dwh.dim_customers dc on t.customer_id = dc.customer_id 
group by dc.segment ;

--Доля каждой категории в общей выручки
select 
	dp.category, 
	round(sum(t2.revenue),2) as category_revenue,
	round(sum(t2.revenue)/(select 
	sum(t.revenue)
from dwh.fact_sales t), 2) as percent_category
from dwh.fact_sales t2 
join dwh.dim_products dp on t2.product_id  = dp.product_id 
group by dp.category;
--Вариант с помощью оконной функции
select 
	category, 
	category_revenue, 
	round(category_revenue / total_revenue * 100 , 2) as percent_category
from (
	select
		dp.category, 
		sum(t2.revenue) as category_revenue, 
		sum(sum(t2.revenue)) over () as total_revenue
	from dwh.fact_sales t2 
	join dwh.dim_products dp on t2.product_id  = dp.product_id 
	group by dp.category
) as t
order by category_revenue desc;

--Продажи по дням недели будни vs выходные
select 
	sum(revenue) as суммарная_выручка, 
	round(avg(revenue),2) as средний_чек, 
	count(*) as количество_заказов,
	dd.is_weekend as флаг_выходного
from dwh.fact_sales t 
join dwh.dim_date dd on t.date_id  = dd.date_id 
group by dd.is_weekend;

--Клиенты, которые покупали только один раз
select dc.customer_name, count(*) as count_buy
from dwh.fact_sales f 
join dwh.dim_customers dc on f.customer_id = dc.customer_id
group by dc.customer_name 
having count(*) =1;


--Скользящее среднее выручки за 7 дней
select 
	full_date, 
	daily_revenue,
	round(avg(daily_revenue) over(order by full_date rows between 6 preceding and current row),2) as avg_seven_day
from 
(select  
	dd.full_date,
	sum(t.revenue) as daily_revenue
from dwh.fact_sales t 
join dwh.dim_date dd on t.date_id  = dd.date_id 
group by dd.full_date 
order by dd.full_date) as daily;

--Ранжирование клиентов по сегментам через NTILE(4)
select 
 	customer_name,
 	segment,
 	total_revenue, 
 	ntile_group,
 	case ntile_group 
 		when 1 then 'Низкие траты'
 		when 2 then 'Ниже среднего'
 		when 3 then 'Выше среднего'
 		when 4 then 'VIP'
 	end as customer_segment
from 
(select 
	dc.customer_id, 
	dc.customer_name, 
	dc.segment,
	sum(t.revenue) as total_revenue, 
	ntile(4) over (order by sum(t.revenue)) as ntile_group
from dwh.fact_sales t 
join dwh.dim_customers dc on t.customer_id  = dc.customer_id 
group by dc.customer_id, dc.customer_name, dc.segment) as customer_revenue
