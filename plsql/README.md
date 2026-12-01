# Phase 5 – PL/SQL Development Design Document

**Project:** StockWise – Inventory Management and Replenishment System
**Student:** Egide Niyonzima
**Student ID:** 28873

## Design Questions

### 1. Which business problem does each of your procedures and functions solve, and why should that logic live in the database rather than in the application?

Our procedures and functions solve core inventory and sales problems:

- **Functions** (e.g., `fn_check_stock_status`, `fn_calculate_sale_total`) handle calculations and validations.
- **Procedures** (e.g., `prc_record_sale`, `prc_bulk_replenish`) handle complex multi-step data modifications.

This logic must live in the database to ensure **data integrity and consistency**. If a sale is processed via a web application, a mobile app, or directly in SQL Developer, the database procedures guarantee that the stock is deducted correctly and the sale is recorded identically every time. It prevents application-level bugs from corrupting the data and centralizes the business rules.

### 2. How will your code keep working if the data type or size of a column changes later?

To ensure the code is resilient to schema changes, we use **anchored declarations** using `%TYPE` and `%ROWTYPE`.
For example, instead of hardcoding a parameter as `NUMBER(10)`, we declare it as `p_product_id IN PRODUCTS.ProductID%TYPE`. If the `ProductID` column is later expanded to `NUMBER(15)`, the PL/SQL code will automatically adapt without requiring any modifications or recompilation.

### 3. Which values in your code might change in the future, and how will you avoid writing them directly into the code?

Values such as maximum discount percentages or default restock quantities might change based on business policy. We avoid hardcoding these by using **named constants**. For example, inside the package, we define `c_max_restock CONSTANT NUMBER := 100;`. If the business decides to change the restock limit, it is updated in one central location rather than searching through hundreds of lines of code.

### 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

Our subprograms handle both predefined and user-defined exceptions:

- **Predefined:** `NO_DATA_FOUND` (e.g., product ID does not exist).
- **User-defined:** We raise custom exceptions for business rule violations (e.g., `e_insufficient_stock`).
  We use the `EXCEPTION` block to catch these errors and use `RAISE_APPLICATION_ERROR(-20001, 'Clear message here')`. This ensures the user sees a friendly message like _"Error: Not enough stock available"_ instead of a raw Oracle stack trace.

### 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

In this project, `COMMIT` is placed at the end of the main transactional procedures (e.g., `prc_record_sale`). This is done to guarantee **atomicity**. The procedure inserts into `SALES`, inserts into `SALES_DETAILS`, and updates `PRODUCTS`. If a failure occurs halfway through, the `EXCEPTION` block triggers a `ROLLBACK`, ensuring the database never ends up with a sale recorded but no stock deducted.

### 6. What does each window-function result tell you about your business, and what decision could someone make from it?

- **`RANK()`**: Identifies the top-selling products. _Decision:_ The manager knows which products to prioritize for restocking to avoid missing out on high-demand sales.
- **`SUM() OVER()` (Running Total)**: Calculates cumulative daily revenue. _Decision:_ Helps the manager track if the store is on pace to meet its monthly financial targets.
- **`LAG()`**: Compares the current sale quantity to the previous sale of the same product. _Decision:_ Helps identify sudden drops or spikes in demand for specific items.
- **`DENSE_RANK()`**: Ranks product categories by total monetary value in stock. _Decision:_ Shows the manager where the most cash is tied up in inventory.

### 7. How will you prove that every object you created compiled without errors?

We prove compilation by querying the `USER_OBJECTS` data dictionary view:
`SELECT object_name, object_type, status FROM user_objects WHERE status = 'INVALID';`
If this query returns zero rows, all objects have successfully compiled with a `VALID` status. Additionally, we use the `SHOW ERRORS` command in SQL Developer immediately after creation.

### 8. What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?

- **Procedures:** `prc_` (e.g., `prc_record_sale`)
- **Functions:** `fn_` (e.g., `fn_calculate_sale_total`)
- **Packages:** `pkg_` (e.g., `pkg_stockwise`)
- **Parameters:** `p_` (e.g., `p_product_id`)
- **Variables:** `v_` (e.g., `v_current_stock`)
- **Constants:** `c_` (e.g., `c_tax_rate`)
- **Exceptions:** `e_` (e.g., `e_insufficient_stock`)
- **Cursors:** `c_` (e.g., `c_low_stock`)

A strict naming convention is critical for **maintainability and readability**. It allows any developer to immediately identify the scope and purpose of a variable or object, reducing the risk of bugs (such as confusing a parameter with a local variable).
