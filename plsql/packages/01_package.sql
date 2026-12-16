-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 5 - Package

-- 1. PACKAGE SPEC (What the outside world can see)
CREATE OR REPLACE PACKAGE pkg_stockwise AS
    -- Public Function
    FUNCTION fn_get_total_inventory_value RETURN NUMBER;
    
    -- Public Procedure
    PROCEDURE prc_update_product_price(
        p_product_id IN PRODUCTS.ProductID%TYPE, 
        p_new_price  IN PRODUCTS.UnitPrice%TYPE
    );
END pkg_stockwise;
/

-- 2. PACKAGE BODY (The actual code + private subprograms)
CREATE OR REPLACE PACKAGE BODY pkg_stockwise AS

    -- PRIVATE FUNCTION (Hidden from outside users, only usable inside this package)
    FUNCTION get_expensive_product_count RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM PRODUCTS WHERE UnitPrice > 5000;
        RETURN v_count;
    END get_expensive_product_count;

    -- PUBLIC FUNCTION
    FUNCTION fn_get_total_inventory_value RETURN NUMBER IS
        v_total NUMBER;
        v_exp_count NUMBER;
    BEGIN
        -- We can call the private function here
        v_exp_count := get_expensive_product_count();
        
        SELECT SUM(CurrentStock * UnitPrice) INTO v_total FROM PRODUCTS;
        
        DBMS_OUTPUT.PUT_LINE('Note: You have ' || v_exp_count || ' expensive products.');
        RETURN NVL(v_total, 0);
    END fn_get_total_inventory_value;

    -- PUBLIC PROCEDURE
    PROCEDURE prc_update_product_price(
        p_product_id IN PRODUCTS.ProductID%TYPE, 
        p_new_price  IN PRODUCTS.UnitPrice%TYPE
    ) IS
    BEGIN
        UPDATE PRODUCTS 
        SET UnitPrice = p_new_price 
        WHERE ProductID = p_product_id;
        
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20010, 'Product ID not found.');
        END IF;
        COMMIT;
    END prc_update_product_price;

END pkg_stockwise;
/