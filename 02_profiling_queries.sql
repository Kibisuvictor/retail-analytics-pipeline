-- ============================================================
-- Task 1 — Raw Data Profiling Queries
-- Run each section in pgAdmin / psql after loading the CSVs
-- ============================================================


-- ════════════════════════════════════════════════════════════
-- SECTION A: Row counts & quick structure check
-- ════════════════════════════════════════════════════════════

SELECT 'customers'   AS table_name, COUNT(*) AS row_count FROM raw.customers   UNION ALL
SELECT 'products',                   COUNT(*) FROM raw.products    UNION ALL
SELECT 'stores',                     COUNT(*) FROM raw.stores      UNION ALL
SELECT 'orders',                     COUNT(*) FROM raw.orders      UNION ALL
SELECT 'order_items',                COUNT(*) FROM raw.order_items UNION ALL
SELECT 'payments',                   COUNT(*) FROM raw.payments    UNION ALL
SELECT 'web_activity',               COUNT(*) FROM raw.web_activity
ORDER BY 1;


-- ════════════════════════════════════════════════════════════
-- SECTION B: NULL / missing value analysis
-- ════════════════════════════════════════════════════════════

-- customers
SELECT
    COUNT(*)                                             AS total_rows,
    COUNT(*) FILTER (WHERE customer_id IS NULL)         AS null_customer_id,
    COUNT(*) FILTER (WHERE email IS NULL)               AS null_email,
    COUNT(*) FILTER (WHERE phone IS NULL)               AS null_phone,
    COUNT(*) FILTER (WHERE date_of_birth IS NULL)       AS null_dob,
    COUNT(*) FILTER (WHERE acquisition_channel IS NULL) AS null_channel,
    COUNT(*) FILTER (WHERE customer_segment IS NULL)    AS null_segment
FROM raw.customers;

-- orders
SELECT
    COUNT(*)                                              AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL)             AS null_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL)          AS null_customer_id,
    COUNT(*) FILTER (WHERE order_date IS NULL)           AS null_order_date,
    COUNT(*) FILTER (WHERE promo_code IS NULL)           AS null_promo_code,
    COUNT(*) FILTER (WHERE order_status IS NULL)         AS null_status
FROM raw.orders;

-- web_activity
SELECT
    COUNT(*)                                                AS total_rows,
    COUNT(*) FILTER (WHERE customer_id IS NULL)            AS null_customer_id,
    COUNT(*) FILTER (WHERE product_id IS NULL)             AS null_product_id,
    COUNT(*) FILTER (WHERE duration_seconds IS NULL)       AS null_duration,
    COUNT(*) FILTER (WHERE referrer_source IS NULL)        AS null_referrer
FROM raw.web_activity;


-- ════════════════════════════════════════════════════════════
-- SECTION C: Primary key uniqueness checks
-- ════════════════════════════════════════════════════════════

SELECT 'customers — duplicate customer_id' AS check_name,
       COUNT(*) - COUNT(DISTINCT customer_id) AS duplicates
FROM raw.customers
UNION ALL
SELECT 'products — duplicate product_id',
       COUNT(*) - COUNT(DISTINCT product_id)
FROM raw.products
UNION ALL
SELECT 'stores — duplicate store_id',
       COUNT(*) - COUNT(DISTINCT store_id)
FROM raw.stores
UNION ALL
SELECT 'orders — duplicate order_id',
       COUNT(*) - COUNT(DISTINCT order_id)
FROM raw.orders
UNION ALL
SELECT 'order_items — duplicate order_item_id',
       COUNT(*) - COUNT(DISTINCT order_item_id)
FROM raw.order_items
UNION ALL
SELECT 'payments — duplicate payment_id',
       COUNT(*) - COUNT(DISTINCT payment_id)
FROM raw.payments
UNION ALL
SELECT 'web_activity — duplicate event_id',
       COUNT(*) - COUNT(DISTINCT event_id)
FROM raw.web_activity;


-- ════════════════════════════════════════════════════════════
-- SECTION D: Referential integrity checks (orphan rows)
-- ════════════════════════════════════════════════════════════

-- Orders with no matching customer
SELECT COUNT(*) AS orphan_orders_no_customer
FROM raw.orders o
WHERE NOT EXISTS (
    SELECT 1 FROM raw.customers c WHERE c.customer_id = o.customer_id
);

-- Order items with no matching order
SELECT COUNT(*) AS orphan_items_no_order
FROM raw.order_items oi
WHERE NOT EXISTS (
    SELECT 1 FROM raw.orders o WHERE o.order_id = oi.order_id
);

-- Order items with no matching product
SELECT COUNT(*) AS orphan_items_no_product
FROM raw.order_items oi
WHERE NOT EXISTS (
    SELECT 1 FROM raw.products p WHERE p.product_id = oi.product_id
);

-- Payments with no matching order
SELECT COUNT(*) AS orphan_payments_no_order
FROM raw.payments py
WHERE NOT EXISTS (
    SELECT 1 FROM raw.orders o WHERE o.order_id = py.order_id
);

-- Orders with no matching store
SELECT COUNT(*) AS orphan_orders_no_store
FROM raw.orders o
WHERE NOT EXISTS (
    SELECT 1 FROM raw.stores s WHERE s.store_id = o.store_id
);


-- ════════════════════════════════════════════════════════════
-- SECTION E: Distinct values / cardinality
-- ════════════════════════════════════════════════════════════

-- customers
SELECT acquisition_channel, COUNT(*) AS cnt
FROM raw.customers GROUP BY 1 ORDER BY 2 DESC;

