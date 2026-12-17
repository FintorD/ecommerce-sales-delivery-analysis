use Orders_Project;
go
--Grain: one row per order item (order_id + order_item_id)
--Order info (customer, dates, status) joined from clean_orders
--order_date = purchase date, used for the date table relationship
--Status is kept, filtering (e.g. delivered only) happens in the measures
drop view if exists dbo.fact_sales;
go   

CREATE view dbo.fact_sales as
select  a.order_id, order_item_id, product_id, customer_id, seller_id, 
        b.order_purchase_timestamp, cast(order_purchase_timestamp as date) as order_date, b.order_approved_at, b.order_delivered_carrier_date,
        b.order_delivered_customer_date, b.order_estimated_delivery_date, b.order_status, price, freight_value,
        CASE    when b.order_status <> 'delivered' then NULL
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)<= b.order_estimated_delivery_date then 0
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)> b.order_estimated_delivery_date then 1
                else NULL end as is_late,
        CASE   when b.order_status <> 'delivered' then 'Not delivered'
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)<= b.order_estimated_delivery_date then 'On time'
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)> b.order_estimated_delivery_date then 'Late'
                else 'Unknown' end as delivery_status,
        datediff(day, b.order_purchase_timestamp, cast(b.order_delivered_customer_date as date)) as delivery_days
from dbo.clean_order_items as a
inner join dbo.clean_orders as b on b.order_id = a.order_id
go

--Grain: one row per payment (order_id + payment_sequential)
--Separate from fact_sales: an order can have several items, joining payments there would multiply them (fan-out)
--customer_id and order_date joined from clean_orders so dimensions can filter payments
drop view if exists dbo.fact_payments;
GO

create view dbo.fact_payments AS
select a.order_id, payment_sequential, b.customer_id, cast(b.order_purchase_timestamp as date) as order_date, payment_type, payment_installments, payment_value
from dbo.clean_order_payments as a
INNER JOIN dbo.clean_orders as b on b.order_id = a.order_id
go

--Grain: one row per review per order (review_id + order_id)
--Separate from fact_sales for the same fan-out reason
--Linked to the date table by order_date (not review date), so all facts share the same date logic
drop view if exists dbo.fact_reviews;
GO

create view dbo.fact_reviews AS
select  review_id, a.order_id, b.customer_id, cast(b.order_purchase_timestamp as date) as order_date,  
        review_score, review_comment_title, review_comment_message, review_creation_date, review_answer_timestamp,
        CASE    when b.order_status <> 'delivered' then NULL
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)<= b.order_estimated_delivery_date then 0
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)> b.order_estimated_delivery_date then 1
                else NULL end as is_late,
        CASE    when b.order_status <> 'delivered' then 'Not delivered'
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)<= b.order_estimated_delivery_date then 'On time'
                when b.order_status = 'delivered' and cast(b.order_delivered_customer_date as date)> b.order_estimated_delivery_date then 'Late'
                else 'Unknown' end as delivery_status,
        datediff(day, b.order_purchase_timestamp, cast(b.order_delivered_customer_date as date)) as delivery_days
from dbo.clean_order_reviews as a
inner join dbo.clean_orders as b on b.order_id = a.order_id
GO

--dimensional views for future filtering
drop view if exists dbo.dim_customers;
GO

create view dbo.dim_customers as 
select customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state
from dbo.clean_customers
go

drop view if exists dbo.dim_products;
GO

create view dbo.dim_products as 
select product_id, product_category, product_name_length, product_description_length, product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm
from dbo.clean_products
Go  

drop view if exists dbo.dim_sellers;
go  

create view dbo.dim_sellers AS
select seller_id, seller_zip_code_prefix, seller_city, seller_state
from dbo.clean_sellers
go

drop table if exists dbo.dim_dates;
go 

create table dbo.dim_dates(
   date date not null,
   year int not null,
   quarter varchar(2) not null,
   year_month varchar(7) not null,
   month_number int not null,
   month_name varchar(10) not null,
   day_of_week_name varchar(9) not null,
   day_of_week_number int not null,
   constraint pk_dim_dates PRIMARY KEY(date) 
)
go

set datefirst 1;
with dates as(
select  cast('2016-01-01' as date) as date_value
UNION ALL
select dateadd(day, 1, date_value) as every_date
from dates
where date_value < '2018-12-31'
)

insert into dbo.dim_dates (date, year, quarter, year_month, month_number, month_name, day_of_week_name, day_of_week_number)
select  date_value, year(date_value), concat('Q', DATEPART(quarter, date_value)), 
        format(date_value, 'yyyy-MM'), month(date_value), 
        DATENAME(month, date_value), datename(WEEKDAY, date_value), datepart(WEEKDAY, date_value)
from dates
option(MAXRECURSION 0)
go