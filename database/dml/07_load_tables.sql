-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Load Data from Staging to Production

-- Clean up tables before loading (Prevents duplicate PK errors if re-run)
TRUNCATE TABLE SALES_DETAILS;
TRUNCATE TABLE PURCHASE_DETAILS;
TRUNCATE TABLE SALES;
TRUNCATE TABLE PURCHASES;
TRUNCATE TABLE PRODUCTS;
TRUNCATE TABLE CUSTOMERS;
TRUNCATE TABLE SUPPLIERS;
TRUNCATE TABLE CATEGORIES;

-- 1. Load Categories
INSERT INTO CATEGORIES (CategoryID, CategoryName)
SELECT DISTINCT 
    TO_NUMBER(TRIM(CategoryID)), 
    TRIM(CategoryName)
FROM STG_STOCKWISE_RAW
WHERE CategoryID IS NOT NULL;

-- 2. Load Suppliers
INSERT INTO SUPPLIERS (SupplierID, SupplierName, SupplierCity)
SELECT DISTINCT 
    TO_NUMBER(TRIM(SupplierID)), 
    TRIM(SupplierName), 
    TRIM(SupplierCity)
FROM STG_STOCKWISE_RAW
WHERE SupplierID IS NOT NULL;

-- 3. Load Customers
INSERT INTO CUSTOMERS (CustomerID, CustomerName, CustomerCity)
SELECT DISTINCT 
    TO_NUMBER(TRIM(CustomerID)), 
    TRIM(CustomerName), 
    TRIM(CustomerCity)
FROM STG_STOCKWISE_RAW
WHERE CustomerID IS NOT NULL;

-- 4. Load Products (Using GROUP BY to prevent duplicate PKs)
INSERT INTO PRODUCTS (ProductID, ProductName, CategoryID, SupplierID, UnitPrice, CurrentStock, MinimumStock)
SELECT 
    TO_NUMBER(TRIM(ProductID)), 
    MAX(TRIM(ProductName)), 
    MAX(TO_NUMBER(TRIM(CategoryID))), 
    MAX(TO_NUMBER(TRIM(SupplierID))), 
    MAX(TO_NUMBER(TRIM(UnitPrice))), 
    MAX(TO_NUMBER(TRIM(CurrentStock))), 
    MAX(TO_NUMBER(TRIM(MinimumStock)))
FROM STG_STOCKWISE_RAW
WHERE ProductID IS NOT NULL
GROUP BY TO_NUMBER(TRIM(ProductID));

-- 5. Load Sales (Fixed to remove 'S' from SaleID)
INSERT INTO SALES (SaleID, SaleDate, CustomerID)
SELECT DISTINCT 
    TO_NUMBER(REGEXP_REPLACE(TRIM(SaleID), '[^0-9]', '')), 
    TO_DATE(TRIM(TransactionDate), 'YYYY-MM-DD'), 
    TO_NUMBER(TRIM(CustomerID))
FROM STG_STOCKWISE_RAW
WHERE TRIM(TransactionType) = 'SALE' AND SaleID IS NOT NULL;

-- 6. Load Sales Details (Fixed to remove 'S' from SaleID)
INSERT INTO SALES_DETAILS (SaleID, ProductID, Quantity)
SELECT 
    TO_NUMBER(REGEXP_REPLACE(TRIM(SaleID), '[^0-9]', '')), 
    TO_NUMBER(TRIM(ProductID)), 
    TO_NUMBER(TRIM(Quantity))
FROM STG_STOCKWISE_RAW
WHERE TRIM(TransactionType) = 'SALE' AND SaleID IS NOT NULL;

-- 7. Load Purchases (Fixed to remove 'P' from PurchaseID)
INSERT INTO PURCHASES (PurchaseID, SupplierID, PurchaseDate)
SELECT DISTINCT 
    TO_NUMBER(REGEXP_REPLACE(TRIM(PurchaseID), '[^0-9]', '')), 
    TO_NUMBER(TRIM(SupplierID)), 
    TO_DATE(TRIM(TransactionDate), 'YYYY-MM-DD')
FROM STG_STOCKWISE_RAW
WHERE TRIM(TransactionType) = 'PURCHASE' AND PurchaseID IS NOT NULL;

-- 8. Load Purchase Details (Fixed to remove 'P' from PurchaseID)
INSERT INTO PURCHASE_DETAILS (PurchaseID, ProductID, Quantity, UnitCost)
SELECT 
    TO_NUMBER(REGEXP_REPLACE(TRIM(PurchaseID), '[^0-9]', '')), 
    TO_NUMBER(TRIM(ProductID)), 
    TO_NUMBER(TRIM(Quantity)), 
    TO_NUMBER(TRIM(UnitCost))
FROM STG_STOCKWISE_RAW
WHERE TRIM(TransactionType) = 'PURCHASE' AND PurchaseID IS NOT NULL;

COMMIT;