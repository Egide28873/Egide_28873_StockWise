-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Clean Data

-- Step 1: Trim spaces from text columns
UPDATE STG_STOCKWISE_RAW 
SET SupplierName = TRIM(SupplierName),
    CustomerName = TRIM(CustomerName),
    ProductName = TRIM(ProductName),
    CategoryName = TRIM(CategoryName),
    SupplierCity = TRIM(SupplierCity),
    CustomerCity = TRIM(CustomerCity);
-- Record: This updates ~488 rows (depending on your exact CSV size). 
-- In SQL Developer, look at the "Output" tab to see how many rows were updated.

-- Step 2: Verify there are no duplicates based on TransactionID
SELECT TransactionID, COUNT(*) 
FROM STG_STOCKWISE_RAW 
GROUP BY TransactionID 
HAVING COUNT(*) > 1;

-- Step 3: Check for NULLs in critical fields (e.g., ProductID)
SELECT COUNT(*) FROM STG_STOCKWISE_RAW WHERE ProductID IS NULL;

COMMIT;