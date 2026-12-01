-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Constraint Tests (Proof)

-- TEST 1: Primary Key Violation
-- Expected Error: ORA-00001: unique constraint (EGIDE_ADMIN.PK_CATEGORIES) violated
INSERT INTO CATEGORIES (CategoryID, CategoryName) VALUES (1, 'Fake Category');

-- TEST 2: Foreign Key Violation
-- Expected Error: ORA-02291: integrity constraint (EGIDE_ADMIN.FK_PRODUCTS_CATEGORIES) violated
INSERT INTO PRODUCTS (ProductID, ProductName, CategoryID, SupplierID, UnitPrice, CurrentStock, MinimumStock) 
VALUES (9999, 'Fake Product', 9999, 1, 10, 5, 2);

-- TEST 3: Check Constraint Violation
-- Expected Error: ORA-02290: check constraint (EGIDE_ADMIN.CK_PRODUCTS_STOCK) violated
UPDATE PRODUCTS SET CurrentStock = -5 WHERE ProductID = 1;