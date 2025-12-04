--Q6.Create a database named ECommerceDB and perform the following
--tasks:

--1. Create the following tables with appropriate data types and constraints:
create table categories (
  	categoryID int primary key,
	categoryName varchar(50) not null unique 
);

create table products(
	ProductID INT PRIMARY KEY,
	ProductName VARCHAR(100) NOT NULL UNIQUE,
	CategoryID INT references Categories,
	Price numeric(10,2) NOT NULL,
	StockQuantity INT
);

create table customers(
	CustomerID INT PRIMARY KEY,
	CustomerName VARCHAR(100) NOT NULL,
	Email VARCHAR(100) UNIQUE,
	JoinDate DATE
);

create table orders(
	OrderID INT PRIMARY KEY,
	CustomerID INT references Customers,
	OrderDate DATE NOT NULL,
	TotalAmount DECIMAL(10,2)
);

--Insert the following records into each table
insert into categories (CategoryID, CategoryName )
		    values ( 1, 'Electronics'),
					( 2, 'Books'),
					( 3, 'Home Goods'),
					( 4, 'Apparel');

insert into Products (ProductID ,ProductName, CategoryID, Price, StockQuantity  )
		    values ( 101 ,'Laptop Pro', 1, 1200.00, 50),
					( 102 ,'SQL Handbook' ,2 ,45.50, 200),
					( 103 ,'Smart Speaker', 1, 99.99, 150),
					(104,' Coffee Maker', 3, 75.00 ,80),
					(105,' Novel : TheGreat SQL',2, 25.00, 120),			
					(106,' Wireless Earbuds',1, 150.00, 100),
					(107 ,'Blender X', 3, 120.00 ,60),
					(108 ,'T-Shirt Casual', 4, 20.00, 300);

insert into customers (CustomerID, CustomerName ,Email, JoinDate)
			values (1, 'Alice Wonderland ', 'alice@example.com', '2023-01-10'
),
					(2 ,'Bob the Builder',' bob@example.com', '2022-11-25'
),
					(3, 'Charlie Chaplin', 'charlie@example.com', '2023-03-01'
),
					(4 ,'Diana Prince', 'diana@example.com', '2021-04-26'
);

insert into orders (OrderID ,CustomerID, OrderDate, TotalAmount)
	values(1001, 1, '2023-04-26' ,1245.50
),
		  (1002, 2, '2023-10-12' ,99.99
),
		  (1003, 1, '2023-07-01' ,145.00
),
		  (1004 ,3, '2023-01-14', 150.00
),
		  (1005 ,2, '2023-09-24', 120.00
),
		  (1006 ,1 ,'2023-06-19', 20.00
);

select * from products
select * from category

--Q7
SELECT
    c.CustomerName,
    c.Email,
    COALESCE(COUNT(o.OrderID), 0) AS TotalNumberofOrders
FROM
    Customers c
LEFT JOIN
    Orders o ON c.CustomerID = o.CustomerID
GROUP BY
    c.CustomerID, c.CustomerName, c.Email
ORDER BY
    c.CustomerName;

--Question 8 : Retrieve Product Information with Category: Write a SQL query to
--display the ProductName, Price, StockQuantity, and CategoryName for all
--products. Order the results by CategoryName and then ProductName alphabetically.

select p.stockquantity  ,p.productname, p.price, c.categoryname 
from products p
join categories c on p.categoryid = c.categoryid
order by categoryname , productname

--Q9 Question 9 : Write a SQL query that uses a Common Table Expression (CTE) and a
--Window Function (specifically ROW_NUMBER() or RANK()) to display the
--CategoryName, ProductName, and Price for the top 2 most expensive products in
--each CategoryName

WITH RankedProducts AS (
    SELECT
        c.CategoryName,
        p.ProductName,
        p.Price,
        ROW_NUMBER() OVER (PARTITION BY c.CategoryName ORDER BY p.Price DESC) as rn
    FROM
        Categories c
    JOIN
        Products p ON c.CategoryID = p.CategoryID
)
SELECT
    CategoryName,
    ProductName,
    Price
FROM
    RankedProducts
WHERE
    rn <= 2
ORDER BY
    CategoryName, Price DESC;

--q10

--. Identify the top 5 customers based on the total amount they’ve spent. Include customer
name, email, and total amount spent.
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    SUM(p.amount) AS total_amount_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY total_amount_spent DESC
LIMIT 5;

--2. Which 3 movie categories have the highest rental counts? Display the category name
--and number of times movies from that category were rented.

SELECT 
    cat.name AS category_name,
    COUNT(r.rental_id) AS rental_count
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film_category fc ON i.film_id = fc.film_id
JOIN category cat ON fc.category_id = cat.category_id
GROUP BY cat.category_id
ORDER BY rental_count DESC
LIMIT 3;

--3. Calculate how many films are available at each store and how many of those have
--never been rented
SELECT 
    s.store_id,
    COUNT(i.inventory_id) AS total_films
FROM store s
JOIN inventory i ON s.store_id = i.store_id
GROUP BY s.store_id;

--4. Show the total revenue per month for the year 2023 to analyze business seasonality.

SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS month,
    SUM(p.amount) AS total_revenue
FROM payment p
WHERE YEAR(p.payment_date) = 2023
GROUP BY month
ORDER BY month;



--5. Identify customers who have rented more than 10 times in the last 6 months.
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(r.rental_id) AS rental_count
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
WHERE r.rental_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
GROUP BY c.customer_id
HAVING rental_count > 10
ORDER BY rental_count DESC;
