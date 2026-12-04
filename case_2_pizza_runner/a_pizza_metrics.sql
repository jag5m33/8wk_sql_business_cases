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



