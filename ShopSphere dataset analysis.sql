'--After clean the dataset by using the pandas library 
-- we import the clean dataset into the sql server by using 
    IMPORT FLATFILE:-
        - TO acheive this Right click on database which we created 
        - Then click Task in that click the 'IMPORT FLATFILE'
        -Later choose the file path and modify the datatypes as per need.
'


use ShopSphere
-- After the import from flatfile checking the tables 
select * from [dbo].[customers]
select * from [dbo].[deliveries]
select * from [dbo].[order_details]
select * from [dbo].[orders]
select * from [dbo].[payments]
select * from [dbo].[products]
select * from  [dbo].[returns]


-- Adding the primary key to Customer Table
ALTER TABLE customers ADD CONSTRAINT pk_customers primary key (Customer_id);


-- Adding the primary key to Orders Table
ALTER TABLE orders ADD CONSTRAINT pk_orders primary key (Order_id);

-- Adding the primary key to products Table 
ALTER TABLE products
ADD CONSTRAINT PK_Products
PRIMARY KEY (Product_ID);


--- Adding the primary key to order_details table

ALTER TABLE order_details
ADD CONSTRAINT PK_Order_Details
PRIMARY KEY (Order_Detail_ID);

--Checking the duplicates for the order_Details
SELECT [Order_Detail_ID] ,
    COUNT(*) AS Duplicate_Count
FROM [dbo].[order_details]
GROUP BY Order_Detail_ID
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

-- Delete the duplicates of order_details 
WITH DuplicateRows AS
(
    SELECT *,
           ROW_NUMBER() OVER
           (
               PARTITION BY
                   Order_Detail_ID,
                   Order_ID,
                   Product_ID,
                   Quantity,
                   Discount_Percent
               ORDER BY Order_Detail_ID
           ) AS rn
    FROM Order_Details
)
DELETE FROM DuplicateRows
WHERE rn > 1;


-- Adding the primary key to payments 
ALTER TABLE payments
ADD CONSTRAINT PK_Payments
PRIMARY KEY (Payment_ID);

--  Adding the primary key to Deliveries Table
ALTER TABLE deliveries
ADD CONSTRAINT PK_Deliveries
PRIMARY KEY (Delivery_ID);


--  Adding the primary key to Returns table 
ALTER TABLE Returns
ADD CONSTRAINT PK_Returns
PRIMARY KEY (Return_ID);



-- Connecting the relationship to the table 

-- connecting the relationship (Order table) to (Customer)
alter table orders add constraint fk_order_customer
foreign key (Customer_ID) references customers(Customer_ID);


-- connecting the relationship (Order table) to (Payments)
alter table orders add constraint fk_order_payments 
foreign key (Payment_ID) references payments(Payment_ID);


-- connecting the relationship (Order table) to (Deliveries table)
alter table orders add constraint fk_orders_delivers 
foreign key (Delivery_ID) references deliveries (Delivery_ID);



-- connecting the relationship (Order_Details  table) to (Orders)
alter table order_details add constraint fk_order_Details 
foreign key (Order_ID) references orders(Order_ID)



-- connecting the relationship (Order_Details  table) to (Products)
alter table order_details add constraint fk_order_detail_products 
foreign key (Product_ID) references products(Product_ID) 



-- connecting the relationship (Deliveries table) to (orders_table)
alter table deliveries add constraint fk_delivery_orders 
foreign key (Order_ID) references orders(Order_ID) 



-- connecting the relationship (Returns  table) to (Orders)
alter table returns add constraint fk_return_orders
foreign key (Order_ID) references orders(Order_ID)


-- CHECKING The wheter the primary key assign to all table or not 
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_TYPE = 'PRIMARY KEY'
ORDER BY TABLE_NAME;


--- CHECKING THE whether the foreign key relationship  is assign particulars tables

SELECT
    fk.name AS Foreign_Key,
    OBJECT_NAME(fk.parent_object_id) AS Child_Table,
    OBJECT_NAME(fk.referenced_object_id) AS Parent_Table
FROM sys.foreign_keys fk
ORDER BY Child_Table;


