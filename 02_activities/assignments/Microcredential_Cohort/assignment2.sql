/* ASSIGNMENT 2 */
--Please write responses between the QUERY # and END QUERY blocks
/* SECTION 2 */

-- COALESCE
/* 1. Our favourite manager wants a detailed long list of products, but is afraid of tables! 
We tell them, no problem! We can produce a list with all of the appropriate details. 

Using the following syntax you create our super cool and not at all needy manager a list:

SELECT 
product_name || ', ' || product_size|| ' (' || product_qty_type || ')'
FROM product


But wait! The product table has some bad data (a few NULL values). 
Find the NULLs and then using COALESCE, replace the NULL with a blank for the first column with
nulls, and 'unit' for the second column with nulls. 

**HINT**: keep the syntax the same, but edited the correct components with the string. 
The `||` values concatenate the columns into strings. 
Edit the appropriate columns -- you're making two edits -- and the NULL rows will be fixed. 
All the other rows will remain the same. */
--QUERY 1

SELECT 
product_name ||','||product_size_NoNull||' '|| '(' ||product_qty_new|| ')' AS Product_specification
From (
SELECT *
, COALESCE (product_size, ' ') As product_size_NoNull
, COALESCE (product_qty_type, 'unit') As product_qty_new
FROM product
)


--END QUERY


--Windowed Functions
/* 1. Write a query that selects from the customer_purchases table and numbers each customer’s  
visits to the farmer’s market (labeling each market date with a different number). 
Each customer’s first visit is labeled 1, second visit is labeled 2, etc. 

You can either display all rows in the customer_purchases table, with the counter changing on
each new market date for each customer, or select only the unique market dates per customer 
(without purchase details) and number those visits. 
HINT: One of these approaches uses ROW_NUMBER() and one uses DENSE_RANK(). 
Filter the visits to dates before April 29, 2022. */
--QUERY 2

SELECT
Customer_name
,MAX (Dense_Ranked_visit_time) As total_visit_inDifferentDay


FROM (
SELECT
customer_first_name || ' '||customer_last_name As customer_name
,DENSE_RANK() OVER ( PARTITION BY customer_id ORDER BY market_date ASC) as Dense_Ranked_visit_time
--,ROW_NUMBER() OVER ( PARTITION BY customer_id ORDER BY market_date ASC) as ROW_NUMBER_visit_time
,market_date
FROM (
SELECT
cp.customer_id
,market_date
, c.customer_first_name
, c.customer_last_name
FROM customer_purchases as cp
INNER JOIN customer as c
	ON cp.customer_id = c.customer_id

--ORDER BY market_date --DESC
)
WHERE market_date <= '2022-04-19'
)
GROUP BY customer_name
--END QUERY


/* 2. Reverse the numbering of the query so each customer’s most recent visit is labeled 1, 
then write another query that uses this one as a subquery (or temp table) and filters the results to 
only the customer’s most recent visit.
HINT: Do not use the previous visit dates filter. */
--QUERY 3
SELECT 
customer_name
, market_date as most_recent_visit
FROM (
SELECT
customer_first_name || ' '||customer_last_name As customer_name
, ROW_NUMBER () OVER ( PARTITION BY customer_id ORDER BY market_date DESC) as ROW_NUMBER_visit_time
,market_date
FROM (
SELECT
cp.customer_id
,market_date
, c.customer_first_name
, c.customer_last_name
FROM customer_purchases as cp
INNER JOIN customer as c
	ON cp.customer_id = c.customer_id

ORDER BY market_date DESC
) 
) as RANKED_VISIT
WHERE ROW_NUMBER_visit_time = 1



--END QUERY


/* 3. Using a COUNT() window function, include a value along with each row of the 
customer_purchases table that indicates how many different times that customer has purchased that product_id. 

You can make this a running count by including an ORDER BY within the PARTITION BY if desired.
Filter the visits to dates before April 29, 2022. */
--QUERY 4
SELECT
market_date
, customer_name
, product_name
, number_of_purchase

