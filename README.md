# Olist E-Commerce Analysis: SQL → Excel → Power BI

An end-to-end analytics project on the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): about 100,000 orders from a Brazilian marketplace (2016–2018).

The raw CSV files are loaded into **SQL Server**, profiled, cleaned and modeled into a star schema, with a quality-check script that tests every layer. A driver-based **Excel** plan provides the 2018 targets, and a three-page **Power BI** dashboard brings it all together.

<img width="900" alt="Visual_Sales" src="https://github.com/user-attachments/assets/d70e608a-ff82-471b-98f7-767f2cb0551b" />

---

## Business questions

| Page | Question |
|---|---|
| **Sales** | How did revenue develop, and did 2018 meet its plan? Which states and categories drive revenue? |
| **Delivery** | How often are orders late, when and where does it happen, and does it affect customer satisfaction? |
| **Customers & Payments** | How many real customers are there, do they come back, and how do they pay? |

---

## Key findings

**1. Strong growth in 2017, a plateau in 2018.**
Monthly revenue grew from about R$ 0.1M (Jan 2017) to about R$ 1.0M at Black Friday (Nov 2017), the single biggest month in the data. During 2018 it stayed flat at R$ 0.8–1.0M per month.

**2. 2018 beat its plan by 22%, through volume, not basket size.**

| | 2018 actual vs target |
|---|---|
| Revenue | **122%** |
| Orders | **128%** |
| Average order value | **95%** |

Revenue ≈ Orders × AOV (1.28 × 0.95 ≈ 1.22): far more orders than planned, with slightly smaller baskets. The actual vs target line shows the gap **narrowing** through 2018: actual revenue was flat while the plan kept growing.

**3. Late deliveries cost about 2 review stars.**

| Delivery status | Avg. review score |
|---|---|
| On time | **4.3** |
| Late | **2.3** |
| Not delivered | **1.8** |

About **6.8%** of delivered orders arrived after the promised date. Lateness is **not evenly spread**: it jumped to about 12.5% in November 2017 (Black Friday) and peaked at about 19% in March 2018. The data shows *when* the spikes happened, not *why*; the Black Friday link is suggested by the revenue peak in the same month.

**4. Some states are hit much harder.**
Northern and northeastern states such as AL and MA show late rates of 17–22%, against the overall 6.8%. *Caveat:* these are small states with few orders, so their rates are less stable than those of large states like SP.

**5. Customers almost never come back.**
Only **3.0%** of the 95.1K unique customers ordered more than once. Acquisition works; retention doesn't. That's the clearest business opportunity in the data.

**6. Brazil pays by credit card, in installments.**
Credit card accounts for **73.9%** of payments (boleto 19.1%, voucher 5.5%, debit card 1.5%), and payments are split into **2.9 installments** on average.

---

## Pipeline

```
CSV files
   │  01_raw_layer.sql       BULK INSERT, everything as text, re-runnable
   ▼
raw_* tables
   │  02_profiling.sql       type checks, NULLs, duplicates, orphan keys
   │  03_clean_layer.sql     types, renames, translations, trims (views)
   ▼
clean_* views
   │  04_model_layer.sql     star schema: 3 facts, 4 dimensions (views + date table)
   ▼
fact_* / dim_*  ──►  05_quality_checks.sql   row counts, totals, keys, NULLs
   │
   ├──►  06_targets_base.sql  →  Target.xlsx (driver-based 2018 plan)
   ▼
Power BI dashboard (Project_Visual.pbix)
```

## Data model

<img width="900" alt="Table_Connections" src="https://github.com/user-attachments/assets/f2d00146-9b71-452d-bd95-03497df44d43" />

**Facts:**

| Table | Grain (one row = …) |
|---|---|
| `fact_sales` | one order item (`order_id` + `order_item_id`) |
| `fact_payments` | one payment (`order_id` + `payment_sequential`) |
| `fact_reviews` | one review for one order (`review_id` + `order_id`) |
| `Targets_2018` (Excel) | one month of plan |

