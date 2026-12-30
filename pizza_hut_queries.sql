-- ============================================================================
-- Pizza Hut Sales Analysis (MySQL Project)
-- Author: Anant Thakorbhai Dabhi
-- Database: pizzahut (4 tables: orders, order_details, pizzas, pizza_types)
-- ============================================================================

USE pizzahut;

-- ============================================================================
-- BASIC QUERIES (Q1 - Q5)
-- ============================================================================

-- Q1: Retrieve the total number of orders placed.
SELECT COUNT(order_id) AS Total_orders
FROM orders;

-- Q2: Calculate the total revenue generated from pizza sales.
SELECT ROUND(SUM(P.price * O.quantity), 2) AS Total_Revenue
FROM pizzas AS P
INNER JOIN order_details AS O
    ON P.pizza_id = O.Pizza_id;

-- Q3: Identify the highest-priced pizza (top 5 shown to inspect price spread).
SELECT PT.name, P.price
FROM pizza_types AS PT
INNER JOIN pizzas AS P
    ON P.pizza_type_id = PT.pizza_type_id
ORDER BY P.price DESC
LIMIT 5;

-- Q4: Identify the most common pizza size ordered.
SELECT P.size, COUNT(OD.order_Details_id) AS Order_count
FROM pizzas AS P
INNER JOIN order_details AS OD
    ON OD.pizza_id = P.pizza_id
GROUP BY P.size
ORDER BY Order_count DESC;

-- Q5: List the top 5 most ordered pizza types along with their quantities.
SELECT PT.name, SUM(OD.quantity) AS Orders_quantity
FROM pizza_types AS PT
INNER JOIN pizzas AS P
    ON P.pizza_type_id = PT.pizza_type_id
INNER JOIN order_details AS OD
    ON OD.Pizza_id = P.pizza_id
GROUP BY PT.name
ORDER BY Orders_quantity DESC
LIMIT 5;

-- ============================================================================
-- INTERMEDIATE QUERIES (Q6 - Q10)
-- ============================================================================

-- Q6: Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT PT.category, SUM(OD.quantity) AS Total_quantity
FROM pizza_types AS PT
INNER JOIN pizzas AS P
    ON P.pizza_type_id = PT.pizza_type_id
INNER JOIN order_details AS OD
    ON OD.Pizza_id = P.pizza_id
GROUP BY PT.category
ORDER BY Total_quantity DESC;

-- Q7: Determine the distribution of orders by hour of the day.
SELECT HOUR(order_time) AS Hours, COUNT(order_id) AS Total_orders
FROM orders
GROUP BY Hours;

-- Q8: Find the category-wise distribution of pizzas.
SELECT category, COUNT(name)
FROM pizza_types
GROUP BY category;

-- Q9: Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT ROUND(AVG(quantity), 0) AS avg_orders_PerDay
FROM (
    SELECT O.order_date, SUM(OD.quantity) AS quantity
    FROM orders AS O
    INNER JOIN order_details AS OD
        ON OD.order_id = O.order_id
    GROUP BY O.order_date
) AS order_quantity;

-- Q10: Determine the top 3 most ordered pizza types based on revenue.
SELECT PT.name, SUM(OD.quantity * P.price) AS Total_Revenue
FROM pizza_types AS PT
INNER JOIN pizzas AS P
    ON P.pizza_type_id = PT.pizza_type_id
INNER JOIN order_details AS OD
    ON OD.Pizza_id = P.pizza_id
GROUP BY PT.name
ORDER BY Total_Revenue DESC
LIMIT 3;

-- ============================================================================
-- ADVANCED QUERIES (Q11 - Q13)
-- ============================================================================

-- Q11: Calculate the percentage contribution of each pizza category to total revenue.
SELECT
    PT.category,
    ROUND(SUM(OD.quantity * P.price) / (
        SELECT ROUND(SUM(P.price * O.quantity), 2) AS Total_Revenue
        FROM pizzas AS P
        INNER JOIN order_details AS O
            ON P.pizza_id = O.Pizza_id
    ) * 100, 2) AS Total_Revenue
FROM pizza_types AS PT
INNER JOIN pizzas AS P
    ON P.pizza_type_id = PT.pizza_type_id
INNER JOIN order_details AS OD
    ON OD.Pizza_id = P.pizza_id
GROUP BY PT.category
ORDER BY Total_Revenue DESC;

-- Q12: Analyze the cumulative revenue generated over time.
SELECT
    order_date,
    ROUND(SUM(Revenue) OVER (ORDER BY order_date), 2) AS cum_revenue
FROM (
    SELECT O.order_date, SUM(OD.quantity * P.price) AS Revenue
    FROM orders AS O
    INNER JOIN order_details AS OD
        ON OD.order_id = O.order_id
    INNER JOIN pizzas AS P
        ON P.pizza_id = OD.Pizza_id
    GROUP BY O.order_date
) AS sales;

-- Q13: Determine the top 3 most ordered pizza types based on revenue for each pizza category.
SELECT category, name, revenue, rn
FROM (
    SELECT
        category,
        name,
        revenue,
        RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rn
    FROM (
        SELECT
            PT.category,
            PT.name,
            ROUND(SUM(OD.quantity * P.price), 2) AS Revenue
        FROM pizza_types AS PT
        INNER JOIN pizzas AS P
            ON P.pizza_type_id = PT.pizza_type_id
        INNER JOIN order_details AS OD
            ON OD.Pizza_id = P.pizza_id
        GROUP BY PT.category, PT.name
    ) AS a
) AS B
WHERE rn <= 3;
