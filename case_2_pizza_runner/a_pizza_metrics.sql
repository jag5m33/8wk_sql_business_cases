SELECT * FROM pizza_names;
SELECT * FROM pizza_recipes;
SELECT * FROM customer_orders_clean;
SELECT * FROM pizza_toppings;
SELECT * FROM runners;
SELECT * FROM runner_orders_clean;

-- Q1: how many pizzas were ordered?
-- unique order ID then count how many pizzas were ordered grouped by ID
SELECT COUNT(pizza_id) FROM customer_orders_clean;

-- Q2: How many unique customer Orders were made 
-- unique order id grouped by customer_id
SELECT COUNT(order_id), customer_id FROM customer_orders_clean GROUP BY customer_id;

-- Q3: How many successful orders were delivered by each runner ?
-- CANCELLATION = NULL
WITH successful_orders AS (
	SELECT 
		c.order_id, 
		r.runner_id, 
		r.cancellation 
	FROM customer_orders_clean c JOIN runner_orders_clean r ON c.order_id = r.order_id 
	WHERE r.cancellation IS NULL
)
SELECT 
	COUNT(order_id) AS succesful_orders, 
	runner_id 
FROM successful_orders 
GROUP BY runner_id;

-- Q4: How many of each pizza type was delivered?
SELECT * FROM pizza_names;
SELECT * FROM customer_orders_clean;
SELECT * FROM runner_orders_clean;

WITH delivered_pizzas AS(
	SELECT
		c.order_id, 
		r.runner_id, 
		r.cancellation, 
		p.pizza_name
	FROM customer_orders_clean c 
	JOIN runner_orders_clean r 
	ON c.order_id = r.order_id 
	JOIN pizza_names p 
	ON c.pizza_id = p.pizza_id
	WHERE r.cancellation IS NULL
)
SELECT
	pizza_name, 
	COUNT(*) AS pizza_delivered_count
FROM delivered_pizzas 
GROUP BY pizza_name;

-- Q5: How many vedgetarian and meatlovers wre ordered by each customer?

WITH customer_delivered_pizzas AS (
  SELECT
    c.order_id, 
    c.customer_id, 
    r.runner_id, 
    r.cancellation, 
    p.pizza_name
  FROM customer_orders_clean c
  JOIN runner_orders_clean r -- Check if singular or plural in your DB
    ON c.order_id = r.order_id
  JOIN pizza_names p 
    ON c.pizza_id = p.pizza_id
  WHERE r.cancellation IS NULL
)
SELECT 
  customer_id,
  pizza_name, 
  COUNT(*) AS delivered_pizza_count
FROM customer_delivered_pizzas
GROUP BY customer_id, pizza_name
ORDER BY customer_id, pizza_name;

-- Q6: What was the maximum number of pizzas delivered in a single order?
WITH orders AS (
    SELECT 
        c.order_id,
        COUNT(c.pizza_id) AS numb_of_pizzas_ordered
    FROM customer_orders_clean c 
    JOIN runner_orders_clean r 
        ON c.order_id = r.order_id 
    WHERE r.cancellation IS NULL
    GROUP BY c.order_id
)
SELECT 
    order_id, 
    MAX(numb_of_pizzas_ordered) AS max_pizzas
FROM orders 
GROUP BY order_id 
ORDER BY max_pizzas DESC;

-- Q7: For ach customer, how many delivered pizzas had at least 1 change and how many had no changes?
SELECT 
    c.customer_id,
    SUM(CASE 
        WHEN c.exclusions IS NOT NULL OR c.extras IS NOT NULL THEN 1 
        ELSE 0 
    END) AS at_least_1_change,
    SUM(CASE 
        WHEN c.exclusions IS NULL AND c.extras IS NULL THEN 1 
        ELSE 0 
    END) AS no_changes
FROM customer_orders_clean c
JOIN runner_orders_clean r 
    ON c.order_id = r.order_id
WHERE r.cancellation IS NULL
GROUP BY c.customer_id
ORDER BY c.customer_id;

-- Q8: How many pizzas were delivered that had both exclusions and extras 
SELECT
	c.customer_id, 
	c.order_id,
	SUM(CASE
		WHEN c.exclusions IS NOT NULL AND c.extras IS NOT NULL THEN 1
		ELSE 0
		END) AS both_changed
FROM customer_orders_clean c 
JOIN runner_orders_clean r 
ON c.order_id = r.order_id
WHERE r.cancellation IS NULL
GROUP BY c.customer_id
ORDER BY both_changed DESC;

--- Q9: What was the total volume of pizzas ordered for each hour of the day?
SELECT
	strftime('%H', order_time) AS hour_of_the_day,
	COUNT(pizza_id) AS pizza_count
FROM customer_orders_clean
GROUP BY hour_of_the_day
ORDER BY hour_of_the_day;

-- Q10: What was the volume of orders for each day of the week?
SELECT
    CASE strftime('%w', order_time)
        WHEN '0' THEN 'Sunday'
        WHEN '1' THEN 'Monday'
        WHEN '2' THEN 'Tuesday'
        WHEN '3' THEN 'Wednesday'
        WHEN '4' THEN 'Thursday'
        WHEN '5' THEN 'Friday'
        WHEN '6' THEN 'Saturday'
    END AS day_of_week,
    COUNT(order_id) AS pizza_count
FROM customer_orders_clean
GROUP BY strftime('%w', order_time)
ORDER BY strftime('%w', order_time);

	
	