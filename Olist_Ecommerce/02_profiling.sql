use Orders_Project;
go
--Count values that exist but can't be converted for the right type and does not have empty strings " '' " in them. (0 = clean)
select  sum(case when order_purchase_timestamp is not null and TRY_CAST(order_purchase_timestamp as datetime2) is null then 1 else 0 end) as bad_purchase_timestamp,
        sum(case when order_approved_at is not null and TRY_CAST(order_approved_at as datetime2) is null then 1 else 0 end) as bad_approved_at,
        sum(case when order_delivered_carrier_date is not null and TRY_CAST(order_delivered_carrier_date as datetime2) is null then 1 else 0 end) as bad_carrier_date,
        sum(case when order_delivered_customer_date is not null and TRY_CAST(order_delivered_customer_date as datetime2) is null then 1 else 0 end) as bad_delivered_customer_date,
        sum(case when order_estimated_delivery_date is not null and TRY_CAST(order_estimated_delivery_date as datetime2) is null then 1 else 0 end) as bad_estimated_delivery_date,
        sum(case when order_estimated_delivery_date = '' or order_purchase_timestamp = '' or order_approved_at = '' or order_delivered_customer_date = '' or order_delivered_carrier_date = '' then 1 else 0 end) as empty_strings
from dbo.raw_orders

select  sum(case when order_item_id is not null and TRY_CAST(order_item_id as int) is null then 1 else 0 end) as bad_order_item_id,
        sum(case when price is not null and TRY_CAST(price as decimal(10,2)) is null then 1 else 0 end) as bad_price,
        sum(case when freight_value is not null and TRY_CAST(freight_value as decimal(10,2)) is null then 1 else 0 end) as bad_freight_value,
        sum(case when shipping_limit_date is not null and TRY_CAST(shipping_limit_date as datetime2) is null then 1 else 0 end) as bad_shipping_limit_date,
        sum(case when shipping_limit_date = '' then 1 else 0 end) as empty_strings
from dbo.raw_order_items

select  sum(case when payment_sequential is not null and TRY_CAST(payment_sequential as int) is null then 1 else 0 end) as bad_payment_sequential,
        sum(case when payment_installments is not null and TRY_CAST(payment_installments as int) is null then 1 else 0 end) as bad_payment_installment,
        sum(case when payment_value is not null and TRY_CAST(payment_value as decimal(10,2)) is null then 1 else 0 end) as bad_payment_value,
        sum(case when payment_sequential= '' or payment_installments = '' then 1 else 0 end) as empty_strings
from dbo.raw_order_payments

select  sum(case when review_score is not null and try_cast(review_score as int) is null then 1 else 0 end) as bad_review_score,
        sum(case when review_creation_date is not null and try_cast(review_creation_date as datetime2) is null then 1 else 0 end) as bad_review_creation_date,
        sum(case when review_answer_timestamp is not null and TRY_CAST(review_answer_timestamp as datetime2) is null then 1 else 0 end) as bad_review_answer_timestamp,
        sum(case when review_creation_date = '' or review_answer_timestamp = '' or review_score = '' then 1 else 0 end) as empty_strings
from dbo.raw_order_reviews

select  sum(case when product_name_lenght is not null and try_cast(product_name_lenght as int) is null then 1 else 0 end) as bad_product_name_lenght,
        sum(case when product_description_lenght is not null and try_cast(product_description_lenght as int) is null then 1 else 0 end) as bad_product_description_lenght,
        sum(case when product_photos_qty is not null and try_cast(product_photos_qty as int) is null then 1 else 0 end) as bad_product_photos_qty,
        sum(case when product_weight_g is not null and try_cast(product_weight_g as int) is null then 1 else 0 end) as bad_product_weight_g,
        sum(case when product_length_cm is not null and try_cast(product_length_cm as int) is null then 1 else 0 end) as bad_product_length_cm,
        sum(case when product_height_cm is not null and try_cast(product_height_cm as int) is null then 1 else 0 end) as bad_product_height_cm,
        sum(case when product_width_cm is not null and try_cast(product_width_cm as int) is null then 1 else 0 end) as bad_product_width_cm,
        sum(case when product_name_lenght = '' or product_description_lenght = '' or product_photos_qty = '' or product_weight_g = '' or product_length_cm = '' or product_height_cm = '' or product_width_cm = '' then 1 else 0 end) as empty_strings
from dbo.raw_products

