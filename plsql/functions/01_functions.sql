-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 5 - Functions

-- ==========================================
-- FUNCTION 1: Validate stock status
-- Returns 'LOW STOCK' if CurrentStock <= MinimumStock, else 'OK'
-- ==========================================
CREATE OR REPLACE FUNCTION fn_check_stock_status (
    p_product_id IN PRODUCTS.ProductID%TYPE
) RETURN VARCHAR2 IS
    v_current_stock PRODUCTS.CurrentStock%TYPE;
    v_min_stock     PRODUCTS.MinimumStock%TYPE;
BEGIN
    SELECT CurrentStock, MinimumStock 
    INTO v_current_stock, v_min_stock
    FROM PRODUCTS
    WHERE ProductID = p_product_id;

    IF v_current_stock <= v_min_stock THEN
        RETURN 'LOW STOCK';
    ELSE
        RETURN 'OK';
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'PRODUCT NOT FOUND';
    WHEN OTHERS THEN
        RETURN 'ERROR';
END;
/

-- ==========================================
-- FUNCTION 2: Calculate total revenue for a Sale
-- ==========================================
CREATE OR REPLACE FUNCTION fn_calculate_sale_total (
    p_sale_id IN SALES.SaleID%TYPE
) RETURN NUMBER IS
    v_total NUMBER(10,2);
BEGIN
    SELECT SUM(sd.Quantity * p.UnitPrice)
    INTO v_total
    FROM SALES_DETAILS sd
    JOIN PRODUCTS p ON sd.ProductID = p.ProductID
    WHERE sd.SaleID = p_sale_id;

    RETURN NVL(v_total, 0);
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- ==========================================
-- FUNCTION 3: Lookup Supplier City
-- ==========================================
CREATE OR REPLACE FUNCTION fn_get_supplier_city (
    p_supplier_id IN SUPPLIERS.SupplierID%TYPE
) RETURN VARCHAR2 IS
    v_city SUPPLIERS.SupplierCity%TYPE;
BEGIN
    SELECT SupplierCity INTO v_city
    FROM SUPPLIERS
    WHERE SupplierID = p_supplier_id;
    
    RETURN v_city;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Unknown Supplier';
    WHEN OTHERS THEN
        RETURN 'Error';
END;
/