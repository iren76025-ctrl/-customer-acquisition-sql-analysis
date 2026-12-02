/*
Customer Acquisition & Revenue Analysis — SQL Portfolio Project
Database: SQLite
Tool: DBeaver

Бізнес-питання:
Які канали залучення клієнтів приводять найцінніших клієнтів?

Важливе зауваження:
Цей набір даних не містить маркетингових витрат, тому ми не можемо розрахувати реальний CAC.
Натомість ми аналізуємо обсяг клієнтів, дохід, середню вартість замовлення, повторні покупки
та простий показник LTV: загальний дохід на одного клієнта.
*/


/* =================================================================
0. Перевірка якості даних
Мета: розуміння таблиць, діапазону дат та основного обсягу даних.
================================================================= */

-- Клієнти та обсяг замовлень
SELECT 
    (SELECT COUNT(*) FROM customers) AS total_customers,
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(DISTINCT user_id) FROM orders) AS customers_with_orders;

-- Діапазон дат замовлень та загальний дохід
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    ROUND(SUM(purchase_amount), 2) AS total_revenue,
    ROUND(AVG(purchase_amount), 2) AS avg_order_value
FROM orders;


/* ===================================================================
1. Огляд бізнесу
Мета: розрахувати загальні бізнес-метрики. ================================================================= */

SELECT
    COUNT(DISTINCT user_id) AS active_customers,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(purchase_amount), 2) AS total_revenue,
    ROUND(AVG(purchase_amount), 2) AS avg_order_value,
    ROUND(COUNT(order_id) * 1.0 / COUNT(DISTINCT user_id), 2) AS avg_orders_per_customer
FROM orders;


/* ===================================================================
2. Ефективність каналу залучення клієнтів
Мета: порівняти канали за кількістю клієнтів, замовленнями, доходом, доходом на клієнта та середньою ціною залучення (AOV).
================================================================= */

SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.user_id) AS customers,
    COUNT(o.order_id) AS orders,
    ROUND(SUM(o.purchase_amount), 2) AS revenue,
    ROUND(SUM(o.purchase_amount) / COUNT(DISTINCT c.user_id), 2) AS revenue_per_customer,
    ROUND(AVG(o.purchase_amount), 2) AS avg_order_value,
    ROUND(COUNT(o.order_id) * 1.0 / COUNT(DISTINCT c.user_id), 2) AS orders_per_customer
FROM customers AS c
LEFT JOIN orders AS o 
    ON c.user_id = o.user_id
GROUP BY c.acquisition_channel
ORDER BY revenue DESC;


/* ===================================================================
3. Повторна поведінка покупців за каналом залучення
Мета: зрозуміти, які канали приводять клієнтів, які повертаються.
================================================================ */

WITH customer_orders AS (
    SELECT 
        c.user_id,
        c.acquisition_channel,
        COUNT(o.order_id) AS orders_count,
        SUM(o.purchase_amount) AS customer_revenue
    FROM customers AS c
    LEFT JOIN orders AS o 
        ON c.user_id = o.user_id
    GROUP BY 
        c.user_id,
        c.acquisition_channel
)

SELECT 
    acquisition_channel,
    COUNT(*) AS customers,
    SUM(CASE WHEN orders_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        100.0 * SUM(CASE WHEN orders_count > 1 THEN 1 ELSE 0 END) / COUNT(*),
        1
    ) AS repeat_customer_rate,
    ROUND(AVG(customer_revenue), 2) AS avg_ltv_proxy,
    ROUND(AVG(orders_count), 2) AS avg_orders_per_customer
FROM customer_orders
GROUP BY acquisition_channel
ORDER BY repeat_customer_rate DESC;


/* ===================================================================
4. Щомісячна тенденція залучення клієнтів
Мета: побачити, скільки нових клієнтів кожен канал привів за місяць.
================================================================= */

SELECT
    strftime('%Y-%m', registration_date) AS registration_month,
    acquisition_channel,
    COUNT(user_id) AS new_customers