FROM (
SELECT *
, count (*) OVER ( PARTITION BY customer_id , number_of_purchase.product_id ) as number_of_purchase
--, p.product_name
--, p.product_id
FROM (
SELECT
cp.customer_id
,market_date
,product_id
, c.customer_first_name || ' ' || c.customer_last_name as customer_name
FROM customer_purchases as cp
INNER JOIN customer as c
	ON cp.customer_id = c.customer_id

ORDER BY product_id
) as number_of_purchase
INNER JOIN product as p
	ON number_of_purchase.product_id = p.product_id

)
Group by product_name , customer_name
Order by customer_name
--END QUERY


-- String manipulations
/* 1. Some product names in the product table have descriptions like "Jar" or "Organic". 
These are separated from the product name with a hyphen. 
Create a column using SUBSTR (and a couple of other commands) that captures these, but is otherwise NULL. 
Remove any trailing or leading whitespaces. Don't just use a case statement for each product! 

| product_name               | description |
|----------------------------|-------------|
| Habanero Peppers - Organic | Organic     |

Hint: you might need to use INSTR(product_name,'-') to find the hyphens. INSTR will help split the column. */
--QUERY 5
SELECT *

, CASE 
		WHEN instr(product_name, '-') > 0
		THEN substr (substr (product_name, instr(product_name, ' - ')), 3)
		ELSE NULL
END AS description

FROM product
--WHERE product_size REGEXP '[0 , 9]'


--END QUERY


/* 2. Filter the query to show any product_size value that contain a number with REGEXP. */
--QUERY 6

SELECT *
, product_size
FROM product
WHERE product_size REGEXP '[0-9]' 

--END QUERY


-- UNION
/* 1. Using a UNION, write a query that displays the market dates with the highest and lowest total sales.

HINT: There are a possibly a few ways to do this query, but if you're struggling, try the following: 
1) Create a CTE/Temp Table to find sales values grouped dates; 

2) Create another CTE/Temp table with a rank windowed function on the previous query to create 
"best day" and "worst day"; 

3) Query the second temp table twice, once for the best day, once for the worst day, 
with a UNION binding them. */
--QUERY 7


DROP TABLE IF EXISTS sales_grouped_dates;
CREATE TEMP TABLE IF NOT EXISTS sales_grouped_dates AS

	SELECT
    market_date
    , quantity * cost_per_quantity as total_sale

    FROM customer_purchases
	
SELECT * FROM sales_grouped_dates	

DROP TABLE IF EXISTS RANK_sales_grouped_dates;
CREATE TEMP TABLE IF NOT EXISTS RANK_sales_grouped_dates AS
	SELECT *
	,DENSE_RANK () OVER ( PARTITION BY market_date ORDER BY total_sale ASC ) as ranked_total_sale
		
	FROM sales_grouped_dates
	
	
SELECT * FROM RANK_sales_grouped_dates
SELECT *
FROM 
(
SELECT *,
CASE 
	WHEN ranked_total_sale = MIN (ranked_total_sale) OVER (PARTITION BY market_date)
	THEN "Worst Day"
	WHEN ranked_total_sale = MAX (ranked_total_sale) OVER (PARTITION BY market_date)
	THEN "BEST Day"
END AS day_performance

FROM RANK_sales_grouped_dates
)
WHERE day_performance = "Worst Day" GROUP BY market_date

UNION
SELECT *
FROM 
(
SELECT *,
CASE 
	WHEN ranked_total_sale = MIN (ranked_total_sale) OVER (PARTITION BY market_date)
	THEN "Worst Day"
	WHEN ranked_total_sale = MAX (ranked_total_sale) OVER (PARTITION BY market_date)
	THEN "BEST Day"
END AS day_performance

FROM RANK_sales_grouped_dates
)
WHERE day_performance = "BEST Day" GROUP BY market_date
	
--END QUERY



/********************************************************SECTION 3 *******************************************************/

