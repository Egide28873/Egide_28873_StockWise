-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 5 - Procedures

-- ==========================================
-- PROCEDURE 1: Record a Sale (IN and OUT)
-- Inserts a sale, deducts stock, and returns the new SaleID.
-- ==========================================
CREATE OR REPLACE PROCEDURE prc_record_sale (
    p_customer_id IN SALES.CustomerID%TYPE,
    p_product_id  IN PRODUCTS.ProductID%TYPE,
    p_quantity    IN SALES_DETAILS.Quantity%TYPE,
    p_sale_id     OUT SALES.SaleID%TYPE,
    p_message     OUT VARCHAR2
) IS
    v_current_stock PRODUCTS.CurrentStock%TYPE;
BEGIN
    -- Lock the row to prevent race conditions
    SELECT CurrentStock INTO v_current_stock
    FROM PRODUCTS WHERE ProductID = p_product_id FOR UPDATE;

    -- Check if enough stock exists
    IF v_current_stock < p_quantity THEN
        p_message := 'Error: Not enough stock! Available: ' || v_current_stock;
        p_sale_id := NULL;
        RETURN;
    END IF;

    -- Generate a new SaleID
    SELECT NVL(MAX(SaleID), 0) + 1 INTO p_sale_id FROM SALES;

    -- Insert into SALES
    INSERT INTO SALES (SaleID, SaleDate, CustomerID)
    VALUES (p_sale_id, SYSDATE, p_customer_id);

    -- Insert into SALES_DETAILS
    INSERT INTO SALES_DETAILS (SaleID, ProductID, Quantity)
    VALUES (p_sale_id, p_product_id, p_quantity);

    -- Update PRODUCTS stock
    UPDATE PRODUCTS
    SET CurrentStock = CurrentStock - p_quantity
    WHERE ProductID = p_product_id;

    p_message := 'Sale recorded successfully.';
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_message := 'Error: Product or Customer ID not found.';
        p_sale_id := NULL;
        ROLLBACK;
    WHEN OTHERS THEN
        p_message := 'Error: ' || SQLERRM;
        p_sale_id := NULL;
        ROLLBACK;
END;
/

-- ==========================================
-- PROCEDURE 2: Apply a Discount (IN and IN OUT)
-- Modifies the price directly and returns the new price.
-- ==========================================
CREATE OR REPLACE PROCEDURE prc_apply_discount (
    p_product_id   IN PRODUCTS.ProductID%TYPE,
    p_discount_pct IN NUMBER,
    p_price        IN OUT PRODUCTS.UnitPrice%TYPE
) IS
BEGIN
    -- If price is passed as NULL or 0, fetch current price first
    IF p_price IS NULL OR p_price = 0 THEN
        SELECT UnitPrice INTO p_price FROM PRODUCTS WHERE ProductID = p_product_id;
    END IF;

    -- Apply discount
    p_price := p_price - (p_price * (p_discount_pct / 100));

    -- Update the database with the new price
    UPDATE PRODUCTS
    SET UnitPrice = p_price
    WHERE ProductID = p_product_id;

    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Product not found.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- ==========================================
-- PROCEDURE 3: Restock Product (IN and IN OUT)
-- Adds stock and returns the new stock level.
-- ==========================================
CREATE OR REPLACE PROCEDURE prc_restock_product (
    p_product_id IN PRODUCTS.ProductID%TYPE,
    p_add_qty    IN NUMBER,
    p_stock_lvl  IN OUT PRODUCTS.CurrentStock%TYPE
) IS
BEGIN
    IF p_add_qty <= 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Restock quantity must be positive.');
    END IF;

    UPDATE PRODUCTS
    SET CurrentStock = CurrentStock + p_add_qty
    WHERE ProductID = p_product_id
    RETURNING CurrentStock INTO p_stock_lvl;

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/