FROM customers
GROUP BY 
    registration_month,
    acquisition_channel
ORDER BY 
    registration_month,
    new_customers DESC;


/* ===================================================================
5. Щомісячний дохід за каналом залучення
Мета: порівняти внесок каналів у дохід з плином часу.
================================================================ */

SELECT
    strftime('%Y-%m', o.order_date) AS order_month,
    c.acquisition_channel,
    COUNT(o.order_id) AS orders,
    ROUND(SUM(o.purchase_amount), 2) AS revenue
FROM orders AS o
JOIN customers AS c 
    ON c.user_id = o.user_id
GROUP BY 
    order_month,
    c.acquisition_channel
ORDER BY 
    order_month,
    revenue DESC;


/* ===================================================================
6. Якість статусу замовлення за каналом постачання
Мета: перевірити, чи є в деяких каналах більше скасованих або неповних замовлень.
================================================================ */

SELECT
    c.acquisition_channel,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(
        100.0 * SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END) / COUNT(o.order_id),
        1
    ) AS delivered_rate,
    ROUND(
        100.0 * SUM(CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(o.order_id),
        1
    ) AS cancelled_rate
FROM orders AS o
JOIN customers AS c 
    ON c.user_id = o.user_id
GROUP BY c.acquisition_channel
ORDER BY 
    cancelled_rate DESC,
    total_orders DESC;


/* ============================================================
7. Профіль клієнта за каналом 
Мета: зрозуміти, які вікові та гендерні сегменти генерують дохід у кожному каналі залучення.
   ============================================================ */

SELECT
    c.acquisition_channel,
    CASE 
        WHEN c.age < 25 THEN '18-24'
        WHEN c.age < 35 THEN '25-34'
        WHEN c.age < 45 THEN '35-44'
        WHEN c.age < 55 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    c.gender,
    COUNT(DISTINCT c.user_id) AS customers,
    ROUND(SUM(o.purchase_amount), 2) AS revenue,
    ROUND(SUM(o.purchase_amount) / COUNT(DISTINCT c.user_id), 2) AS revenue_per_customer
FROM customers AS c
LEFT JOIN orders AS o 
    ON c.user_id = o.user_id
GROUP BY 
    c.acquisition_channel,
    age_group,
    c.gender
ORDER BY 
    c.acquisition_channel,
    revenue DESC;


/* ===================================================================
8. Остаточний рейтинг каналу
Мета: створити просту підсумкову таблицю порівняння для висновків щодо портфоліо.
================================================================ */

WITH customer_level AS (
    SELECT
        c.user_id,
        c.acquisition_channel,
        COUNT(o.order_id) AS orders_count,
        SUM(o.purchase_amount) AS customer_revenue
    FROM customers AS c
    LEFT JOIN orders AS o 
        ON c.user_id = o.user_id
    GROUP BY 
        c.user_id,
        c.acquisition_channel
),

channel_summary AS (
    SELECT
        acquisition_channel,
        COUNT(user_id) AS customers,
        SUM(orders_count) AS orders,
        ROUND(SUM(customer_revenue), 2) AS revenue,
        ROUND(AVG(customer_revenue), 2) AS revenue_per_customer,
        ROUND(AVG(orders_count), 2) AS orders_per_customer,
        ROUND(
            100.0 * SUM(CASE WHEN orders_count > 1 THEN 1 ELSE 0 END) / COUNT(user_id),
            1
        ) AS repeat_customer_rate
    FROM customer_level
    GROUP BY acquisition_channel
)

SELECT
    acquisition_channel,
    customers,
    orders,
    revenue,
    revenue_per_customer,
    orders_per_customer,
    repeat_customer_rate,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
    RANK() OVER (ORDER BY revenue_per_customer DESC) AS revenue_per_customer_rank,
    RANK() OVER (ORDER BY repeat_customer_rate DESC) AS repeat_rate_rank
FROM channel_summary
ORDER BY revenue_rank;
