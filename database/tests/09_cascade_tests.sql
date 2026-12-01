-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Cascade / Referential Actions

-- TEST 4: ON DELETE CASCADE 
-- Deleting a Sale should automatically delete its Sale Details.
SELECT COUNT(*) AS "Details Before Delete" FROM SALES_DETAILS WHERE SaleID = (SELECT MIN(SaleID) FROM SALES);
DELETE FROM SALES WHERE SaleID = (SELECT MIN(SaleID) FROM SALES);
SELECT COUNT(*) AS "Details After Delete" FROM SALES_DETAILS WHERE SaleID = (SELECT MIN(SaleID) FROM SALES);
ROLLBACK; -- Undo the deletion so we don't lose real data

-- TEST 5: ON DELETE SET NULL
-- Deleting a Customer should leave the Sale, but make CustomerID NULL.
SELECT SaleID, CustomerID FROM SALES WHERE CustomerID = (SELECT MIN(CustomerID) FROM SALES);
DELETE FROM CUSTOMERS WHERE CustomerID = (SELECT MIN(CustomerID) FROM SALES);
SELECT SaleID, CustomerID FROM SALES WHERE CustomerID IS NULL;
ROLLBACK;

-- TEST 6: NO ACTION (RESTRICT)
-- Expected Error: ORA-02292: integrity constraint violated - child record found
-- Deleting a Supplier who has products should be blocked.
DELETE FROM SUPPLIERS WHERE SupplierID = (SELECT MIN(SupplierID) FROM PRODUCTS);