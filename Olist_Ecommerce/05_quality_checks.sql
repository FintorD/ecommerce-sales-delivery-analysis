use orders_project;
go
--Checking if count of rows are equal or not
--Expected: model_count = clean_count
select  'fact_sales' as all_counts,
        (select count(*) from dbo.fact_sales) as model_count,
        (select count(*) from dbo.clean_order_items) as clean_count
union all
select  'fact_payments',
        (select count(*) from dbo.fact_payments),
        (select count(*) from dbo.clean_order_payments)
union all
select  'fact_reviews',
        (select count(*) from dbo.fact_reviews),
        (select count(*) from dbo.clean_order_reviews)
union all
select  'dim_customers',
        (select count(*) from dbo.dim_customers),
        (select count(*) from dbo.clean_customers)
union all
select  'dim_products',
        (select count(*) from dbo.dim_products),
        (select count(*) from dbo.clean_products)
union all
select  'dim_sellers',
        (select count(*) from dbo.dim_sellers),
        (select count(*) from dbo.clean_sellers)
union all
select  'dim_dates',
        (select count(*) from dbo.dim_dates),
        1096

--Expected: dim_unique_keys = dim_all_rows
select  'dim_customers',
        (select count(distinct customer_id) from dbo.dim_customers) as dim_unique_keys,
        (select count(*) from dbo.dim_customers) as dim_all_rows
UNION ALL
select  'dim_products',
        (select count(distinct product_id) from dbo.dim_products),
        (select count(*) from dbo.dim_products)
union ALL
select  'dim_sellers',
        (select count(distinct seller_id) from dbo.dim_sellers),
        (select count(*) from dbo.dim_sellers)

--Checking if any missing rows are available
--Expected: 0
select  'fact_sales -> dim_customers' as check_name, count(*) as missing_rows
from dbo.fact_sales as a
left join dbo.dim_customers as b on b.customer_id = a.customer_id
where b.customer_id is null
union all
select  'fact_sales -> dim_products', count(*)
from dbo.fact_sales as a
left join dbo.dim_products as b on b.product_id = a.product_id
where b.product_id is null
union all
select  'fact_sales -> dim_sellers', count(*)
from dbo.fact_sales as a
left join dbo.dim_sellers as b on b.seller_id = a.seller_id
where b.seller_id is null
union all
select  'fact_sales -> dim_dates', count(*)
from dbo.fact_sales as a
left join dbo.dim_dates as b on b.date = a.order_date
where b.date is null
union all
select  'fact_payments -> dim_customers', count(*)
from dbo.fact_payments as a
left join dbo.dim_customers as b on b.customer_id = a.customer_id
where b.customer_id is null
union all
select  'fact_payments -> dim_dates', count(*)
from dbo.fact_payments as a
left join dbo.dim_dates as b on b.date = a.order_date
where b.date is null
union all
select  'fact_reviews -> dim_customers', count(*)
from dbo.fact_reviews as a
left join dbo.dim_customers as b on b.customer_id = a.customer_id
where b.customer_id is null
union all
select  'fact_reviews -> dim_dates', count(*)
from dbo.fact_reviews as a
left join dbo.dim_dates as b on b.date = a.order_date
where b.date is null

--Checking if fact_sums = clean_sums
--Expected: fact_sums = clean_sums
select  'fact_sales.price' as sum_check,
        (select sum(price) from dbo.fact_sales) as model_total,
        (select sum(price) from dbo.clean_order_items) as clean_total
union all
select  'fact_sales.freight_value',
        (select sum(freight_value) from dbo.fact_sales),
        (select sum(freight_value) from dbo.clean_order_items)
union all
select  'fact_payments.payment_value',
        (select sum(payment_value) from dbo.fact_payments),
        (select sum(payment_value) from dbo.clean_order_payments)
union all
select  'fact_reviews.review_score',
        (select sum(review_score) from dbo.fact_reviews),
        (select sum(review_score) from dbo.clean_order_reviews)

--Checking if keys are not nulls
--Expected: all_null_rows = 0
select  'fact_sales.order_id' as check_name,
        (select sum(case when order_id is null then 1 else 0 end) from dbo.fact_sales) as null_rows
union all
select  'fact_sales.order_item_id',
        (select sum(case when order_item_id is null then 1 else 0 end) from dbo.fact_sales)
union all
select  'fact_sales.customer_id',
        (select sum(case when customer_id is null then 1 else 0 end) from dbo.fact_sales)
union all
select  'fact_sales.product_id',
        (select sum(case when product_id is null then 1 else 0 end) from dbo.fact_sales)
union all
select  'fact_sales.seller_id',
        (select sum(case when seller_id is null then 1 else 0 end) from dbo.fact_sales)
union all
select  'fact_sales.order_date',
        (select sum(case when order_date is null then 1 else 0 end) from dbo.fact_sales)
union all
select  'fact_payments.order_id',
        (select sum(case when order_id is null then 1 else 0 end) from dbo.fact_payments)
union all
select  'fact_payments.payment_sequential',
        (select sum(case when payment_sequential is null then 1 else 0 end) from dbo.fact_payments)
union all
select  'fact_payments.customer_id',
        (select sum(case when customer_id is null then 1 else 0 end) from dbo.fact_payments)
union all
select  'fact_payments.order_date',
        (select sum(case when order_date is null then 1 else 0 end) from dbo.fact_payments)
union all
select  'fact_reviews.review_id',
        (select sum(case when review_id is null then 1 else 0 end) from dbo.fact_reviews)
union all
select  'fact_reviews.order_id',
        (select sum(case when order_id is null then 1 else 0 end) from dbo.fact_reviews)
union all
select  'fact_reviews.customer_id',
        (select sum(case when customer_id is null then 1 else 0 end) from dbo.fact_reviews)
union all
select  'fact_reviews.order_date',
        (select sum(case when order_date is null then 1 else 0 end) from dbo.fact_reviews)