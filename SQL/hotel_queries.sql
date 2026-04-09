-- =========================================================
-- PlatinumRx Data Analyst Assignment
-- Hotel Management System Queries
-- =========================================================

-- Assumed Tables:
-- users(user_id, name, phone_number, mail_id, billing_address)
-- bookings(booking_id, booking_date, room_no, user_id)
-- booking_commercials(id, booking_id, bill_id, bill_date, item_id, item_quantity)
-- items(item_id, item_name, item_rate)


-- =========================================================
-- Q1. For every user in the system, get the user_id and last booked room_no
-- =========================================================

WITH ranked_bookings AS (
    SELECT
        user_id,
        room_no,
        booking_date,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) AS rn
    FROM bookings
)
SELECT
    user_id,
    room_no AS last_booked_room_no
FROM ranked_bookings
WHERE rn = 1;


-- =========================================================
-- Q2. Get booking_id and total billing amount of every booking created in November, 2021
-- =========================================================

SELECT
    b.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc
    ON b.booking_id = bc.booking_id
JOIN items i
    ON bc.item_id = i.item_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date < '2021-12-01'
GROUP BY b.booking_id
ORDER BY b.booking_id;


-- =========================================================
-- Q3. Get bill_id and bill amount of all the bills raised in October, 2021
--     having bill amount > 1000
-- =========================================================

SELECT
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i
    ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000
ORDER BY bill_amount DESC;


-- =========================================================
-- Q4. Determine the most ordered and least ordered item of each month of year 2021
-- =========================================================

WITH monthly_item_orders AS (
    SELECT
        EXTRACT(MONTH FROM bc.bill_date) AS month_num,
        i.item_id,
        i.item_name,
        SUM(bc.item_quantity) AS total_quantity
    FROM booking_commercials bc
    JOIN items i
        ON bc.item_id = i.item_id
    WHERE EXTRACT(YEAR FROM bc.bill_date) = 2021
    GROUP BY EXTRACT(MONTH FROM bc.bill_date), i.item_id, i.item_name
),
ranked_items AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY month_num ORDER BY total_quantity DESC) AS most_rank,
        RANK() OVER (PARTITION BY month_num ORDER BY total_quantity ASC) AS least_rank
    FROM monthly_item_orders
)
SELECT
    month_num,
    item_id,
    item_name,
    total_quantity,
    CASE
        WHEN most_rank = 1 THEN 'Most Ordered'
        WHEN least_rank = 1 THEN 'Least Ordered'
    END AS order_status
FROM ranked_items
WHERE most_rank = 1 OR least_rank = 1
ORDER BY month_num, order_status DESC, total_quantity DESC;


-- =========================================================
-- Q5. Find the customers with the second highest bill value of each month of year 2021
-- =========================================================

WITH bill_totals AS (
    SELECT
        EXTRACT(MONTH FROM bc.bill_date) AS month_num,
        b.user_id,
        bc.bill_id,
        SUM(bc.item_quantity * i.item_rate) AS total_bill
    FROM booking_commercials bc
    JOIN bookings b
        ON bc.booking_id = b.booking_id
    JOIN items i
        ON bc.item_id = i.item_id
    WHERE EXTRACT(YEAR FROM bc.bill_date) = 2021
    GROUP BY EXTRACT(MONTH FROM bc.bill_date), b.user_id, bc.bill_id
),
ranked_bills AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY month_num ORDER BY total_bill DESC) AS bill_rank
    FROM bill_totals
)
SELECT
    month_num,
    user_id,
    bill_id,
    total_bill
FROM ranked_bills
WHERE bill_rank = 2
ORDER BY month_num, total_bill DESC;