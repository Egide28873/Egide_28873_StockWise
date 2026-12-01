-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 6 - Function and Triggers

-- 1. Function to check if today is a valid day for data entry
CREATE OR REPLACE FUNCTION fn_is_workday RETURN BOOLEAN IS
    v_day VARCHAR2(10);
    v_holiday_count NUMBER;
BEGIN
    -- Get the day of the week (MON, TUE, WED, THU, FRI, SAT, SUN)
    v_day := TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
    
    -- Rule 1: Deny Monday-Friday
    IF v_day IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
        RETURN FALSE; 
    END IF;
    
    -- Rule 2: Deny if today is a public holiday
    SELECT COUNT(*) INTO v_holiday_count 
    FROM HOLIDAYS 
    WHERE TRUNC(HolidayDate) = TRUNC(SYSDATE);
    
    IF v_holiday_count > 0 THEN
        RETURN FALSE;
    END IF;
    
    -- If it passes both rules (e.g., Saturday/Sunday and not a holiday), allow it
    RETURN TRUE;
END;
/

-- 2. SIMPLE TRIGGER 1 (On PRODUCTS table)
CREATE OR REPLACE TRIGGER trg_block_products
BEFORE INSERT OR UPDATE OR DELETE ON PRODUCTS
FOR EACH ROW
DECLARE
    v_op VARCHAR2(20);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    IF NOT fn_is_workday() THEN
        prc_log_attempt('PRODUCTS', v_op, 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'ACTION DENIED: You cannot modify Products on a weekday or holiday.');
    ELSE
        prc_log_attempt('PRODUCTS', v_op, 'ALLOWED');
    END IF;
END;
/

-- 3. SIMPLE TRIGGER 2 (On CUSTOMERS table)
CREATE OR REPLACE TRIGGER trg_block_customers
BEFORE INSERT OR UPDATE OR DELETE ON CUSTOMERS
FOR EACH ROW
DECLARE
    v_op VARCHAR2(20);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    IF NOT fn_is_workday() THEN
        prc_log_attempt('CUSTOMERS', v_op, 'DENIED');
        RAISE_APPLICATION_ERROR(-20002, 'ACTION DENIED: You cannot modify Customers on a weekday or holiday.');
    ELSE
        prc_log_attempt('CUSTOMERS', v_op, 'ALLOWED');
    END IF;
END;
/

-- 4. COMPOUND TRIGGER (On SALES table)
-- Why a compound trigger? The PDF asks us to justify it.
-- Simple triggers fire row-by-row. A compound trigger allows us to perform actions BEFORE the statement, 
-- FOR EACH ROW, and AFTER the statement all in one block. This avoids the "mutating table" error 
-- if we ever needed to query the SALES table while updating it.
CREATE OR REPLACE TRIGGER trg_block_sales
FOR INSERT OR UPDATE OR DELETE ON SALES
COMPOUND TRIGGER
    
    v_op VARCHAR2(20);

    BEFORE STATEMENT IS
    BEGIN
        -- Determine the operation
        IF INSERTING THEN v_op := 'INSERT';
        ELSIF UPDATING THEN v_op := 'UPDATE';
        ELSE v_op := 'DELETE';
        END IF;
        
        IF NOT fn_is_workday() THEN
            prc_log_attempt('SALES', v_op, 'DENIED');
            RAISE_APPLICATION_ERROR(-20003, 'ACTION DENIED: You cannot modify Sales on a weekday or holiday.');
        END IF;
    END BEFORE STATEMENT;

    AFTER STATEMENT IS
    BEGIN
        IF fn_is_workday() THEN
            prc_log_attempt('SALES', v_op, 'ALLOWED');
        END IF;
    END AFTER STATEMENT;

END trg_block_sales;
/