-- Cross Join
/*1. Suppose every vendor in the `vendor_inventory` table had 5 of each of their products to sell to **every** 
customer on record. How much money would each vendor make per product? 
Show this by vendor_name and product name, rather than using the IDs.

HINT: Be sure you select only relevant columns and rows. 
Remember, CROSS JOIN will explode your table rows, so CROSS JOIN should likely be a subquery. 
Think a bit about the row counts: how many distinct vendors, product names are there (x)?
How many customers are there (y). 
Before your final group by you should have the product of those two queries (x*y).  */
--QUERY 8
--SELECT * FROM customer
SELECT DISTINCT
vendor_name
, product_name
, the_price_of_five_product
, SUM (the_price_of_five_product) OVER (PARTITION BY vendor_name , product_name) as money_per_five_product_to_every_customer

FROM(
SELECT
v.vendor_name
, product_name
, the_price_of_five_product
, customer_first_name || ' ' || customer_last_name as customer_name
FROM
(
SELECT 
--vi.product_id, 
vendor_id,
5 * original_price as the_price_of_five_product
,p.product_name
FROM vendor_inventory as vi
INNER JOIN product as p
ON p.product_id = vi.product_id
GROUP BY product_name
) as five_product_sale
INNER JOIN vendor as v
	ON v.vendor_id = five_product_sale.vendor_id
	
CROSS JOIN customer
)

--END QUERY


-- INSERT
/*1.  Create a new table "product_units". 
This table will contain only products where the `product_qty_type = 'unit'`. 
It should use all of the columns from the product table, as well as a new column for the `CURRENT_TIMESTAMP`.  
Name the timestamp column `snapshot_timestamp`. */
--QUERY 9

DROP TABLE IF EXISTS product_units;
CREATE TEMP TABLE IF NOT EXISTS product_units AS
SELECT *
, DATETIME ( CURRENT_TIMESTAMP, '-4 hours')  AS snapshot_timestamp  --based on our time zone
FROM product
WHERE product_qty_type = 'unit'




--END QUERY


/*2. Using `INSERT`, add a new row to the product_units table (with an updated timestamp). 
This can be any product you desire (e.g. add another record for Apple Pie). */
--QUERY 10
INSERT INTO product_units
VALUES ( 24, 'Cherry Pie','10"',3 , 'unit', DATETIME ( CURRENT_TIMESTAMP, '-4 hours'));



--END QUERY


-- DELETE
/* 1. Delete the older record for whatever product you added. 

HINT: If you don't specify a WHERE clause, you are going to have a bad time.*/
--QUERY 11
DELETE FROM product_units

WHERE product_id = 24 



--END QUERY


-- UPDATE
/* 1.We want to add the current_quantity to the product_units table. 
First, add a new column, current_quantity to the table using the following syntax.

ALTER TABLE product_units
ADD current_quantity INT;

Then, using UPDATE, change the current_quantity equal to the last quantity value from the vendor_inventory details.

HINT: This one is pretty hard. 
First, determine how to get the "last" quantity per product. 
Second, coalesce null values to 0 (if you don't have null values, figure out how to rearrange your query so you do.) 
Third, SET current_quantity = (...your select statement...), remembering that WHERE can only accommodate one column. 
Finally, make sure you have a WHERE statement to update the right row, 
	you'll need to use product_units.product_id to refer to the correct row within the product_units table. 
When you have all of these components, you can run the update statement. */
--QUERY 12

ALTER TABLE product_units
ADD current_quantity INT

UPDATE product_units 
SET current_quantity = COALESCE ((
SELECT latest_quantity 


FROM (
SELECT
market_date
, pu.product_id
, latest_quantity
FROM 
(
SELECT
market_date
, product_id
, quantity as latest_quantity
FROM 
(
SELECT 
market_date
,product_id
,quantity
, RANK () OVER (PARTITION BY product_id ORDER BY market_date DESC) as RANKED_quantity
FROM (
SELECT 
market_date
, product_id
, quantity
FROM vendor_inventory
)
)
WHERE RANKED_quantity = 1
) as latest_qty_table
FULL JOIN product_units as pu
	ON pu.product_id = latest_qty_table.product_id
) as inner_tbl
WHERE product_units.product_id = inner_tbl.product_id
)
, 0)
--END QUERY