-- =========================================================
-- PlatinumRx Data Analyst Assignment
-- Clinic Management System Queries
-- =========================================================

-- Assumed Tables:
-- clinics(cid, clinic_name, city, state, country)
-- customer(uid, name, mobile)
-- clinic_sales(oid, uid, cid, amount, datetime, sales_channel)
-- expenses(eid, cid, description, amount, datetime)


-- =========================================================
-- Q1. Find the revenue we got from each sales channel in a given year
-- Example year: 2021
-- =========================================================

SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = 2021
GROUP BY sales_channel
ORDER BY total_revenue DESC;


-- =========================================================
-- Q2. Find top 10 most valuable customers for a given year
-- =========================================================

SELECT
    c.uid,
    c.name,
    SUM(cs.amount) AS total_spent
FROM customer c
JOIN clinic_sales cs
    ON c.uid = cs.uid
WHERE EXTRACT(YEAR FROM cs.datetime) = 2021
GROUP BY c.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;


-- =========================================================
-- Q3. Find month wise revenue, expense, profit, status
--     (profitable / not-profitable) for a given year
-- =========================================================

WITH monthly_revenue AS (
    SELECT
        EXTRACT(MONTH FROM datetime) AS month_num,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE EXTRACT(YEAR FROM datetime) = 2021
    GROUP BY EXTRACT(MONTH FROM datetime)
),
monthly_expense AS (
    SELECT
        EXTRACT(MONTH FROM datetime) AS month_num,
        SUM(amount) AS expense
    FROM expenses
    WHERE EXTRACT(YEAR FROM datetime) = 2021
    GROUP BY EXTRACT(MONTH FROM datetime)
)
SELECT
    COALESCE(r.month_num, e.month_num) AS month_num,
    COALESCE(r.revenue, 0) AS revenue,
    COALESCE(e.expense, 0) AS expense,
    COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit,
    CASE
        WHEN COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) > 0 THEN 'Profitable'
        ELSE 'Not-Profitable'
    END AS status
FROM monthly_revenue r
FULL OUTER JOIN monthly_expense e
    ON r.month_num = e.month_num
ORDER BY month_num;


-- =========================================================
-- Q4. For each city find the most profitable clinic for a given month
-- Example: September 2021
-- =========================================================

WITH revenue_cte AS (
    SELECT
        cid,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE EXTRACT(YEAR FROM datetime) = 2021
      AND EXTRACT(MONTH FROM datetime) = 9
    GROUP BY cid
),
expense_cte AS (
    SELECT
        cid,
        SUM(amount) AS expense
    FROM expenses
    WHERE EXTRACT(YEAR FROM datetime) = 2021
      AND EXTRACT(MONTH FROM datetime) = 9
    GROUP BY cid
),
profit_cte AS (
    SELECT
        cl.city,
        cl.cid,
        cl.clinic_name,
        COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit
    FROM clinics cl
    LEFT JOIN revenue_cte r
        ON cl.cid = r.cid
    LEFT JOIN expense_cte e
        ON cl.cid = e.cid
),
ranked_clinics AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS profit_rank
    FROM profit_cte
)
SELECT
    city,
    cid,
    clinic_name,
    profit
FROM ranked_clinics
WHERE profit_rank = 1
ORDER BY city;


-- =========================================================
-- Q5. For each state find the second least profitable clinic for a given month
-- Example: September 2021
-- =========================================================

WITH revenue_cte AS (
    SELECT
        cid,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE EXTRACT(YEAR FROM datetime) = 2021
      AND EXTRACT(MONTH FROM datetime) = 9
    GROUP BY cid
),
expense_cte AS (
    SELECT
        cid,
        SUM(amount) AS expense
    FROM expenses
    WHERE EXTRACT(YEAR FROM datetime) = 2021
      AND EXTRACT(MONTH FROM datetime) = 9
    GROUP BY cid
),
profit_cte AS (
    SELECT
        cl.state,
        cl.cid,
        cl.clinic_name,
        COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit
    FROM clinics cl
    LEFT JOIN revenue_cte r
        ON cl.cid = r.cid
    LEFT JOIN expense_cte e
        ON cl.cid = e.cid
),
ranked_clinics AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS profit_rank
    FROM profit_cte
)
SELECT
    state,
    cid,
    clinic_name,
    profit
FROM ranked_clinics
WHERE profit_rank = 2
ORDER BY state;