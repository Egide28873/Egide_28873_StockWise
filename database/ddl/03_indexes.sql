-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Indexes

-- Index Foreign Keys (Oracle does not do this automatically)
CREATE INDEX idx_products_categories ON PRODUCTS(CategoryID);
CREATE INDEX idx_products_suppliers ON PRODUCTS(SupplierID);
CREATE INDEX idx_sales_customers ON SALES(CustomerID);
CREATE INDEX idx_sales_details_products ON SALES_DETAILS(ProductID);
CREATE INDEX idx_purchases_suppliers ON PURCHASES(SupplierID);
CREATE INDEX idx_purchase_details_products ON PURCHASE_DETAILS(ProductID);

-- Composite Index (For finding a customer's sales in a date range)
CREATE INDEX idx_sales_customer_date ON SALES(CustomerID, SaleDate);

-- Function-based Index (For searching sales by year)
CREATE INDEX idx_sales_year ON SALES(EXTRACT(YEAR FROM SaleDate));