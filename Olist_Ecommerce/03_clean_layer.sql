use Orders_Project;
go
--Cleaned Orders
drop view if exists dbo.clean_orders;
go
create view dbo.clean_orders as
select  order_id, customer_id, order_status, 
        cast(order_purchase_timestamp as datetime2(0)) as order_purchase_timestamp, 
        cast(order_approved_at as datetime2(0)) as order_approved_at, 
        cast(order_delivered_carrier_date as datetime2(0)) as order_delivered_carrier_date, 
        cast(order_delivered_customer_date as datetime2(0)) as order_delivered_customer_date, 
        cast(order_estimated_delivery_date as date) as order_estimated_delivery_date
from dbo.raw_orders
go

--Cleaned Customers
drop view if exists dbo.clean_customers;
go
create view dbo.clean_customers as
select  customer_id, customer_unique_id,
        customer_zip_code_prefix,
        trim(customer_city) as customer_city,
        trim(customer_state) as customer_state
from dbo.raw_customers
go

--Cleaned Order Items
drop view if exists dbo.clean_order_items;
go
create view dbo.clean_order_items as
select  order_id, product_id, seller_id,
        cast(order_item_id as int) as order_item_id,
        cast(shipping_limit_date as datetime2(0)) as shipping_limit_date,
        cast(price as decimal(10,2)) as price,
        cast(freight_value as decimal(10,2)) as freight_value
from dbo.raw_order_items
go

--Cleaned Payments
--'not_defined' payment type (3 rows) and 0 payment values (9 rows) are kept as-is;
drop view if exists dbo.clean_order_payments;
go
create view dbo.clean_order_payments as
select  order_id, payment_type,
        cast(payment_sequential as int) as payment_sequential,
        cast(payment_installments as int) as payment_installments,
        cast(payment_value as decimal(10,2)) as payment_value
from dbo.raw_order_payments
go

--Cleaned Reviews
--Key is review_id + order_id (one review can belong to several orders), no rows removed
drop view if exists dbo.clean_order_reviews;
go
create view dbo.clean_order_reviews as
select  review_id, order_id,
        cast(review_score as int) as review_score,
        review_comment_title,
        review_comment_message,
        cast(review_creation_date as datetime2(0)) as review_creation_date,
        cast(review_answer_timestamp as datetime2(0)) as review_answer_timestamp
from dbo.raw_order_reviews
go

--Cleaned Sellers
drop view if exists dbo.clean_sellers;
go
create view dbo.clean_sellers as
select  seller_id,
        seller_zip_code_prefix,
        trim(seller_city) as seller_city,
        trim(seller_state) as seller_state
from dbo.raw_sellers
go

--Cleaned Products and joined it with Category Translation
--Lenght columns renamed, English category names from translation table
--(No translation -> Portuguese name, no category -> 'unknown')
drop view if exists dbo.clean_products;
go   
create view dbo.clean_products as 
select  product_id,
        coalesce(b.product_category_name_english, a.product_category_name, 'Unknown') as product_category,
        cast(product_name_lenght as int) as product_name_length,
        cast(product_description_lenght as int) as product_description_length,
        cast(product_photos_qty as int) as product_photos_qty,
        cast(product_weight_g as int) as product_weight_g,
        cast(product_length_cm as int) as product_length_cm,
        cast(product_height_cm as int) as product_height_cm,
        cast(product_width_cm as int) as product_width_cm
from dbo.raw_products as a
left join dbo.raw_category_translation as b on b.product_category_name = a.product_category_name 
go