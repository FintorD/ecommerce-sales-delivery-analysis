--Dataset Source: Olist Brazilian E-Commerce dataset (Kaggle)


--Database creation:
if db_id('Orders_Project') is null
    create database Orders_Project;
go

use Orders_Project;
go

--Recreating raw tables (because data is recoverable)
-- raw_sellers (3,095 rows expected)
drop table if exists dbo.raw_sellers;

--Creating tables with columns
create table dbo.raw_sellers (
    seller_id                   nvarchar(50),
    seller_zip_code_prefix      nvarchar(10),
    seller_city                 nvarchar(100),
    seller_state                nvarchar(10)
);

bulk insert dbo.raw_sellers
from 'c:\Users\finto\Downloads\Project_Raw_Files\sellers_dataset.csv' --change this path to your CSV folder
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0a');
go


-- raw_customers (99,441 rows expected)
drop table if exists dbo.raw_customers;

create table dbo.raw_customers (
    customer_id                 nvarchar(50),
    customer_unique_id          nvarchar(50),
    customer_zip_code_prefix    nvarchar(10),
    customer_city               nvarchar(100),
    customer_state              nvarchar(10)
);

bulk insert dbo.raw_customers
from 'c:\Users\finto\Downloads\Project_Raw_Files\customers_dataset.csv'
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0a');
go


-- raw_orders (99,441 rows expected)
drop table if exists dbo.raw_orders;

create table dbo.raw_orders (
    order_id                        nvarchar(50),
    customer_id                     nvarchar(50),
    order_status                    nvarchar(20),
    order_purchase_timestamp        nvarchar(30),
    order_approved_at               nvarchar(30),
    order_delivered_carrier_date    nvarchar(30),
    order_delivered_customer_date   nvarchar(30),
    order_estimated_delivery_date   nvarchar(30)
);

bulk insert dbo.raw_orders
from 'c:\Users\finto\Downloads\Project_Raw_Files\orders_dataset.csv'
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0a');
go


-- raw_order_items (112,650 rows expected)
drop table if exists dbo.raw_order_items;

create table dbo.raw_order_items (
    order_id                nvarchar(50),
    order_item_id           nvarchar(10),
    product_id              nvarchar(50),
    seller_id               nvarchar(50),
    shipping_limit_date     nvarchar(30),
    price                   nvarchar(20),
    freight_value           nvarchar(20)
);

bulk insert dbo.raw_order_items
from 'c:\Users\finto\Downloads\Project_Raw_Files\order_items_dataset.csv'
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0a');
go


-- raw_order_payments (103,886 rows expected)
drop table if exists dbo.raw_order_payments;

create table dbo.raw_order_payments (
    order_id                nvarchar(50),
    payment_sequential      nvarchar(10),
    payment_type            nvarchar(20),
    payment_installments    nvarchar(10),
    payment_value           nvarchar(20)
);

bulk insert dbo.raw_order_payments
from 'c:\Users\finto\Downloads\Project_Raw_Files\order_payments_dataset.csv'
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0a');
go


-- raw_order_reviews (99,224 rows expected)
-- nvarchar(max) for the long comment texts, which can contain commas and line breaks
drop table if exists dbo.raw_order_reviews;

create table dbo.raw_order_reviews (
    review_id                   nvarchar(50),
    order_id                    nvarchar(50),
    review_score                nvarchar(5),
    review_comment_title        nvarchar(500),
    review_comment_message      nvarchar(max),
    review_creation_date        nvarchar(30),
    review_answer_timestamp     nvarchar(30)
);

bulk insert dbo.raw_order_reviews
from 'c:\Users\finto\Downloads\Project_Raw_Files\order_reviews_dataset.csv'
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0d0a');  -- this file uses Windows line endings (CR LF)
go


-- raw_products (32,951 rows expected)
-- column names keep the original spelling ("lenght"); renamed in the clean layer
drop table if exists dbo.raw_products;

create table dbo.raw_products (
    product_id                      nvarchar(50),
    product_category_name           nvarchar(100),
    product_name_lenght             nvarchar(10),
    product_description_lenght      nvarchar(10),
    product_photos_qty              nvarchar(10),
    product_weight_g                nvarchar(10),
    product_length_cm               nvarchar(10),
    product_height_cm               nvarchar(10),
    product_width_cm                nvarchar(10)
);

bulk insert dbo.raw_products
from 'c:\Users\finto\Downloads\Project_Raw_Files\products_dataset.csv'
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0a');
go


-- raw_category_translation (71 rows expected)
drop table if exists dbo.raw_category_translation;

create table dbo.raw_category_translation (
    product_category_name           nvarchar(100),
    product_category_name_english   nvarchar(100)
);

bulk insert dbo.raw_category_translation
from 'c:\Users\finto\Downloads\Project_Raw_Files\product_category_name_translation.csv'
with (format = 'CSV', firstrow = 2, fieldquote = '"', codepage = '65001', rowterminator = '0x0d0a');  -- Windows line endings (CR LF)
go