**Dimensions:** `dim_customers`, `dim_products`, `dim_sellers`, `dim_dates`

Payments and reviews are kept in **separate fact tables** instead of being joined onto order items. An order with several items would otherwise repeat its payment on every item row (fan-out), and payment totals would be multiplied. Each fact is summed at its own grain, and the facts meet only through the shared dimensions.

All relationships are one-to-many, with a single filter direction (dimension → fact). The date table connects through the **purchase date**, which every order has.

---

## Definitions and decisions

- **Revenue** = sum of item prices for **delivered** orders, **excluding freight**.
- **Orders** = distinct order IDs (not item rows).
- **AOV** = revenue ÷ orders, always rebuilt from its parts, never averaged.
- **Late** = delivered to the customer after the estimated delivery date (compared as dates, so same-day deliveries count as on time).
- **Unique customers** = distinct `customer_unique_id` (`customer_id` is a new value for every order).
- **Analysis period:** Jan 2017 – Aug 2018. The 2016 months and Sep–Oct 2018 are too sparse to be representative.
- **Reviews:** `review_id` is not unique (one review can be linked to several orders), so `review_id` + `order_id` is the key. No rows were removed.

### 2018 targets (Excel)

The targets simulate a plan made at the **end of 2017**, using only data available at that point:

<img width="900" alt="Targets" src="https://github.com/user-attachments/assets/98249a1e-2f93-4dfd-903a-0863d5b620e2" />

- **Base:** average of Sep, Oct and Dec 2017 (November excluded as a Black Friday one-off): **4,714 orders** and **R$ 140 AOV** per month
- **Assumptions:** +2% monthly order growth, +0.5% monthly AOV change (2017 grew about 9% per month during the ramp-up; a more conservative rate was assumed for 2018)
- **Revenue target** = orders target × AOV target, calculated from the drivers rather than typed in

The inputs are separate cells in the workbook, so the whole plan updates when an assumption changes.

---

## Data quality notes

Found during profiling, and handled explicitly:

- **8** orders marked *delivered* have no delivery date. They're kept in sales figures and excluded from delivery-time metrics (labeled "Unknown").
- **789** review IDs appear more than once (814 extra rows), because one review can belong to several orders. Solved with a composite key.
- **610** products have no category → `'Unknown'`. **2** categories have no English translation → kept in Portuguese.
- **3** payments of type `not_defined` and **9** payments with value 0 are kept as source records.
- All IDs are unique where expected, and there are no orphan keys between tables.

---

## Repository structure

```
├── sql/
│   ├── 01_raw_layer.sql
│   ├── 02_profiling.sql
│   ├── 03_clean_layer.sql
│   ├── 04_model_layer.sql
│   ├── 05_quality_checks.sql
│   └── 06_targets_base.sql
├── excel/
│   └── Target.xlsx
├── powerbi/
│   └── Project_Visual.pbix
└── README.md
```

---

## How to run

1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. In `01_raw_layer.sql`, change the file paths to your CSV folder.
3. Run the SQL scripts in order: `01` → `03` → `04`. Then run `05` to verify (and `02` to see the profiling results).
4. Open the `.pbix` file in Power BI Desktop and point the data source to your SQL Server instance.

**Tools:** SQL Server 2025 Express, VS Code (mssql extension), Excel, Power BI Desktop

---

## Screenshots

**Sales**

<img width="900" alt="Sales" src="https://github.com/user-attachments/assets/85d7b177-69db-4320-997d-67a2c3b505ec" />

**Delivery**

<img width="900" alt="Delivery" src="https://github.com/user-attachments/assets/a0b74f8e-f271-4271-9347-733c16ca2009" />

**Customers & Payments**

<img width="900" alt="Customers and Payments" src="https://github.com/user-attachments/assets/837439a5-229a-4150-bfc3-8b80fc44ba3e" />

---

*Data: Olist, Brazilian E-Commerce Public Dataset, via Kaggle (CC BY-NC-SA 4.0).*



