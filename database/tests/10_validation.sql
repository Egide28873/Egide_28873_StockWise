-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Data Validation

-- 1. Compare Row Counts
SELECT 'Staging Table' AS Data_Source, COUNT(*) AS Total_Rows FROM STG_STOCKWISE_RAW
UNION ALL
SELECT 'Final Sales', COUNT(*) FROM SALES
UNION ALL
SELECT 'Final Sales_Details', COUNT(*) FROM SALES_DETAILS
UNION ALL
SELECT 'Final Purchases', COUNT(*) FROM PURCHASES
UNION ALL
SELECT 'Final Purchase_Details', COUNT(*) FROM PURCHASE_DETAILS;

-- 2. Check for Orphans (This should return 0)
SELECT COUNT(*) AS "Orphan_Products" 
FROM PRODUCTS p 
LEFT JOIN CATEGORIES c ON p.CategoryID = c.CategoryID 
WHERE c.CategoryID IS NULL;

-- 3. Test a complex JOIN and GROUP BY (Top 5 Best Selling Products)
SELECT p.ProductName, SUM(sd.Quantity) AS TotalSold
FROM PRODUCTS p
JOIN SALES_DETAILS sd ON p.ProductID = sd.ProductID
GROUP BY p.ProductName
ORDER BY TotalSold DESC
FETCH FIRST 5 ROWS ONLY;

-- 4. Test a Subquery (Customers who bought 'Beverages')
SELECT CustomerName 
FROM CUSTOMERS 
WHERE CustomerID IN (
    SELECT s.CustomerID 
    FROM SALES s
    JOIN SALES_DETAILS sd ON s.SaleID = sd.SaleID
    JOIN PRODUCTS p ON sd.ProductID = p.ProductID
    JOIN CATEGORIES c ON p.CategoryID = c.CategoryID
    WHERE c.CategoryName = 'Beverages'
);