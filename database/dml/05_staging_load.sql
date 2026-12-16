-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Staging Table

DROP TABLE STG_STOCKWISE_RAW;

CREATE TABLE STG_STOCKWISE_RAW (
    TransactionID VARCHAR2(50),
    TransactionType VARCHAR2(50),
    TransactionDate VARCHAR2(50),
    SaleID VARCHAR2(50),
    PurchaseID VARCHAR2(50),
    ProductID VARCHAR2(50),
    ProductName VARCHAR2(100),
    CategoryID VARCHAR2(50),
    CategoryName VARCHAR2(100),
    SupplierID VARCHAR2(50),
    SupplierName VARCHAR2(100),
    SupplierCity VARCHAR2(50),
    CustomerID VARCHAR2(50),
    CustomerName VARCHAR2(100),
    CustomerCity VARCHAR2(50),
    Quantity VARCHAR2(50),
    UnitPrice VARCHAR2(50),
    UnitCost VARCHAR2(50),
    CurrentStock VARCHAR2(50),
    MinimumStock VARCHAR2(50)
);