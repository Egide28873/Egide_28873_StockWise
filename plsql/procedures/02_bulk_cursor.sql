-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 5 - Explicit Cursor and Bulk Processing

CREATE OR REPLACE PROCEDURE prc_bulk_replenish IS
    -- 1. Explicit Cursor to find low stock products
    CURSOR c_low_stock IS
        SELECT ProductID 
        FROM PRODUCTS 
        WHERE CurrentStock <= MinimumStock;

    -- 2. Collection types for BULK COLLECT
    TYPE t_product_ids IS TABLE OF PRODUCTS.ProductID%TYPE;
    v_ids t_product_ids;
BEGIN
    -- Open cursor and fetch ALL rows at once into the collection
    OPEN c_low_stock;
    FETCH c_low_stock BULK COLLECT INTO v_ids;
    CLOSE c_low_stock;

    IF v_ids.COUNT > 0 THEN
        -- 3. Use FORALL for fast bulk update (adds 100 units to each low-stock item)
        FORALL i IN 1..v_ids.COUNT
            UPDATE PRODUCTS
            SET CurrentStock = CurrentStock + 100
            WHERE ProductID = v_ids(i);

        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Bulk processing complete. Restocked ' || v_ids.COUNT || ' products.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('No products are currently low on stock.');
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error during bulk processing: ' || SQLERRM);
END;
/