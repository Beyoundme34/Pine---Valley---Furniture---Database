-- =======================================================
-- PART 1: DATA DEFINITION LANGUAGE (DDL)
-- =======================================================
DROP DATABASE IF EXISTS PineValleyFC;
CREATE DATABASE PineValleyFC;
USE PineValleyFC;

CREATE TABLE Customer_T (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    CustomerAddress VARCHAR(150),
    CustomerCity VARCHAR(50),
    CustomerState VARCHAR(50)
);

CREATE TABLE Product_T (
    ProductID INT PRIMARY KEY,
    ProductDescription VARCHAR(100) NOT NULL,
    ProductFinish VARCHAR(50),
    ProductStandardPrice DECIMAL(10, 2),
    CONSTRAINT chk_ProductFinish CHECK (ProductFinish IN ('Natural Ash', 'Red Oak', 'Cherry'))
);

CREATE TABLE Order_T (
    OrderID INT PRIMARY KEY,
    OrderDate DATE NOT NULL,
    CustomerID INT,
    FOREIGN KEY (CustomerID) REFERENCES Customer_T(CustomerID)
);

CREATE TABLE OrderLine_T (
    OrderID INT,
    ProductID INT,
    OrderedQuantity INT NOT NULL,
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES Order_T(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product_T(ProductID)
);

ALTER TABLE Customer_T ADD COLUMN CustomerEmail VARCHAR(50);
CREATE INDEX idx_product_price ON Product_T (ProductStandardPrice);


-- =======================================================
-- PART 2: DATA MANIPULATION LANGUAGE (DML)
-- =======================================================

-- 1. Insert Data Records
INSERT INTO Customer_T (CustomerID, CustomerName, CustomerAddress, CustomerCity, CustomerState, CustomerEmail) VALUES
(1100, 'Maney May', '12 Ring Rd', 'Greater Accra', 'Greater Accra', 'yourname@email.com'),
(1101, 'John Doe', '45 Liberation Rd', 'Kumasi', 'Ashanti', 'john@email.com'),
(1102, 'Ama Serwaa', '78 Kojo Thompson Rd', 'Greater Accra', 'Greater Accra', 'ama@email.com'),
(1103, 'Kofi Mensah', '99 Sunyani St', 'Sunyani', 'Bono', 'kofi@email.com'),
(1104, 'Abena Osei', '23 Bantama Rd', 'Kumasi', 'Ashanti', 'abena@email.com');

INSERT INTO Product_T (ProductID, ProductDescription, ProductFinish, ProductStandardPrice) VALUES
(10, 'Office Workstation', 'Natural Ash', 1200.00),
(20, 'Cherry Dining Table', 'Cherry', 800.00),
(30, 'Executive Desk', 'Red Oak', 1500.00),
(40, 'Coffee Table', 'Natural Ash', 450.00),
(50, 'Conference Table', 'Red Oak', 2500.00);

INSERT INTO Order_T (OrderID, OrderDate, CustomerID) VALUES
(5001, '2023-05-10', 1100),
(5002, '2022-11-15', 1101),
(5003, '2024-01-20', 1102),
(5004, '2023-08-05', 1100),
(5005, '2025-02-14', 1104);

INSERT INTO OrderLine_T (OrderID, ProductID, OrderedQuantity) VALUES
(5001, 10, 5),
(5001, 20, 12),
(5002, 30, 2),
(5003, 20, 15),
(5004, 40, 8);

-- 2. Selection Queries
-- (a) Filtering & Sorting
SELECT CustomerName, CustomerCity, CustomerState 
FROM Customer_T 
WHERE CustomerState = 'Greater Accra' OR CustomerCity = 'Kumasi'
ORDER BY CustomerName ASC;

-- (b) Aggregate Functions
SELECT MAX(ProductStandardPrice) AS Max_Price, MIN(ProductStandardPrice) AS Min_Price, AVG(ProductStandardPrice) AS Avg_Price FROM Product_T;

-- (c) Inner Joins
SELECT o.OrderID, c.CustomerName FROM Order_T o INNER JOIN Customer_T c ON o.CustomerID = c.CustomerID;

-- (d, e, f) Group By & Having
SELECT ProductID, SUM(OrderedQuantity) AS Total_Quantity_Ordered FROM OrderLine_T GROUP BY ProductID HAVING SUM(OrderedQuantity) > 10;

-- 3 & 4. Updates and Deletions
UPDATE Customer_T SET CustomerCity = 'Koforidua' WHERE CustomerID = 1100;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM OrderLine_T WHERE OrderID IN (SELECT OrderID FROM Order_T WHERE OrderDate < '2023-01-01');
DELETE FROM Order_T WHERE OrderDate < '2023-01-01';
SET SQL_SAFE_UPDATES = 1;


-- =======================================================
-- PART 3: DATA CONTROL LANGUAGE (DCL)
-- =======================================================
CREATE USER IF NOT EXISTS 'Sales_Clerk'@'localhost' IDENTIFIED BY 'Password123!';
GRANT SELECT, INSERT ON Order_T TO 'Sales_Clerk'@'localhost';

GRANT DELETE ON Product_T TO 'Sales_Clerk'@'localhost';
REVOKE DELETE ON Product_T FROM 'Sales_Clerk'@'localhost';