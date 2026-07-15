--1
create database ecommerce;
use ecommerce 
go
--2create table
--3insert
--4 show table
CREATE TABLE GoldMembers (
    userid VARCHAR(20),
    signup_date DATE
);

INSERT INTO GoldMembers
VALUES
('John','2017-09-22'),
('Mary','2017-04-21');

CREATE TABLE Users (
    userid VARCHAR(20),
    signup_date DATE
);

INSERT INTO Users
VALUES
('John','2014-09-02'),
('Michel','2015-01-15'),
('Mary','2014-04-11');
CREATE TABLE Product (
    product_id INT,
    product_name VARCHAR(20),
    price INT
);

INSERT INTO Product
VALUES
(1,'Mobile',980),
(2,'Ipad',870),
(3,'Laptop',330);
CREATE TABLE Sales (
    userid VARCHAR(20),
    created_date DATE,
    product_id INT
);

INSERT INTO Sales
VALUES
('John','2017-04-19',2),
('Mary','2019-12-18',1),
('Michel','2020-07-20',3),
('John','2019-10-23',2),
('John','2018-03-19',3),
('Mary','2016-12-20',2),
('John','2016-11-09',1),
('John','2016-05-20',3),
('Michel','2017-09-24',1),
('John','2017-03-11',2),
('John','2016-03-11',1),
('Mary','2016-11-10',1),
('Mary','2017-12-07',2);
USE ecommerce;
GO
--5.Count all the records of all four tables using single query
SELECT 'GoldMembers' AS Table_Name, COUNT(*) AS Total_Records
FROM GoldMembers

UNION ALL

SELECT 'Users', COUNT(*)
FROM Users

UNION ALL

SELECT 'Product', COUNT(*)
FROM Product

UNION ALL

SELECT 'Sales', COUNT(*)
FROM Sales;
--6.What is the total amount each customer spent on ecommerce company
SELECT
    s.userid,
    SUM(p.price) AS total_amount_spent
FROM Sales s
JOIN Product p
    ON s.product_id = p.product_id
GROUP BY s.userid;
--7
select distinct created_date as date,userid as name from sales;
--8.Find the first product purchased by each customer using 3 tables(users, sales, product)
USE ecommerce;
GO

WITH cte AS
(
    SELECT
        u.userid,
        s.created_date,
        p.product_name,
        ROW_NUMBER() OVER
        (
            PARTITION BY u.userid
            ORDER BY s.created_date
        ) AS rn
    FROM Users u
    JOIN Sales s
        ON u.userid = s.userid
    JOIN Product p
        ON s.product_id = p.product_id
)

SELECT
    userid,
    product_name,
    created_date
FROM cte
WHERE rn = 1;
--9.What is the most purchased item of each customer and how many times the customer has purchased it output should have 2 columns count of the items as item_count and customer name
USE ecommerce;
GO

WITH cte AS
(
    SELECT
        userid,
        COUNT(product_id) AS item_count,
        ROW_NUMBER() OVER
        (
            PARTITION BY userid
            ORDER BY COUNT(product_id) DESC
        ) AS rn
    FROM Sales
    GROUP BY userid, product_id
)

SELECT
    userid AS customer_name,
    item_count
FROM cte
WHERE rn = 1;
--10.Find out the customer who is not the gold_member_user 
USE ecommerce;
GO

SELECT u.userid
FROM Users u
LEFT JOIN GoldMembers g
    ON u.userid = g.userid
WHERE g.userid IS NULL;
--11.What is the amount spent by each customer when he was the gold_member order by user
USE ecommerce;
GO

SELECT
    g.userid,
    SUM(p.price) AS amount_spent
FROM GoldMembers g
JOIN Sales s
    ON g.userid = s.userid
JOIN Product p
    ON s.product_id = p.product_id
WHERE s.created_date >= g.signup_date
GROUP BY g.userid
ORDER BY g.userid;
--12.Find the Customers names whose name starts with M
SELECT userid
FROM Users
WHERE userid LIKE 'M%';

SELECT DISTINCT userid
FROM Sales;
--15.Change the Column value product_name – Ipad to Iphone from product table
UPDATE Product
SET product_name = 'Iphone'
WHERE product_name = 'Ipad';
SELECT *
FROM Product;
--16.Change the table name of gold_member_users to gold_membership_users
EXEC sp_rename 'GoldMembers', 'gold_membership_users';
select * from gold_membership_users;

--17.Create a new column  as Status in the table crate above gold_membership_users  the Status values should be 2 Yes and No if the user is gold member, then status should be Yes else No.
ALTER TABLE Users
ADD Status VARCHAR(3);

UPDATE Users
SET Status = CASE
                WHEN userid IN (SELECT userid FROM gold_membership_users)
                THEN 'Yes'
                ELSE 'No'
             END;
SELECT *
FROM gold_membership_users;

--18.Delete the users_ids 1,2 from users table and roll the back changes once both the rows are deleted one by one mention the result when performed roll back
BEGIN TRANSACTION;

