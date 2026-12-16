-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Phase 6 - Security and SQL Injection

-- 1. VULNERABLE PROCEDURE (Bad Practice)
-- It uses string concatenation. A hacker can type a special string to break it.
CREATE OR REPLACE PROCEDURE prc_vulnerable_search (p_name IN VARCHAR2) IS
    v_sql VARCHAR2(1000);
    v_count NUMBER;
BEGIN
    v_sql := 'SELECT COUNT(*) FROM PRODUCTS WHERE ProductName = ''' || p_name || '''';
    EXECUTE IMMEDIATE v_sql INTO v_count;
    DBMS_OUTPUT.PUT_LINE('Found: ' || v_count || ' products.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- 2. SECURE PROCEDURE (Good Practice)
-- It uses a Bind Variable (:1). The input is treated as text, not code.
CREATE OR REPLACE PROCEDURE prc_secure_search (p_name IN VARCHAR2) IS
    v_sql VARCHAR2(1000);
    v_count NUMBER;
BEGIN
    v_sql := 'SELECT COUNT(*) FROM PRODUCTS WHERE ProductName = :1';
    EXECUTE IMMEDIATE v_sql INTO v_count USING p_name;
    DBMS_OUTPUT.PUT_LINE('Found: ' || v_count || ' products.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/