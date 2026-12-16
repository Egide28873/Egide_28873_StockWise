-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 4 - Add Constraints

-- 1. CATEGORIES
ALTER TABLE CATEGORIES ADD CONSTRAINT pk_categories PRIMARY KEY (CategoryID);
ALTER TABLE CATEGORIES ADD CONSTRAINT uq_categories_name UNIQUE (CategoryName);
ALTER TABLE CATEGORIES MODIFY CategoryName CONSTRAINT nn_categories_name NOT NULL;

-- 2. SUPPLIERS
ALTER TABLE SUPPLIERS ADD CONSTRAINT pk_suppliers PRIMARY KEY (SupplierID);
ALTER TABLE SUPPLIERS MODIFY SupplierName CONSTRAINT nn_suppliers_name NOT NULL;

-- 3. CUSTOMERS
ALTER TABLE CUSTOMERS ADD CONSTRAINT pk_customers PRIMARY KEY (CustomerID);
ALTER TABLE CUSTOMERS MODIFY CustomerName CONSTRAINT nn_customers_name NOT NULL;

-- 4. PRODUCTS
ALTER TABLE PRODUCTS ADD CONSTRAINT pk_products PRIMARY KEY (ProductID);
ALTER TABLE PRODUCTS MODIFY (ProductName CONSTRAINT nn_products_name NOT NULL, 
                             CategoryID CONSTRAINT nn_products_cat NOT NULL, 
                             SupplierID CONSTRAINT nn_products_supp NOT NULL, 
                             UnitPrice CONSTRAINT nn_products_price NOT NULL,
                             CurrentStock CONSTRAINT nn_products_stock NOT NULL,
                             MinimumStock CONSTRAINT nn_products_minstock NOT NULL);
ALTER TABLE PRODUCTS ADD CONSTRAINT fk_products_categories FOREIGN KEY (CategoryID) REFERENCES CATEGORIES(CategoryID);
ALTER TABLE PRODUCTS ADD CONSTRAINT fk_products_suppliers FOREIGN KEY (SupplierID) REFERENCES SUPPLIERS(SupplierID);
ALTER TABLE PRODUCTS ADD CONSTRAINT ck_products_unit_price CHECK (UnitPrice > 0);
ALTER TABLE PRODUCTS ADD CONSTRAINT ck_products_stock CHECK (CurrentStock >= 0);
ALTER TABLE PRODUCTS ADD CONSTRAINT ck_products_min_stock CHECK (MinimumStock >= 0);

-- 5. SALES
ALTER TABLE SALES ADD CONSTRAINT pk_sales PRIMARY KEY (SaleID);
ALTER TABLE SALES MODIFY SaleDate CONSTRAINT nn_sales_date NOT NULL;
-- CustomerID is nullable to support ON DELETE SET NULL rule
ALTER TABLE SALES ADD CONSTRAINT fk_sales_customers FOREIGN KEY (CustomerID) REFERENCES CUSTOMERS(CustomerID) ON DELETE SET NULL;

-- 6. SALES_DETAILS
ALTER TABLE SALES_DETAILS ADD CONSTRAINT pk_sales_details PRIMARY KEY (SaleID, ProductID);
ALTER TABLE SALES_DETAILS MODIFY (SaleID CONSTRAINT nn_sd_saleid NOT NULL, 
                                  ProductID CONSTRAINT nn_sd_prodid NOT NULL, 
                                  Quantity CONSTRAINT nn_sd_qty NOT NULL);
ALTER TABLE SALES_DETAILS ADD CONSTRAINT fk_sales_details_sales FOREIGN KEY (SaleID) REFERENCES SALES(SaleID) ON DELETE CASCADE;
ALTER TABLE SALES_DETAILS ADD CONSTRAINT fk_sales_details_products FOREIGN KEY (ProductID) REFERENCES PRODUCTS(ProductID);
ALTER TABLE SALES_DETAILS ADD CONSTRAINT ck_sales_details_qty CHECK (Quantity > 0);

-- 7. PURCHASES
ALTER TABLE PURCHASES ADD CONSTRAINT pk_purchases PRIMARY KEY (PurchaseID);
ALTER TABLE PURCHASES MODIFY (SupplierID CONSTRAINT nn_purchases_supp NOT NULL, 
                              PurchaseDate CONSTRAINT nn_purchases_date NOT NULL);
ALTER TABLE PURCHASES ADD CONSTRAINT fk_purchases_suppliers FOREIGN KEY (SupplierID) REFERENCES SUPPLIERS(SupplierID);

-- 8. PURCHASE_DETAILS
ALTER TABLE PURCHASE_DETAILS ADD CONSTRAINT pk_purchase_details PRIMARY KEY (PurchaseID, ProductID);
ALTER TABLE PURCHASE_DETAILS MODIFY (PurchaseID CONSTRAINT nn_pd_purchid NOT NULL, 
                                     ProductID CONSTRAINT nn_pd_prodid NOT NULL, 
                                     Quantity CONSTRAINT nn_pd_qty NOT NULL, 
                                     UnitCost CONSTRAINT nn_pd_cost NOT NULL);
ALTER TABLE PURCHASE_DETAILS ADD CONSTRAINT fk_purchase_details_purchases FOREIGN KEY (PurchaseID) REFERENCES PURCHASES(PurchaseID) ON DELETE CASCADE;
ALTER TABLE PURCHASE_DETAILS ADD CONSTRAINT fk_purchase_details_products FOREIGN KEY (ProductID) REFERENCES PRODUCTS(ProductID);
ALTER TABLE PURCHASE_DETAILS ADD CONSTRAINT ck_purchase_details_qty CHECK (Quantity > 0);
ALTER TABLE PURCHASE_DETAILS ADD CONSTRAINT ck_purchase_details_cost CHECK (UnitCost > 0);

-- PROOF FOR TASK 3: Show status of all constraints (Must be ENABLED and VALIDATED)
SELECT table_name, constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN ('CATEGORIES','SUPPLIERS','CUSTOMERS','PRODUCTS','SALES','SALES_DETAILS','PURCHASES','PURCHASE_DETAILS')
ORDER BY table_name, constraint_type;