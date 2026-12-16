-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 6 - SQL Trace

-- 1. Turn ON tracing for this session
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'StockWise_Trace1';
ALTER SESSION SET SQL_TRACE = TRUE;

-- TRANSACTION 1: Simple Query (Fetch one product)
SELECT * FROM PRODUCTS WHERE ProductID = 1;

-- Turn OFF tracing
ALTER SESSION SET SQL_TRACE = FALSE;


-- 2. Turn ON tracing for Transaction 2
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'StockWise_Trace2';
ALTER SESSION SET SQL_TRACE = TRUE;

-- TRANSACTION 2: Complex Query (Join, Group by, and Aggregate)
SELECT c.CategoryName, COUNT(p.ProductID) AS Total_Products, SUM(p.CurrentStock) AS Total_Stock
FROM CATEGORIES c
JOIN PRODUCTS p ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName;

-- Turn OFF tracing
ALTER SESSION SET SQL_TRACE = FALSE;