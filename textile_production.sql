-- =============================================
-- Textile Production Analysis
-- Author: [আপনার নাম]
-- Date: 2026-06-30
-- =============================================

-- ধাপ ১: ডাটাবেস তৈরি
CREATE DATABASE textile_company;
USE textile_company;

-- ধাপ ২: Production টেবিল তৈরি
CREATE TABLE production (
    id INT PRIMARY KEY,
    date DATE,
    line_no VARCHAR(20),
    product VARCHAR(50),
    quantity INT,
    shift VARCHAR(10)
);

-- ধাপ ৩: Employee টেবিল তৈরি
CREATE TABLE employee (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    line_no VARCHAR(20),
    department VARCHAR(30)
);

-- ধাপ ৪: ডাটা ঢোকানো
INSERT INTO production VALUES
(1, '2026-06-01', 'Line-1', 'T-Shirt', 500, 'Day'),
(2, '2026-06-01', 'Line-2', 'Polo', 300, 'Day'),
(3, '2026-06-01', 'Line-1', 'T-Shirt', 450, 'Night'),
(4, '2026-06-02', 'Line-1', 'T-Shirt', 480, 'Day'),
(5, '2026-06-02', 'Line-2', 'Polo', 320, 'Night'),
(6, '2026-06-03', 'Line-1', 'Jacket', 200, 'Day'),
(7, '2026-06-03', 'Line-2', 'T-Shirt', 410, 'Night'),
(8, '2026-06-04', 'Line-1', 'Polo', 350, 'Day'),
(9, '2026-06-04', 'Line-2', 'Jacket', 180, 'Night'),
(10, '2026-06-05', 'Line-1', 'T-Shirt', 520, 'Day');

INSERT INTO employee VALUES
(1, 'Rahim', 'Line-1', 'Production'),
(2, 'Karim', 'Line-2', 'Production'),
(3, 'Salam', 'Line-3', 'Production');

-- =============================================
-- রিপোর্ট ১: প্রতিটা Product-এর মোট উৎপাদন
-- =============================================
SELECT product,
       COUNT(id) AS total_orders,
       SUM(quantity) AS total_quantity,
       AVG(quantity) AS avg_quantity,
       MAX(quantity) AS highest_production,
       MIN(quantity) AS lowest_production
FROM production
GROUP BY product
ORDER BY total_quantity DESC;

-- =============================================
-- রিপোর্ট ২: প্রতিটা Line-এর Daily উৎপাদন
-- =============================================
SELECT date,
       line_no,
       SUM(quantity) AS daily_quantity,
       COUNT(id) AS total_batches
FROM production
GROUP BY date, line_no
ORDER BY date ASC, line_no ASC;

-- =============================================
-- রিপোর্ট ৩: সবচেয়ে বেশি উৎপাদনের দিন
-- =============================================
WITH daily_total AS (
    SELECT date,
           SUM(quantity) AS total_quantity
    FROM production
    GROUP BY date
)
SELECT date,
       total_quantity,
       RANK() OVER (ORDER BY total_quantity DESC) AS production_rank
FROM daily_total
ORDER BY production_rank ASC;

-- =============================================
-- রিপোর্ট ৪: প্রতিটা Line-এর Performance Ranking
-- =============================================
WITH line_performance AS (
    SELECT line_no,
           SUM(quantity) AS total_quantity,
           AVG(quantity) AS avg_quantity,
           COUNT(id) AS total_batches
    FROM production
    GROUP BY line_no
)
SELECT line_no,
       total_quantity,
       avg_quantity,
       total_batches,
       RANK() OVER (ORDER BY total_quantity DESC) AS performance_rank,
       CASE
           WHEN total_quantity >= 1500 THEN 'চমৎকার'
           WHEN total_quantity >= 1000 THEN 'ভালো'
           WHEN total_quantity >= 500 THEN 'মোটামুটি'
           ELSE 'দুর্বল'
       END AS performance_grade
FROM line_performance
ORDER BY performance_rank ASC;

-- =============================================
-- রিপোর্ট ৫: Running Total
-- =============================================
WITH daily_total AS (
    SELECT date,
           SUM(quantity) AS daily_quantity
    FROM production
    GROUP BY date
)
SELECT date,
       daily_quantity,
       SUM(daily_quantity) OVER (ORDER BY date ASC) AS running_total,
       ROUND(AVG(daily_quantity) OVER (ORDER BY date ASC), 2) AS running_avg,
       RANK() OVER (ORDER BY daily_quantity DESC) AS daily_rank
FROM daily_total
ORDER BY date ASC;