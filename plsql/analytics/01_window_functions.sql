-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 5 - Window Functions

-- =====================================================================
-- BUSINESS QUESTION 1: Which products are our best sellers overall?
-- (Answer helps the manager know which products to prioritize in stock)
-- =====================================================================
SELECT 
    p.ProductName, 
    SUM(sd.Quantity) AS TotalUnitsSold,
    RANK() OVER (ORDER BY SUM(sd.Quantity) DESC) AS Sales_Rank
FROM PRODUCTS p
JOIN SALES_DETAILS sd ON p.ProductID = sd.ProductID
GROUP BY p.ProductName
ORDER BY Sales_Rank
FETCH FIRST 10 ROWS ONLY;

-- =====================================================================
-- BUSINESS QUESTION 2: How is our revenue accumulating day by day?
-- (Answer provides a running total to track if we are on target for the month)
-- =====================================================================
SELECT 
    s.SaleDate, 
    SUM(sd.Quantity * p.UnitPrice) AS DailyRevenue,
    SUM(SUM(sd.Quantity * p.UnitPrice)) OVER (ORDER BY s.SaleDate) AS Running_Total_Revenue
FROM SALES s
JOIN SALES_DETAILS sd ON s.SaleID = sd.SaleID
JOIN PRODUCTS p ON sd.ProductID = p.ProductID
GROUP BY s.SaleDate
ORDER BY s.SaleDate;

-- =====================================================================
-- BUSINESS QUESTION 3: Did a product sell more or less in its latest sale 
-- compared to its previous sale? (Helps spot sudden drops or spikes in demand)
-- =====================================================================
SELECT 
    SaleID, 
    ProductID, 
    Quantity AS Current_Sale_Qty,
    LAG(Quantity, 1, 0) OVER (PARTITION BY ProductID ORDER BY SaleID) AS Previous_Sale_Qty,
    Quantity - LAG(Quantity, 1, 0) OVER (PARTITION BY ProductID ORDER BY SaleID) AS Qty_Change
FROM SALES_DETAILS
ORDER BY ProductID, SaleID;

-- =====================================================================
-- BUSINESS QUESTION 4: Which categories hold the highest monetary value 
-- in our current stock? (Helps the manager see where cash is tied up)
-- =====================================================================
SELECT 
    c.CategoryName, 
    SUM(p.CurrentStock * p.UnitPrice) AS Total_Stock_Value,
    DENSE_RANK() OVER (ORDER BY SUM(p.CurrentStock * p.UnitPrice) DESC) AS Value_Rank
FROM CATEGORIES c
JOIN PRODUCTS p ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName
ORDER BY Value_Rank;