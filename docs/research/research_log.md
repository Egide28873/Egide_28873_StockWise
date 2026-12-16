# Research Log - StockWise

## Project Information

- Student: Egide Niyonzima
- Student ID: 28873
- Group: Monday (Group I)
- Project: StockWise - Inventory and Sales Management System
- PDB: mon_28873_egide_stockwise_db

## Research Topic

Design and implementation of a secure, normalized Oracle PL/SQL inventory and sales management system with automated business rules, auditing, and an interactive user interface.

## Research Questions

1. How to design a 3NF database schema for inventory, sales, purchases, suppliers, and customers?
2. How to automate stock validation and sales recording using Oracle PL/SQL procedures and packages?
3. How to enforce weekday and holiday business rules using triggers without mutating table errors?
4. How to ensure denied transactions are still recorded in an audit log?
5. How to prevent SQL injection in PL/SQL dynamic SQL?
6. How to connect an external user interface safely to an Oracle PDB without bypassing database rules?

## Key Findings and Sources

### 1. Oracle PL/SQL Language Reference (Oracle 21c)

- Procedures, functions, packages, and triggers are stored inside the database and run close to the data.
- Packages hide private helper functions and expose only public subprograms.
- Compound triggers solve mutating table errors because they combine statement-level and row-level timing in one object.
- Source: Oracle Corporation. (2024). Oracle Database PL/SQL Language Reference 21c.

### 2. Autonomous Transactions for Auditing

- PRAGMA AUTONOMOUS_TRANSACTION allows an audit insert to commit independently.
- This is critical when a trigger raises an application error and rolls back the main transaction.
- Source: Oracle Corporation. (2024). Oracle Database PL/SQL Language Reference 21c, Autonomous Transactions.

### 3. Explicit Cursors and Bulk Processing

- BULK COLLECT fetches many rows at once into a collection.
- FORALL performs bulk updates faster than row-by-row loops.
- Source: Oracle Corporation. (2024). Oracle Database PL/SQL Language Reference 21c.

### 4. Window Functions for Analytics

- RANK, DENSE_RANK, and LAG support ranking and trend analysis without self-joins.
- Source: Oracle Corporation. (2024). Oracle Database SQL Language Reference 21c.

### 5. SQL Injection Prevention

- String concatenation in EXECUTE IMMEDIATE is unsafe.
- Bind variables using USING prevent user input from being treated as SQL code.
- Source: Oracle Corporation. (2024). Oracle Database Security Guide 21c.

### 6. Database Security and Access Control

- Separate PDB administrator egide_admin with controlled privileges.
- Least privilege principle applied for schema objects.
- Source: Oracle Corporation. (2024). Oracle Database Security Guide 21c.

### 7. Python and Oracle Integration

- python-oracledb connects directly to Oracle PDB using a DSN.
- callproc executes stored procedures safely.
- Streamlit provides a fast interactive dashboard layer.
- Source: Python Software Foundation. (2024). python-oracledb documentation; Streamlit Inc. (2024). Streamlit documentation.

## Research Conclusions

The research confirmed that keeping business logic inside Oracle PL/SQL, using compound triggers, autonomous audit logging, bind variables, and a controlled UI layer produces a secure, auditable, and maintainable StockWise system.

## References

- Oracle Corporation. (2024). Oracle Database PL/SQL Language Reference 21c.
- Oracle Corporation. (2024). Oracle Database SQL Language Reference 21c.
- Oracle Corporation. (2024). Oracle Database Security Guide 21c.
- Python Software Foundation. (2024). python-oracledb documentation.
- Streamlit Inc. (2024). Streamlit documentation.
