USE Orders_Project;

SELECT format(order_date, 'yyyy-MM') as year_month, count(distinct order_id) as orders, sum(price) as revenue, sum(price) / count(distinct order_id) as AOV
from dbo.fact_sales
where   order_date >= '2017-01-01'
        and order_date <  '2018-01-01'
        and order_status = 'delivered'
group by format(order_date, 'yyyy-MM')
order by year_month