--Checking the all the Tables number of records 

SELECT COUNT(*) AS Total_Customers
FROM customers;

SELECT COUNT(*) AS Total_Products
FROM products;

SELECT COUNT(*) AS Total_Orders
FROM orders;

SELECT COUNT(*) AS Total_Order_Details
FROM order_details;

SELECT COUNT(*) AS Total_Payments
FROM payments;

SELECT COUNT(*) AS Total_Deliveries
FROM deliveries;

SELECT COUNT(*) AS Total_Returns
FROM returns;

--- Performing the some methods of based on business requirement 

---How many orders are there for each Order_Status
select Order_Status,count(Order_ID) as NO_OF_ORDERS
from orders 
group by Order_Status;



--How many customers belong to each Customer Segment?
select Customer_Segment,count(*) AS CUSTOMER_COUNT
from customers 
group by Customer_Segment
order by CUSTOMER_COUNT DESC;


-- How many customers belong to each Customer Segment?
SELECT
    Customer_Segment,
    COUNT(*) AS Customer_Count
FROM Customers
GROUP BY Customer_Segment
ORDER BY Customer_Count DESC;


--Average selling price by category
SELECT
    Category,
    COUNT(*) AS Product_Count,
    AVG(Selling_Price) AS Average_Selling_Price,
    MIN(Selling_Price) AS Minimum_Price,
    MAX(Selling_Price) AS Maximum_Price
FROM products
GROUP BY Category
ORDER BY Average_Selling_Price DESC;

--checking the relationship  with perform of joins 

--1. Calculate Revenue

create index idx_name
on products (Product_Name)


-- Calculate Revenue
SELECT
    o.Order_ID,
    o.Order_Date,
    od.Product_ID,
    p.Product_Name,
    od.Quantity,
    p.Selling_Price,
    od.Discount_Percent,

    od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0) AS Revenue

FROM Orders o
INNER JOIN Order_Details od
    ON o.Order_ID = od.Order_ID
INNER JOIN Products p
    ON od.Product_ID = p.Product_ID;


    CREATE INDEX idx_orders_orderid ON Orders(Order_ID);
CREATE INDEX idx_orderdetails_orderid ON Order_Details(Order_ID);
CREATE INDEX idx_orderdetails_productid ON Order_Details(Product_ID);
CREATE INDEX idx_products_productid ON Products(Product_ID);


-- calculate the profit and revenue 
select o.Order_ID,
       o.Order_Date , 
       p.Product_ID , 
       p.Product_Name , 
       o1.Quantity,
       p.Selling_Price ,
       o1.Discount_Percent,
       o1.Quantity * p.Selling_Price * (1 - o1.Discount_Percent / 100) as revenue ,
       o1.Quantity * p.Cost_Price as cost_price ,
        o1.Quantity * p.Selling_Price * (1 - o1.Discount_Percent / 100) - 
        (o1.Quantity * p.Cost_Price ) as Profit 
from 
    orders o inner join order_details o1 on o.Order_ID = o1.Order_ID 
    inner join products p on o1.Product_ID = p.Product_ID;
    

--Total company revenue 

select  o.Order_ID , 
sum(od.Quantity * p.Selling_Price * (1 - od.Discount_Percent)) as Revenue 
from orders o inner  join order_details od on o.Order_ID = od.Order_ID
inner join products p on od.Product_ID = p.Product_ID
group by o.Order_ID;


--Total Profit 
select o.Order_ID ,
abs(sum(od.Quantity * p.Selling_Price * (1 - od.Discount_Percent))) as TOTAL_PROFIT
from orders o inner join order_details od 
on o.Order_ID = od.Order_ID 
inner join products p on od.Product_ID = p.Product_ID
group by o.Order_ID;


---Which product category generates the most revenue and profit for ShopSphere?

