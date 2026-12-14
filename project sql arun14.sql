CREATE TABLE capstone_products (
    product_sku VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_cost NUMERIC(12,2) NOT NULL CHECK (unit_cost >= 0)
);

CREATE TABLE capstone_sales_staging (
    order_id BIGINT PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INT NOT NULL,
    product_sku VARCHAR(20) NOT NULL,
    units_sold INT NOT NULL CHECK (units_sold > 0),
    gross_revenue NUMERIC(12,2) NOT NULL CHECK (gross_revenue >= 0),
    shipping_city VARCHAR(100),

    CONSTRAINT fk_product
    FOREIGN KEY (product_sku)
    REFERENCES capstone_products(product_sku)
);

INSERT INTO capstone_products
(product_sku, product_name, category, unit_cost)
VALUES
('P101', 'Laptop', 'Electronics', 35000),
('P102', 'Mobile', 'Electronics', 12000),
('P103', 'Keyboard', 'Electronics', 500),
('P104', 'Office Chair', 'Furniture', 3000),
('P105', 'Office Table', 'Furniture', 5000)

SELECT *
FROM capstone_products;

INSERT INTO capstone_sales_staging
(order_id, order_date, customer_id, product_sku,
 units_sold, gross_revenue, shipping_city)
VALUES

(1001, '2025-01-15', 1, 'P101', 2, 90000, 'peddapalli'),

(1002, '2025-01-20', 2, 'P102', 3, 48000, ' Hyderabad '),

(1003, '2025-02-10', 3, 'P103', 10, 8000, 'warangal'),

(1004, '2025-03-12', 4, 'P104', 5, 25000, ' KARIMNAGAR'),

(1005, '2025-04-05', 5, 'P105', 4, 32000, 'hyderabad'),

(1006, '2025-05-18', 1, 'P101', 1, 45000, 'Peddapalli '),

(1007, '2025-06-22', 2, 'P102', 2, 34000, 'warangal'),

(1008, '2025-07-11', 3, 'P103', 20, 18000, ' Karimnagar '),

(1009, '2025-08-14', 4, 'P104', 3, 18000, 'HYDERABAD'),

(1010, '2025-09-19', 5, 'P105', 2, 18000, 'peddapalli'),

(1011, '2025-10-21', 1, 'P101', 3, 150000, 'Warangal'),

(1012, '2025-11-25', 2, 'P102', 4, 72000, ' Karimnagar');

INSERT INTO capstone_sales_staging
(order_id, order_date, customer_id, product_sku,
 units_sold, gross_revenue, shipping_city)
VALUES

(1001, '2025-01-15', 1, 'P101', 2, 90000, 'peddapalli'),

(1002, '2025-01-20', 2, 'P102', 3, 48000, ' Hyderabad '),

(1003, '2025-02-10', 3, 'P103', 10, 8000, 'warangal'),

(1004, '2025-03-12', 4, 'P104', 5, 25000, ' KARIMNAGAR'),

(1005, '2025-04-05', 5, 'P105', 4, 32000, 'hyderabad'),

(1006, '2025-05-18', 1, 'P101', 1, 45000, 'Peddapalli '),

(1007, '2025-06-22', 2, 'P102', 2, 34000, 'warangal'),

(1008, '2025-07-11', 3, 'P103', 20, 18000, ' Karimnagar '),

(1009, '2025-08-14', 4, 'P104', 3, 18000, 'HYDERABAD'),

(1010, '2025-09-19', 5, 'P105', 2, 18000, 'peddapalli'),

(1011, '2025-10-21', 1, 'P101', 3, 150000, 'Warangal'),

(1012, '2025-11-25', 2, 'P102', 4, 72000, ' Karimnagar');

SELECT *
FROM capstone_sales_staging
ORDER BY order_id;

SELECT COUNT(*) AS total_sales_records
FROM capstone_sales_staging;

SELECT COUNT(*) AS total_products
FROM capstone_products;

SELECT
    SUM(gross_revenue) AS total_marketplace_revenue
FROM capstone_sales_staging;

CREATE OR REPLACE VIEW cleaned_sales AS

SELECT
    order_id,
    order_date,
    customer_id,
    product_sku,
    units_sold,
    gross_revenue,
    TRIM(UPPER(shipping_city)) AS cleaned_city

FROM capstone_sales_staging;

SELECT *
FROM cleaned_sales;