SELECT customer_segment, COUNT(*) AS cnt
FROM raw.customers GROUP BY 1 ORDER BY 2 DESC;

SELECT country, COUNT(*) AS cnt
FROM raw.customers GROUP BY 1 ORDER BY 2 DESC;

-- orders
SELECT order_status, COUNT(*) AS cnt
FROM raw.orders GROUP BY 1 ORDER BY 2 DESC;

SELECT channel, COUNT(*) AS cnt
FROM raw.orders GROUP BY 1 ORDER BY 2 DESC;

SELECT promo_code, COUNT(*) AS cnt
FROM raw.orders GROUP BY 1 ORDER BY 2 DESC;

-- products
SELECT category, COUNT(*) AS cnt
FROM raw.products GROUP BY 1 ORDER BY 2 DESC;

SELECT is_active, COUNT(*) AS cnt
FROM raw.products GROUP BY 1 ORDER BY 2 DESC;

-- payments
SELECT payment_method, COUNT(*) AS cnt
FROM raw.payments GROUP BY 1 ORDER BY 2 DESC;

SELECT payment_status, COUNT(*) AS cnt
FROM raw.payments GROUP BY 1 ORDER BY 2 DESC;

SELECT currency, COUNT(*) AS cnt
FROM raw.payments GROUP BY 1 ORDER BY 2 DESC;

-- web_activity
SELECT event_type, COUNT(*) AS cnt
FROM raw.web_activity GROUP BY 1 ORDER BY 2 DESC;

SELECT device_type, COUNT(*) AS cnt
FROM raw.web_activity GROUP BY 1 ORDER BY 2 DESC;


-- ════════════════════════════════════════════════════════════
-- SECTION F: Numeric range & anomaly checks
-- ════════════════════════════════════════════════════════════

-- Product pricing sanity (unit_cost > unit_price would be an anomaly)
SELECT
    COUNT(*) FILTER (WHERE unit_cost::NUMERIC > unit_price::NUMERIC)
        AS products_cost_exceeds_price,
    MIN(unit_price::NUMERIC)  AS min_price,
    MAX(unit_price::NUMERIC)  AS max_price,
    AVG(unit_price::NUMERIC)  AS avg_price,
    MIN(unit_cost::NUMERIC)   AS min_cost,
    MAX(unit_cost::NUMERIC)   AS max_cost
FROM raw.products;

-- Order amounts
SELECT
    MIN(total_amount::NUMERIC)  AS min_order_value,
    MAX(total_amount::NUMERIC)  AS max_order_value,
    AVG(total_amount::NUMERIC)  AS avg_order_value,
    COUNT(*) FILTER (WHERE total_amount::NUMERIC <= 0) AS zero_or_neg_orders
FROM raw.orders;

-- Order items quantities
SELECT
    MIN(quantity::INT)  AS min_qty,
    MAX(quantity::INT)  AS max_qty,
    COUNT(*) FILTER (WHERE quantity::INT <= 0) AS zero_or_neg_qty
FROM raw.order_items;


-- ════════════════════════════════════════════════════════════
-- SECTION G: Date range checks
-- ════════════════════════════════════════════════════════════

SELECT
    MIN(registration_date::TIMESTAMP) AS earliest_registration,
    MAX(registration_date::TIMESTAMP) AS latest_registration
FROM raw.customers;

SELECT
    MIN(order_date::TIMESTAMP) AS earliest_order,
    MAX(order_date::TIMESTAMP) AS latest_order
FROM raw.orders;

SELECT
    MIN(payment_date::TIMESTAMP) AS earliest_payment,
    MAX(payment_date::TIMESTAMP) AS latest_payment
FROM raw.payments;

-- Payments that happened BEFORE their corresponding order (data quality issue)
SELECT COUNT(*) AS payments_before_order
FROM raw.payments py
JOIN raw.orders o ON o.order_id = py.order_id
WHERE py.payment_date::TIMESTAMP < o.order_date::TIMESTAMP;


-- ════════════════════════════════════════════════════════════
-- SECTION H: Email format validation
-- ════════════════════════════════════════════════════════════

SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE email ~ '^[^@]+@[^@]+\.[^@]+$') AS valid_emails,
    COUNT(*) FILTER (WHERE email !~ '^[^@]+@[^@]+\.[^@]+$') AS invalid_emails
FROM raw.customers;

-- Show the invalid ones
SELECT customer_id, email
FROM raw.customers
WHERE email !~ '^[^@]+@[^@]+\.[^@]+$'
LIMIT 20;


-- ════════════════════════════════════════════════════════════
-- SECTION I: Order-to-payment relationship
-- ════════════════════════════════════════════════════════════

-- Orders with more than one payment (shouldn't happen in clean data)
SELECT order_id, COUNT(*) AS payment_count
FROM raw.payments
GROUP BY 1
HAVING COUNT(*) > 1
ORDER BY 2 DESC
LIMIT 10;

-- Orders with no payment at all
SELECT COUNT(*) AS orders_without_payment
FROM raw.orders o
WHERE NOT EXISTS (
    SELECT 1 FROM raw.payments p WHERE p.order_id = o.order_id
);


-- ════════════════════════════════════════════════════════════
-- SECTION J: Web activity — guest vs authenticated sessions
-- ════════════════════════════════════════════════════════════

SELECT
    COUNT(*) AS total_events,
    COUNT(*) FILTER (WHERE customer_id IS NOT NULL) AS authenticated_events,
    COUNT(*) FILTER (WHERE customer_id IS NULL)     AS guest_events,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE customer_id IS NULL) / COUNT(*), 1
    ) AS pct_guest
FROM raw.web_activity;