select p.Category, 
       sum(od.Quantity * p.Selling_Price * ( 1 - od.Discount_Percent / 100)) as revenue ,
       sum(od.Quantity * p.Selling_Price * ( 1 - od.Discount_Percent / 100) - (od.Quantity * p.Cost_Price)) as profit ,
       cast ( 
            100 * 
            sum(od.Quantity * p.Selling_Price * ( 1 - od.Discount_Percent / 100) - (od.Quantity * p.Cost_Price)) 
            / NULLIF( 
                 sum(od.Quantity * p.Selling_Price * ( 1 - od.Discount_Percent / 100))  
                   ,0
                 ) as decimal 
            ) as profit_margin 
        from 
        order_details od inner join products p
        on od.Product_ID = p.Product_ID
        group by p.Category 
        order by revenue desc ;

---- month revenue and month  profit 
select year(o.Order_Date) as sales_year ,
       month(o.Order_Date) as sales_month,
       sum(od.Quantity * p.Selling_Price * ( 1 - od.Discount_Percent / 100)) as month_revenue ,
       sum(od.Quantity * p.Selling_Price * ( 1 - od.Discount_Percent / 100) - (od.Quantity * p.Cost_Price)) as month_profit
       from orders o inner join order_details od 
       on o.Order_ID = od.Order_ID
       inner join products p 
       on od.Product_ID = p.Product_ID
       where o.Order_Status = 'Delivered'
       group by 
       year(o.Order_Date) ,
       month(o.Order_Date) 
       order by 
       sales_month , 
       sales_year 




-- MoM Growth Rate = Current Month Revenue - Previous Month Revenue
--                   -----------------------------------------------  X 100
--                              Previous Month Revenue
WITH MonthlySales AS
(
    SELECT
        DATEFROMPARTS(
            YEAR(o.Order_Date),
            MONTH(o.Order_Date),
            1
        ) AS Sales_Month,

        SUM(
            od.Quantity * p.Selling_Price
            * (1 - od.Discount_Percent / 100.0)
        ) AS Monthly_Revenue

    FROM orders o
    INNER JOIN order_details od
        ON o.Order_ID = od.Order_ID
    INNER JOIN products p
        ON od.Product_ID = p.Product_ID

    WHERE o.Order_Status = 'Delivered'

    GROUP BY
        YEAR(o.Order_Date),
        MONTH(o.Order_Date)
),
PreviousMonthSales AS
(
    SELECT
        Sales_Month,
        Monthly_Revenue,

        LAG(Monthly_Revenue) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Month_Revenue

    FROM MonthlySales
)
SELECT
    Sales_Month,
    Monthly_Revenue,
    Previous_Month_Revenue,

    CAST(
        (
            (Monthly_Revenue - Previous_Month_Revenue)
            / NULLIF(Previous_Month_Revenue, 0)
        ) * 100.0
        AS DECIMAL(10, 2)
    ) AS MoM_Growth_Percent

FROM PreviousMonthSales
ORDER BY Sales_Month;



--- customer analysis 

-- Who are the top 10 customers by revenue?

SELECT TOP 10
    c.Customer_ID,
    c.Customer_Name,
    c.City,

    COUNT(DISTINCT o.Order_ID) AS Total_Orders,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
    ) AS Total_Revenue,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
        - od.Quantity * p.Cost_Price
    ) AS Total_Profit

FROM customers c
INNER JOIN orders o
    ON c.Customer_ID = o.Customer_ID
INNER JOIN order_details od
    ON o.order_ID = od.order_ID
INNER JOIN products p
    ON od.Product_ID = p.Product_ID

WHERE o.Order_Status = 'Delivered'

GROUP BY
    c.Customer_ID,
    c.Customer_Name,
    c.City

ORDER BY Total_Revenue DESC;



--Which customer segment generates the most revenue and profit?    
               
    
SELECT
    c.Customer_Segment,

    COUNT(DISTINCT c.Customer_ID) AS Total_Customers,
    COUNT(DISTINCT o.Order_ID) AS Total_Orders,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
    ) AS Total_Revenue,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
        - od.Quantity * p.Cost_Price
    ) AS Total_Profit

FROM Customers c
INNER JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
INNER JOIN Order_Details od
    ON o.Order_ID = od.Order_ID
INNER JOIN Products p
    ON od.Product_ID = p.Product_ID

WHERE o.Order_Status = 'Delivered'

