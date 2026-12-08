USE olist_ecommerce;

 LOAD DATA LOCAL INFILE 'E:/AI/pythonProject1/Ai/olist_products_dataset.csv'

 SELECT
    ->     (SELECT COUNT(*) FROM customers) AS customers,
    ->     (SELECT COUNT(*) FROM orders) AS orders,
    ->     (SELECT COUNT(*) FROM products) AS products,
    ->     (SELECT COUNT(*) FROM sellers) AS sellers,
    ->     (SELECT COUNT(*) FROM order_items) AS items,
    ->     (SELECT COUNT(*) FROM payments) AS payments,
    ->     (SELECT COUNT(*) FROM reviews) AS reviews,
    ->     (SELECT COUNT(*) FROM product_category_translation) AS translations,
    ->     (SELECT COUNT(*) FROM geolocation) AS geolocation;

 SELECT
    ->     COUNT(DISTINCT order_id) AS total_orders,
    ->     COUNT(DISTINCT customer_id) AS total_customers,
    ->     ROUND(SUM(price), 2) AS total_revenue,
    ->     ROUND(AVG(price), 2) AS average_item_price,
    ->     COUNT(*) AS total_items
    -> FROM orders
    -> JOIN order_items USING(order_id)
    -> WHERE order_status = 'delivered';

WITH seller_revenue AS (
    ->     SELECT
    ->         s.seller_id,
    ->         s.seller_city,
    ->         s.seller_state,
    ->         COUNT(DISTINCT oi.order_id) AS total_orders,
    ->         SUM(oi.price) AS revenue
    ->     FROM order_items oi
    ->     JOIN orders o ON oi.order_id = o.order_id
    ->     JOIN sellers s ON oi.seller_id = s.seller_id
    ->     WHERE o.order_status = 'delivered'
    ->     GROUP BY s.seller_id, s.seller_city, s.seller_state
    -> )
    -> SELECT
    ->     seller_city,
    ->     seller_state,
    ->     total_orders,
    ->     ROUND(revenue, 2) AS revenue,
    ->     RANK() OVER (ORDER BY revenue DESC) AS seller_rank,
    ->     ROUND(
    ->         100 * revenue / SUM(revenue) OVER (),
    ->         2
    ->     ) AS revenue_share_percent
    -> FROM seller_revenue
    -> ORDER BY revenue DESC
    -> LIMIT 10;

SELECT
    ->     COALESCE(t.product_category_name_english, 'Unknown') AS category,
    ->     COUNT(*) AS units_sold,
    ->     ROUND(SUM(oi.price), 2) AS total_revenue,
    ->     ROUND(AVG(oi.price), 2) AS average_price,
    ->     ROUND(
    ->         100 * SUM(oi.price) /
    ->         (SELECT SUM(price)
    ->          FROM order_items oi2
    ->          JOIN orders o2 ON oi2.order_id = o2.order_id
    ->          WHERE o2.order_status = 'delivered'),
    ->         2
    ->     ) AS revenue_share
    -> FROM order_items oi
    -> JOIN orders o ON oi.order_id = o.order_id
    -> JOIN products p ON oi.product_id = p.product_id
    -> LEFT JOIN product_category_translation t
    ->     ON p.product_category_name = t.product_category_name
    -> WHERE o.order_status = 'delivered'
    -> GROUP BY category
    -> ORDER BY total_revenue DESC
    -> LIMIT 15;

 SELECT
    ->     p.product_category_name,
    ->     t.product_category_name_english
    -> FROM products p
    -> LEFT JOIN product_category_translation t
    -> ON TRIM(p.product_category_name) = TRIM(t.product_category_name)
    -> LIMIT 15;

 SELECT
    ->     COUNT(*) AS total,
    ->     COUNT(p.product_category_name) AS categorized,
    ->     COUNT(t.product_category_name_english) AS translated
    -> FROM products p
    -> LEFT JOIN product_category_translation t
    -> ON TRIM(p.product_category_name) = TRIM(t.product_category_name);

 SELECT
    ->     product_category_name,
    ->     CHAR_LENGTH(product_category_name) AS char_length,
    ->     HEX(product_category_name) AS hex_value
    -> FROM product_category_translation
    -> LIMIT 10;

SELECT
    ->     p.product_category_name,
    ->     COUNT(*) AS product_count
    -> FROM products p
    -> LEFT JOIN product_category_translation t
    ->     ON TRIM(p.product_category_name) = TRIM(t.product_category_name)
    -> WHERE t.product_category_name IS NULL
    -> GROUP BY p.product_category_name
    -> ORDER BY product_count DESC;

SELECT
    ->     COALESCE(
    ->         NULLIF(t.product_category_name_english, ''),
    ->         'Unknown'
    ->     ) AS category,
    ->
    ->     COUNT(*) AS units_sold,
    ->
    ->     ROUND(SUM(oi.price), 2) AS total_revenue,
    ->
    ->     ROUND(AVG(oi.price), 2) AS average_price
    ->
    -> FROM order_items oi
    ->
    -> JOIN orders o
    ->     ON oi.order_id = o.order_id
    ->
    -> JOIN products p
    ->     ON oi.product_id = p.product_id
    ->
    -> LEFT JOIN product_category_translation t
    ->     ON p.product_category_name = t.product_category_name
    ->
    -> WHERE o.order_status = 'delivered'
    ->
    -> GROUP BY category
    -> ORDER BY total_revenue DESC
    -> LIMIT 15;

 SELECT
    ->     p.product_category_name,
    ->     COUNT(*) AS units_sold,
    ->     ROUND(SUM(oi.price), 2) AS total_revenue
    -> FROM order_items oi
    -> JOIN orders o
    ->     ON oi.order_id = o.order_id
    -> JOIN products p
    ->     ON oi.product_id = p.product_id
    -> WHERE o.order_status = 'delivered'
    -> GROUP BY p.product_category_name
    -> ORDER BY total_revenue DESC
    -> LIMIT 15;

 SELECT
    ->     CASE
    ->         WHEN order_delivered_customer_date > order_estimated_delivery_date
    ->         THEN 'Late'
    ->         ELSE 'On Time'
    ->     END AS delivery_status,
    ->
    ->     COUNT(*) AS total_orders
    ->
    -> FROM orders
    ->
    -> WHERE order_status = 'delivered'
    ->
    -> GROUP BY delivery_status;