SELECT
    cleaned_city,

    SUM(gross_revenue) AS total_revenue,

    COUNT(order_id) AS total_orders,

    SUM(units_sold) AS total_units_sold

FROM cleaned_sales

GROUP BY cleaned_city

ORDER BY total_revenue DESC;

SELECT
    p.product_name,

    p.category,

    SUM(t.units_sold) AS total_units_sold,

    SUM(t.gross_revenue) AS gross_revenue,

    SUM(t.units_sold * p.unit_cost) AS total_manufacturing_cost,

    SUM(
        t.gross_revenue -
        (t.units_sold * p.unit_cost)
    ) AS net_profit,

    ROUND(
        100.0 *
        SUM(
            t.gross_revenue -
            (t.units_sold * p.unit_cost)
        )
        / NULLIF(SUM(t.gross_revenue), 0),
        2
    ) AS profit_margin_percentage

FROM cleaned_sales t

INNER JOIN capstone_products p

ON t.product_sku = p.product_sku

GROUP BY
    p.product_name,
    p.category

ORDER BY net_profit DESC;

SELECT
    EXTRACT(YEAR FROM order_date) AS fiscal_year,

    EXTRACT(MONTH FROM order_date) AS fiscal_month,

    SUM(gross_revenue) AS total_revenue,

    COUNT(order_id) AS total_orders

FROM cleaned_sales

GROUP BY
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date)

ORDER BY
    fiscal_year,
    fiscal_month;

WITH product_sales AS (

    SELECT
        p.category,

        p.product_name,

        SUM(t.gross_revenue) AS total_revenue

    FROM cleaned_sales t

    INNER JOIN capstone_products p

    ON t.product_sku = p.product_sku

    GROUP BY
        p.category,
        p.product_name
)

SELECT
    category,

    product_name,

    total_revenue,

    RANK() OVER (

        PARTITION BY category

        ORDER BY total_revenue DESC

    ) AS category_rank

FROM product_sales

ORDER BY
    category,
    category_rank;

	CREATE INDEX idx_sales_order_date
ON capstone_sales_staging(order_date);

CREATE INDEX idx_sales_product_sku
ON capstone_sales_staging(product_sku);

CREATE INDEX idx_sales_shipping_city
ON capstone_sales_staging(shipping_city);

CREATE INDEX idx_products_category
ON capstone_products(category);

EXPLAIN ANALYZE
SELECT
    product_sku,
    SUM(gross_revenue)
FROM capstone_sales_staging
GROUP BY product_sku;

WITH cleaned_transactions AS (

    SELECT
        order_id,

        EXTRACT(YEAR FROM order_date) AS fiscal_year,

        EXTRACT(QUARTER FROM order_date) AS fiscal_quarter,

        EXTRACT(MONTH FROM order_date) AS fiscal_month,

        customer_id,

        product_sku,

        units_sold,

        gross_revenue,

        TRIM(UPPER(shipping_city)) AS cleaned_city

    FROM capstone_sales_staging
),

product_profitability AS (

    SELECT
        t.order_id,

        t.fiscal_year,

        t.fiscal_quarter,

        t.fiscal_month,

        t.cleaned_city,

        p.product_name,

        p.category,

        t.units_sold,

        t.gross_revenue,

        (t.units_sold * p.unit_cost) AS cogs_total,

        (
            t.gross_revenue -
            (t.units_sold * p.unit_cost)
        ) AS net_profit

    FROM cleaned_transactions t

    INNER JOIN capstone_products p

    ON t.product_sku = p.product_sku
),

product_ranking AS (

    SELECT
        category,

        product_name,

        SUM(gross_revenue) AS gross_revenue,

        SUM(net_profit) AS total_net_profit,

        RANK() OVER (
            PARTITION BY category
            ORDER BY SUM(gross_revenue) DESC
        ) AS category_rank

    FROM product_profitability

    GROUP BY
        category,
        product_name
)

SELECT *
FROM product_ranking
ORDER BY
    category,
    category_rank;

	SELECT * FROM capstone_products;

	SELECT * FROM capstone_sales_staging;

	SELECT * FROM cleaned_sales;

	SELECT
    product_sku,
    SUM(gross_revenue) AS total_revenue
FROM capstone_sales_staging
GROUP BY product_sku
ORDER BY total_revenue DESC;

SELECT
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;