GROUP BY c.Customer_Segment
ORDER BY Total_Revenue DESC;
           

--Find the Top 10 Products by Revenue
  
SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    p.Category,
    p.Brand,

    SUM(od.Quantity) AS Units_Sold,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
    ) AS Total_Revenue,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
        - od.Quantity * p.Cost_Price
    ) AS Total_Profit

FROM order_details od
INNER JOIN products p
    ON od.Product_ID = p.Product_ID
INNER JOIN orders o
    ON od.Order_ID = o.Order_ID

WHERE o.Order_Status = 'Delivered'

GROUP BY
    p.Product_ID,
    p.Product_Name,
    p.Category,
    p.Brand

ORDER BY Total_Revenue DESC;



--3. Find Products With High Sales but Low Profit Margins

SELECT
    p.Product_ID,
    p.Product_Name,
    p.Category,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
    ) AS Total_Revenue,

    SUM(
        od.Quantity * p.Selling_Price
        * (1 - od.Discount_Percent / 100.0)
        - od.Quantity * p.Cost_Price
    ) AS Total_Profit,

    CAST(
        100.0 * SUM(
            od.Quantity * p.Selling_Price
            * (1 - od.Discount_Percent / 100.0)
            - od.Quantity * p.Cost_Price
        )
        / NULLIF(
            SUM(
                od.Quantity * p.Selling_Price
                * (1 - od.Discount_Percent / 100.0)
            ),
            0
        )
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percent

FROM Order_Details od
INNER JOIN Products p
    ON od.Product_ID = p.Product_ID
INNER JOIN Orders o
    ON od.Order_ID = o.Order_ID

WHERE o.Order_Status = 'Delivered'

GROUP BY
    p.Product_ID,
    p.Product_Name,
    p.Category

ORDER BY Total_Revenue DESC;


-- analyze on return dataset 

---Analyze the why customer are return the products 
select 
Return_Reason ,
count(*) as Total_reasons 
from returns 
group by Return_Reason

order by Total_reasons desc

---- 2. Calculate the overall return rate
SELECT
    COUNT(DISTINCT o.Order_ID) AS Delivered_Orders,
    COUNT(DISTINCT r.Order_ID) AS Returned_Orders,
    CAST(
        100.0 * COUNT(DISTINCT r.Order_ID)
        / NULLIF(COUNT(DISTINCT o.Order_ID), 0)
        AS DECIMAL(10,2)
    ) AS Return_Rate_Percent
FROM Orders o
LEFT JOIN Returns r
    ON o.Order_ID = r.Order_ID
WHERE o.Order_Status = 'Delivered';

---3. Find the categories with the most returned orders
SELECT
    p.Category,
    COUNT(DISTINCT r.Order_ID) AS Returned_Orders
FROM returns r
INNER JOIN orders o
    ON r.Order_ID = o.Order_ID
INNER JOIN order_Details od
    ON o.Order_ID = od.Order_ID
INNER JOIN products p
    ON od.Product_ID = p.Product_ID
WHERE o.Order_Status = 'Delivered'
GROUP BY p.Category
ORDER BY Returned_Orders DESC;


--- Delivery dataset analysis

--What is the average delivery time?

select count(*) as Total_Orders ,
avg(datediff(day,Shipping_Date,Delivery_Date))*1.0 as avg_delivery_days ,
min(datediff(day,Shipping_Date,Delivery_Date)) as minimum_Delivery_days , 
max(datediff(day,Shipping_Date,Delivery_Date)) as maximum_delivery_Days
 
from deliveries 
where Delivery_Date is not null;

--- How many deliveries have each status?
select Delivery_Status , count(*) as total_Deliveries
from deliveries 
group by Delivery_Status 
order by total_Deliveries desc


--- Which orders took the longest to deliver?

select top 10    
    Delivery_ID,
    Order_ID,
    Shipping_Date,
    Delivery_Date,

    datediff(Day,Shipping_Date,Delivery_Date) as longest_deliveries ,
    Delivery_Status 
from deliveries 
where delivery_date is not null 
order by longest_deliveries desc;

       