-- 1. RAW TABLES DATA TYPES ---
CREATE TABLE customers_raw (
    customer_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    region VARCHAR(50),
    segment VARCHAR(50),
    status VARCHAR(30),
    signup_date DATE
);

CREATE TABLE employees_raw (
    employee_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    department VARCHAR(50),
    office_location VARCHAR(50),
    hire_date DATE,
    annual_salary DECIMAL(12,2)
);

CREATE TABLE products_raw (
    product_id INT,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(12,2)
);

CREATE TABLE orders_raw (
    order_id INT,
    order_date DATE,
    customer_id INT,
    employee_id INT,
    product_id INT,
    quantity INT,
    discount_rate DECIMAL(5,2)
);

CREATE TABLE customers_raw (
    customer_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    region VARCHAR(50),
    segment VARCHAR(50),
    status VARCHAR(30),
    signup_date DATE
);

-- (CLEANING TABLES, CHECKING FOR STANDARDIZATION, DUPLICATES, NULL VALUES AND MISSING VALLUES)

-- 2. CREATE & CLEAN CUSTOMER TABLE
CREATE TABLE customers_clean AS
SELECT DISTINCT
    customer_id,

    CONCAT(
        UPPER(LEFT(first_name,1)),
        LOWER(SUBSTRING(first_name,2))
    ) AS first_name,

    CONCAT(
        UPPER(LEFT(last_name,1)),
        LOWER(SUBSTRING(last_name,2))
    ) AS last_name,

    NULLIF(email,'') AS email,

    region,
    segment,

    CONCAT(
        UPPER(LEFT(status,1)),
        LOWER(SUBSTRING(status,2))
    ) AS status,

    signup_date

FROM customers_raw
WHERE customer_id IS NOT NULL;

-- 2. CREATE & CLEAN EMPLOYEE TABLE

CREATE TABLE employees_clean AS
SELECT DISTINCT

    employee_id,

    CONCAT(
        UPPER(LEFT(first_name,1)),
        LOWER(SUBSTRING(first_name,2))
    ) AS first_name,

    CONCAT(
        UPPER(LEFT(last_name,1)),
        LOWER(SUBSTRING(last_name,2))
    ) AS last_name,

    department,
    office_location,
    hire_date,
    annual_salary

FROM employees_raw

WHERE employee_id IS NOT NULL
  AND annual_salary > 0;
  
  
    -- 2. CREATE & CLEAN PRODUCT TABLE
  
    CREATE TABLE products_clean AS
SELECT DISTINCT
    product_id,
    product_name,
    category,
    unit_price
FROM products_raw
WHERE product_id IS NOT NULL
  AND product_name IS NOT NULL
  AND category IS NOT NULL
  AND unit_price > 0;
  
  
 -- 2. CREATE & CLEAN ORDER TABLE
 
CREATE TABLE orders_clean AS
SELECT DISTINCT
    o.order_id,
    o.order_date,
    o.customer_id,
    o.employee_id,
    o.product_id,
    o.quantity,
    o.discount_rate

FROM orders_raw o

INNER JOIN customers_clean c
    ON o.customer_id = c.customer_id

INNER JOIN employees_clean e
    ON o.employee_id = e.employee_id

INNER JOIN products_clean p
    ON o.product_id = p.product_id

WHERE o.quantity > 0
  AND o.discount_rate BETWEEN 0 AND 1;
  
  
  -- 6. GOLD VIEW FOR POWER BI
CREATE VIEW vw_sales_gold AS
SELECT
    o.order_id,
    o.order_date,
    YEAR(o.order_date) AS sales_year,
    MONTH(o.order_date) AS sales_month_number,
    MONTHNAME(o.order_date) AS sales_month,
    c.customer_id,
    CONCAT(c.first_name,' ',c.last_name) AS customer_name,
    c.region,
    c.segment,
    c.status AS customer_status,
    e.employee_id,
   CONCAT(c.first_name,' ',c.last_name) AS employee_name,
    e.department,
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    o.quantity,
    o.discount_rate,
    CAST(p.unit_price * o.quantity AS DECIMAL(12,2)) AS gross_sales,
    CAST((p.unit_price * o.quantity) * o.discount_rate AS DECIMAL(12,2)) AS discount_amount,
    CAST((p.unit_price * o.quantity) * (1 - o.discount_rate) AS DECIMAL(12,2)) AS net_sales
FROM orders_clean o
JOIN customers_clean c ON o.customer_id = c.customer_id
JOIN employees_clean e ON o.employee_id = e.employee_id
JOIN products_clean p ON o.product_id = p.product_id;

select *
from vw_sales_gold;


SELECT region, net_sales
FROM vw_sales_gold
ORDER BY region, net_sales DESC;


  
  
  
  
  -- 7. EXAMPLE ANALYTICS QUERIES
SELECT region, SUM(net_sales) AS total_sales
FROM vw_sales_gold
GROUP BY region
ORDER BY total_sales DESC;

SELECT product_name, SUM(net_sales) AS total_sales
FROM vw_sales_gold
GROUP BY product_name
ORDER BY total_sales DESC;

SELECT department, SUM(net_sales) AS total_sales
FROM vw_sales_gold
GROUP BY department
ORDER BY total_sales DESC;

SELECT category, SUM(net_sales) AS total_sales, COUNT(order_id) AS orders
FROM vw_sales_gold
GROUP BY category
ORDER BY total_sales DESC;
  
  
  SELECT COUNT(DISTINCT net_sales)
FROM vw_sales_gold;

SELECT SUM(net_sales) AS total_net_sales
FROM vw_sales_gold;

-- TOP 10 CUSTOMERS OF TOTAL NET SALES--

SELECT
    customer_id,
    customer_name,
    SUM(net_sales) AS total_net_sales
FROM vw_sales_gold
GROUP BY
    customer_id,
    customer_name
ORDER BY total_net_sales DESC
LIMIT 10;
  

  
  

  
  
  

  

  

  
  



  
