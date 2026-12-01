-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Views

-- 1. Reporting View (Joins multiple tables)
CREATE OR REPLACE VIEW vw_sales_report AS
SELECT s.SaleID, s.SaleDate, c.CustomerName, p.ProductName, sd.Quantity, p.UnitPrice,
       (sd.Quantity * p.UnitPrice) AS LineTotal
FROM SALES s
JOIN CUSTOMERS c ON s.CustomerID = c.CustomerID
JOIN SALES_DETAILS sd ON s.SaleID = sd.SaleID
JOIN PRODUCTS p ON sd.ProductID = p.ProductID;

-- 2. Summary View (Uses GROUP BY)
CREATE OR REPLACE VIEW vw_customer_sales_summary AS
SELECT c.CustomerID, c.CustomerName, SUM(sd.Quantity * p.UnitPrice) AS TotalSpent
FROM CUSTOMERS c
JOIN SALES s ON c.CustomerID = s.CustomerID
JOIN SALES_DETAILS sd ON s.SaleID = sd.SaleID
JOIN PRODUCTS p ON sd.ProductID = p.ProductID
GROUP BY c.CustomerID, c.CustomerName;

-- 3. Protected View (WITH READ ONLY)
CREATE OR REPLACE VIEW vw_low_stock_products AS
SELECT ProductID, ProductName, CurrentStock, MinimumStock
FROM PRODUCTS
WHERE CurrentStock <= MinimumStock
WITH READ ONLY;


SELECT * FROM vw_sales_report FETCH FIRST 5 ROWS ONLY;

SELECT * FROM vw_customer_sales_summary FETCH FIRST 5 ROWS ONLY;

SELECT * FROM vw_low_stock_products;