DELETE FROM Users
WHERE userid = 'John';

DELETE FROM Users
WHERE userid = 'Michel';

-- Check the data after deletion
SELECT * FROM Users;

ROLLBACK;
-- Check the data after rollback
SELECT * FROM Users;

--19.Insert one more record as same (3,'Laptop',330) as product table
INSERT INTO Product (product_id, product_name, price)
VALUES (3, 'Laptop', 330);
--20.Write a query to find the duplicates in product table
SELECT
    product_id,
    product_name,
    price,
    COUNT(*) AS duplicate_count
FROM Product
GROUP BY
    product_id,
    product_name,
    price
HAVING COUNT(*) > 1;

--2
CREATE TABLE product_details
(
    sell_date DATE,
    product VARCHAR(50)
);
INSERT INTO product_details
VALUES
('2020-05-30', 'Headphones'),
('2020-06-01', 'Pencil'),
('2020-06-02', 'Mask'),
('2020-05-30', 'Basketball'),
('2020-06-01', 'Book'),
('2020-06-02', ' Mask '),
('2020-05-30', 'T-Shirt');
SELECT
    sell_date,
    STRING_AGG(product, ', ') AS product
FROM(
    SELECT DISTINCT
        sell_date,
        TRIM(product) AS product
    FROM product_details) t
GROUP BY sell_date
ORDER BY sell_date;

--3. Find the total salary of each department
CREATE TABLE dept_tbl
(
    id_deptname VARCHAR(30),
    emp_name VARCHAR(30),
    salary INT
);
INSERT INTO dept_tbl
VALUES
('1111-MATH', 'RAHUL', 10000),
('1111-MATH', 'RAKESH', 20000),
('2222-SCIENCE', 'AKASH', 10000),
('222-SCIENCE', 'ANDREW', 10000),
('22-CHEM', 'ANKIT', 25000),
('3333-CHEM', 'SONIKA', 12000),
('4444-BIO', 'HITESH', 2300),
('44-BIO', 'AKSHAY', 10000);

SELECT
    RIGHT(id_deptname, LEN(id_deptname) - CHARINDEX('-', id_deptname)) AS department,
    SUM(salary) AS total_salary
FROM dept_tbl
GROUP BY
    RIGHT(id_deptname, LEN(id_deptname) - CHARINDEX('-', id_deptname))
ORDER BY department;

--4.Write a query to find gmail accounts with latest and first signup date and difference between both the dates and also write the query to replace null value with ‘1970-01-01’
CREATE TABLE email_signup
(
    id INT,
    email_id VARCHAR(100),
    signup_date DATE
);
INSERT INTO email_signup
VALUES
(1, 'Rajesh@Gmail.com', '2022-02-01'),
(2, 'Rakesh_gmail@rediffmail.com', '2023-01-22'),
(3, 'Hitest@Gmail.com', '2020-09-08'),
(4, 'Salil@Gmmail.com', '2019-07-05'),
(5, 'Himanshu@Yahoo.com', '2023-05-09'),
(6, 'Hitesh@Twitter.com', '2015-01-01'),
(7, 'Rakesh@facebook.com', NULL);
SELECT
    MIN(signup_date) AS first_signup_date,
    MAX(signup_date) AS latest_signup_date,
    DATEDIFF(DAY,
             MIN(signup_date),
             MAX(signup_date)) AS difference_in_days
FROM email_signup
WHERE email_id LIKE '%@gmail.com';

--5) Solve the below questions by creating below mentioned tables and adding the given dataset.
--Hint: Solve using the Window Functions
--5)	create a table named sales_data with columns: productid, sale_date, and  quantity_sold.
CREATE TABLE sales_data
(
    productid INT,
    sale_date DATE,
    quantity_sold INT
);
INSERT INTO sales_data
VALUES
(1, '2022-01-01', 20),
(2, '2022-01-01', 15),
(1, '2022-01-02', 10),
(2, '2022-01-02', 25),
(1, '2022-01-03', 30),
(2, '2022-01-03', 18),
(1, '2022-01-04', 12),
(2, '2022-01-04', 22);

SELECT
    productid,
    sale_date,
    quantity_sold,
    RANK() OVER (
        PARTITION BY productid
        ORDER BY sale_date DESC
    ) AS rnk
FROM sales_data;
--5)	Retrieve the quantity_sold value from a previous row and compare the quantity_sold.
SELECT
    productid,
    sale_date,
    quantity_sold,
    LAG(quantity_sold) OVER
    (
        PARTITION BY productid
        ORDER BY sale_date
    ) AS previous_quantity
FROM sales_data;

--5)	Partition based on product_id and return the first and last values in ordered set.
SELECT
    productid,
    sale_date,
    quantity_sold,
    FIRST_VALUE(quantity_sold) OVER
    (
        PARTITION BY productid
        ORDER BY sale_date
    ) AS first_quantity,
    LAST_VALUE(quantity_sold) OVER
    (
        PARTITION BY productid
        ORDER BY sale_date
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
    ) AS last_quantity
FROM sales_data;