--Missing values (NULL count per column
select  sum(case when product_category_name is null then 1 else 0 end) as null_product_category_name,
        sum(case when product_category_name_english is null then 1 else 0 end) as null_product_category_name_english
from dbo.raw_category_translation

select  sum(case when order_id is null then 1 else 0 end) as null_order_id,
        sum(case when customer_id is null then 1 else 0 end) as null_customer_id,
        sum(case when order_status is null then 1 else 0 end) as null_order_status,
        sum(case when order_purchase_timestamp is null then 1 else 0 end) as null_purchase_timestamp,
        sum(case when order_approved_at is null then 1 else 0 end) as null_approved_at,
        sum(case when order_delivered_carrier_date is null then 1 else 0 end) as null_carrier_date,
        sum(case when order_delivered_customer_date is null then 1 else 0 end) as null_delivered_customer_date,
        sum(case when order_estimated_delivery_date is null then 1 else 0 end) as null_estimated_delivery_date
from dbo.raw_orders

select  sum(case when order_id is null then 1 else 0 end) as null_order_id,
        sum(case when order_item_id is null then 1 else 0 end) as null_order_item_id,
        sum(case when product_id is null then 1 else 0 end) as null_product_id,
        sum(case when seller_id is null then 1 else 0 end) as null_seller_id,
        sum(case when shipping_limit_date is null then 1 else 0 end) as null_shipping_limit_date,
        sum(case when price is null then 1 else 0 end) as null_price,
        sum(case when freight_value is null then 1 else 0 end) as null_freight_value
from dbo.raw_order_items

select  sum(case when order_id is null then 1 else 0 end) as null_order_id,
        sum(case when payment_sequential is null then 1 else 0 end) as null_payment_sequential,
        sum(case when payment_type is null then 1 else 0 end) as null_payment_type,
        sum(case when payment_installments is null then 1 else 0 end) as null_payment_installments,
        sum(case when payment_value is null then 1 else 0 end) as null_payment_value
from dbo.raw_order_payments

select  sum(case when review_id is null then 1 else 0 end) as null_review_id,
        sum(case when order_id is null then 1 else 0 end) as null_order_id,
        sum(case when review_score is null then 1 else 0 end) as null_review_score,
        sum(case when review_comment_title is null then 1 else 0 end) as null_comment_title,
        sum(case when review_comment_message is null then 1 else 0 end) as null_comment_message,
        sum(case when review_creation_date is null then 1 else 0 end) as null_creation_date,
        sum(case when review_answer_timestamp is null then 1 else 0 end) as null_answer_timestamp
from dbo.raw_order_reviews

select  sum(case when product_id is null then 1 else 0 end) as null_product_id,
        sum(case when product_category_name is null then 1 else 0 end) as null_category_name,
        sum(case when product_name_lenght is null then 1 else 0 end) as null_name_lenght,
        sum(case when product_description_lenght is null then 1 else 0 end) as null_description_lenght,
        sum(case when product_photos_qty is null then 1 else 0 end) as null_photos_qty,
        sum(case when product_weight_g is null then 1 else 0 end) as null_weight_g,
        sum(case when product_length_cm is null then 1 else 0 end) as null_length_cm,
        sum(case when product_height_cm is null then 1 else 0 end) as null_height_cm,
        sum(case when product_width_cm is null then 1 else 0 end) as null_width_cm
from dbo.raw_products

select  sum(case when customer_id is null then 1 else 0 end) as null_customer_id,
        sum(case when customer_unique_id is null then 1 else 0 end) as null_customer_unique_id,
        sum(case when customer_zip_code_prefix is null then 1 else 0 end) as null_zip_code_prefix,
        sum(case when customer_city is null then 1 else 0 end) as null_city,
        sum(case when customer_state is null then 1 else 0 end) as null_state
from dbo.raw_customers

select  sum(case when seller_id is null then 1 else 0 end) as null_seller_id,
        sum(case when seller_zip_code_prefix is null then 1 else 0 end) as null_zip_code_prefix,
        sum(case when seller_city is null then 1 else 0 end) as null_city,
        sum(case when seller_state is null then 1 else 0 end) as null_state
from dbo.raw_sellers

--Delivered orders without delivery date (data error)
--Expected: 8
select sum(case when order_status = 'delivered' and order_delivered_customer_date is null then 1 else 0 end) as error_order
from dbo.raw_orders

--Checking for duplicate ids
--Expected: 0
select order_id
from dbo.raw_orders
group by order_id
HAVING count(*) >1

--Expected: 0
select customer_id
from dbo.raw_customers
group by customer_id
HAVING count(*) >1

--Expected: 0
select product_id
from dbo.raw_products
group by product_id
HAVING count(*) >1

--Expected: 789 IDs / 814 extra rows
select review_id
from dbo.raw_order_reviews
group by review_id
HAVING count(review_id) >1

--Expected: 0 review_id + order_id is unique -> composite key
select review_id, order_id
from dbo.raw_order_reviews
group by review_id, order_id
having count(*) > 1

--Orphan keys - checking that every id has a match in its parent table
--For Order_ID:
select a.order_id
from dbo.raw_order_items as a
left join dbo.raw_orders as b on b.order_id = a.order_id
where b.order_id is null

select a.order_id
from dbo.raw_order_payments as a
left join dbo.raw_orders as b on b.order_id = a.order_id
where b.order_id is null

select a.order_id
from dbo.raw_order_reviews as a
left join dbo.raw_orders as b on b.order_id = a.order_id
where b.order_id is null

--For Product_ID
select a.product_id
from dbo.raw_order_items as a
left join dbo.raw_products as b on b.product_id = a.product_id
where b.product_id is null

--For Customer_ID
select a.customer_id
from dbo.raw_orders as a
left join dbo.raw_customers as b on b.customer_id = a.customer_id
where b.customer_id is null

--For Seller_ID
select a.seller_id
from dbo.raw_order_items as a
left join dbo.raw_sellers as b on b.seller_id = a.seller_id
where b.seller_id is null

--For Category_Name
select distinct a.product_category_name
from dbo.raw_products as a
left join dbo.raw_category_translation as b on b.product_category_name = a.product_category_name
where b.product_category_name is null and a.product_category_name is not null