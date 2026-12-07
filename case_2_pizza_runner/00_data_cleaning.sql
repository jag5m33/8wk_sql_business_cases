-- PRINT OUT ALL TABLES:
SELECT * FROM pizza_names;
SELECT * FROM pizza_recipes;
SELECT * FROM customer_orders_clean;
SELECT * FROM pizza_toppings;
SELECT * FROM runners;
SELECT * FROM runner_orders_clean;

-- CLEAN THE CUSTOMER_ORDERS TABLE 
SELECT DISTINCT exclusions FROM customer_orders;
-- contains null

SELECT DISTINCT extras FROM customer_orders; 
-- contains string null and normal null 

-- FIX TABLE 
DROP TABLE IF EXISTS customer_orders_clean;

CREATE TABLE customer_orders_clean AS 
SELECT
	order_id,
	customer_id, 
	pizza_id, 
	-- keep value as value, unless its a blank, enclosed in quotes (string) or string null then convert to NULL
	CASE WHEN exclusions IN ('', 'null') THEN NULL ELSE exclusions END AS exclusions,
	CASE WHEN extras IN ('', 'null') THEN NULL ELSE extras END AS extras, 
	order_time
FROM customer_orders;

SELECT * FROM customer_orders_clean;


-- CLEAN UP RUNNER ORDERS: pick up time, distance, duration, cancellation
SELECT * FROM runner_orders;
DROP TABLE IF EXISTS runner_orders_clean;

CREATE TABLE runner_orders_clean AS
SELECT 
	order_id,
	runner_id, 
	CASE WHEN pickup_time IN ('null', '') THEN NULL ELSE pickup_time END AS pickup_time, 
	CASE WHEN distance IN ('null', '') THEN NULL ELSE CAST(TRIM(REPLACE(distance, 'km', '')) AS REAL) END AS distance,
	CASE WHEN duration IN ('null', '') THEN NULL 
		ELSE CAST(TRIM(REPLACE(REPLACE(REPLACE(duration, 'minutes', ''), 'minute', ''), 'mins', '')) AS INTEGER)
		END AS duration,
	CASE WHEN cancellation IN ('null', '') THEN NULL ELSE cancellation END AS cancellation
FROM runner_orders;

SELECT * FROM runner_orders_clean;

	