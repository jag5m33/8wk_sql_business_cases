-- check all tables were correctly formed and made --

SELECT * FROM sales;
SELECT * FROM menu;
SELECT * FROM members;

-- Q1 : What is the total amount each customer spent at the restaurant? --

SELECT s.customer_id, SUM(m.price) AS total_sales_per_customer FROM sales s JOIN menu m ON s.product_id = m.product_id GROUP BY s.customer_id ;

-- Q2 : How many days has each customer visited the restaurant? --
SELECT customer_id,  COUNT(DISTINCT(order_date)) AS no_of_days FROM sales GROUP BY customer_id;

-- Q3 : What was the first item from the menu purchased by each customer?
WITH First_Item_Cust AS (
	SELECT 
		s.customer_id,
		s.order_date, 
		s.product_id,
		m.product_name,
		RANK() OVER (PARTITION BY s.customer_id ORDER BY s.order_date ASC) AS rnk
	FROM sales s JOIN menu m ON s.product_id = m.product_id
)
SELECT * FROM First_Item_Cust WHERE rnk = 1 GROUP BY customer_id ;

-- Q4 : What is the most purchased item on the menu and how many times was it purchased by all customers?

WITH purchases AS(
	SELECT 
		COUNT(*) AS total_purchases,
		s.customer_id,
		s.product_id, 
		m.product_name 
	FROM sales s JOIN menu m ON s.product_id = m.product_id 
	GROUP BY s.product_id
)
SELECT total_purchases, product_name FROM purchases ORDER BY total_purchases DESC;

-- Q5: Which item was the most popular for each customer?

WITH purchases AS(
	SELECT 
		s.customer_id,
		s.product_id, 
		m.product_name,
		COUNT(*) AS total_purchases
	FROM sales s JOIN menu m ON s.product_id = m.product_id 
	GROUP BY s.product_id, s.customer_id 
)
SELECT MAX(total_purchases), product_name, customer_id FROM purchases GROUP BY customer_id ORDER BY total_purchases DESC;

-- Q6: Which item was purchased first by the customer after they became a member?

WITH dates AS(
	SELECT 
		s.product_id, 
		men.product_name, 
		mem.customer_id, 
		mem.join_date AS join_date,
		s.order_date AS order_date
	FROM sales s JOIN menu men ON s.product_id = men.product_id JOIN members mem ON s.customer_id = mem.customer_id
),
ranked_list AS(
	SELECT 
		*, 
		RANK() OVER(PARTITION BY customer_id ORDER BY order_date DESC) AS rnk 
	FROM dates 
	WHERE order_date > join_date
)
SELECT * FROM ranked_list WHERE rnk = 1;

-- Q7: Which item was purchased just before the customer became a member?
WITH dates AS(
	SELECT 
		s.product_id, 
		men.product_name, 
		mem.customer_id, 
		mem.join_date AS join_date,
		s.order_date AS order_date
	FROM sales s JOIN menu men ON s.product_id = men.product_id JOIN members mem ON s.customer_id = mem.customer_id
),
ranked_list AS(
	SELECT 
		*, 
		RANK() OVER(PARTITION BY customer_id ORDER BY order_date DESC) AS rnk 
	FROM dates 
	WHERE order_date < join_date
)
SELECT * FROM ranked_list WHERE rnk = 1;

-- Q8: What is the total items and amount spent for each member before they became a member?

WITH alls AS(
	SELECT 
		men.price,
		men.product_id, 
		men.product_name, 
		s.customer_id, 
		s.order_date AS order_date, 
		s.product_id, 
		mem.join_date AS join_date
	FROM sales s JOIN members mem ON s.customer_id = mem.customer_id JOIN menu men ON s.product_id = men.product_id
	WHERE join_Date < order_date
)
SELECT
	SUM(price) OVER (PARTITION BY customer_id) AS total_spend,
	COUNT(product_id) AS total_items,
	customer_id 
FROM alls
GROUP BY customer_id ;

-- Q9: If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?

WITH alls AS (
    SELECT 
        men.price,
        men.product_id, 
        men.product_name, 
        s.customer_id, 
        s.order_date
    FROM sales s 
    JOIN menu men ON s.product_id = men.product_id
),
scoring AS (
    SELECT
        product_id, 
        product_name, 
        customer_id, 
        CASE 
            WHEN product_name = 'sushi' THEN ROUND(price * 20)
            ELSE ROUND(price * 10)
        END AS points
    FROM alls
)
SELECT 
    customer_id, 
    SUM(points) AS total_points_per_customer 
FROM scoring 
GROUP BY customer_id;

-- Q10: In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?

WITH alls AS (
    SELECT 
        men.price,
        men.product_id, 
        men.product_name, 
        s.customer_id, 
        s.order_date, 
        mem.join_date
    FROM sales s 
    JOIN members mem ON s.customer_id = mem.customer_id 
    JOIN menu men ON s.product_id = men.product_id
),
scoring AS (
    SELECT
        customer_id, 
        CASE 
            WHEN order_date > join_date THEN ROUND(price * 10 * 2)
            WHEN product_name = 'sushi' AND order_date > join_date 
                THEN ROUND(price * 20)
            ELSE ROUND(price * 10)
        END AS points
    FROM alls
)
SELECT 
    customer_id, 
    SUM(points) AS total_points_per_customer 
FROM scoring 
GROUP BY customer_id;





