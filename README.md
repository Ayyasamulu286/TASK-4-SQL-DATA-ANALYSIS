# TASK 4 — SQL for Data Analysis

## Objective
Use SQL to extract and analyze data from a relational e-commerce database, covering filtering,
joins, subqueries, aggregate functions, views, and index-based query optimization.

## Dataset
The source data is the **Olist Brazilian E-Commerce** dataset, loaded into a SQLite database
(`olist.sqlite`) with the following related tables: `orders`, `customers`, `order_items`,
`order_payments`, `order_reviews`, `products`, `product_category_name_translation`, and `sellers`.

`Dataset/ecommerce_data.csv` is a **flattened, single-table export** of that database — one row
per order item, joined with customer, seller, product category, payment, and review information —
provided for quick viewing in Excel/Sheets or for tools that only accept a single CSV. The full
SQL analysis in this submission queries the original relational tables directly (the more
realistic, production-style approach), not the flattened CSV.

| Column | Description |
|---|---|
| order_id, customer_id | Order and customer identifiers |
| customer_city, customer_state | Customer location |
| order_status | Order lifecycle status (delivered, shipped, canceled, etc.) |
| order_purchase_timestamp | When the order was placed |
| order_delivered_customer_date | Actual delivery date |
| order_estimated_delivery_date | Promised delivery date |
| product_id, product_category | Product and its English category name |
| seller_id, seller_city, seller_state | Seller info |
| price, freight_value | Item price and shipping cost |
| payment_type, payment_installments, payment_value | Payment details |
| review_score | Customer review score (1–5), if reviewed |

## Folder Structure
```
TASK-4-SQL-DATA-ANALYSIS/
│
├── Dataset/
│   └── ecommerce_data.csv          # Flattened export of the relational database
│
├── SQL/
│   └── task4_queries.sql           # All SQL queries, organized by topic (Sections A–F)
│
├── Screenshots/
│   ├── query1.png                  # SELECT / WHERE / GROUP BY / ORDER BY results
│   ├── query2.png                  # Aggregate function (SUM, AVG, COUNT) results
│   ├── join_output.png             # INNER / LEFT / RIGHT JOIN results
│   └── view_output.png             # Views created for analysis, with sample queries
│
├── README.md                       # This file
└── Output_Report.pdf               # Full write-up: methodology, all queries, findings
```

## What the SQL Script Covers (`SQL/task4_queries.sql`)
- **Section A** — `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, `HAVING`
- **Section B** — `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN` (2- and 3-table joins)
- **Section C** — Subqueries: scalar, derived table (`FROM`), `JOIN`-based, `IN`, `NOT EXISTS`
- **Section D** — Aggregate functions: `SUM`, `AVG`, `COUNT`, `MIN`, `MAX`, monthly trend analysis
- **Section E** — Views: `vw_order_summary`, `vw_seller_performance`, `vw_monthly_kpis`
- **Section F** — Indexing: `EXPLAIN QUERY PLAN` before/after adding indexes on join/filter columns

## How to Run
1. Load the dataset into SQLite (or import `ecommerce_data.csv` into MySQL/PostgreSQL/SQLite as a
   single table if you prefer to work from the flattened version).
2. Open `SQL/task4_queries.sql` in your SQL client (DB Browser for SQLite, `sqlite3` CLI, MySQL
   Workbench, or pgAdmin).
3. Run the statements section by section — comments above each query explain its purpose.
4. Section F's `CREATE INDEX` statements should be run before re-checking the `EXPLAIN QUERY PLAN`
   statements to see the performance difference.

## Key Findings
- 96,478 of ~99,441 orders (97%) reached **delivered** status; cancellations and unavailable
  orders are a small minority.
- São Paulo (SP) accounts for the largest share of customers (~42% of all customers).
- Monthly revenue grew steadily from late 2016 through 2017, peaking around **R$1.01M** in
  November 2017.
- Credit card is the dominant payment method by both volume and total value, with installment
  payments averaging ~3.5 installments.
- Adding indexes on foreign-key and filter columns (`customer_id`, `order_status`,
  `order_purchase_timestamp`, etc.) changed several query plans from full table **SCAN**s to
  indexed **SEARCH**es, which materially reduces execution cost on larger tables.

## Tools Used
SQLite 3.45, Python (for data export and verification)
