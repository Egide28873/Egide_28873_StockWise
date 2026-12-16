# StockWise - Inventory and Sales Management System

## 1. Identity

- Project Title: StockWise - Inventory and Sales Management System
- Student Name: Egide Niyonzima
- Student ID: 28873
- Group: Monday (Group I)
- PDB Name: mon_28873_egide_stockwise_db
- Database User: egide_admin
- Course: INSY 8311 - Database Development with PL/SQL
- Instructor: Eric Maniraguha
- Institution: Adventist University of Central Africa (AUCA)

---

## 2. Problem and Objectives

### Problem Statement

Small and medium businesses often struggle to manage inventory, sales, purchases, and supplier records accurately. Manual tracking or poorly designed spreadsheets lead to stockouts, overstocking, inaccurate revenue calculations, and a lack of security or audit trails when unauthorized changes occur.

### Main Objective

Design and implement a normalized, secure, and automated Oracle PL/SQL database system called StockWise in a dedicated Pluggable Database (PDB), integrated with an interactive user interface and full auditing capabilities.

### Specific Objectives

1. Clean and load raw inventory data into a normalized 3NF Oracle PDB.
2. Implement PL/SQL procedures, functions, packages, explicit cursors, bulk processing, and window-function analytics.
3. Enforce business rules using triggers that block weekday and holiday modifications and log all attempts to an audit table.
4. Apply database security measures, including privilege control and SQL injection prevention using bind variables.
5. Build an interactive Streamlit User Interface connected live to the Oracle PDB.

---

## 3. Data Source

- Raw Dataset File: data/raw/stockwise_raw_dataset.csv
- Dataset Card: data/raw/dataset_card.md
- Dataset Link, Licence and Size: refer to data/raw/dataset_card.md for the full source link, licence, and record count.

---

## 4. Business Process

- Modeling Tool: draw.io (or the tool used in Phase I)
- Process Diagram: docs/business_process/business_process_diagram.pdf
- Process Explanation: docs/business_process/business_process_explanation.pdf

---

## 5. Database Design

- Entity Relationship Diagram: docs/design/erd.png
- Data Dictionary: docs/design/data_dictionary.md
- Normalization from UNF to 3NF: docs/design/normalization.md
- Field Mapping: docs/design/field_mapping.md
- Data Quality Report: docs/design/data_quality_report.md

### Main Tables in 3NF

- CATEGORIES - Product categories
- SUPPLIERS - Supplier details
- CUSTOMERS - Customer details
- PRODUCTS - Product catalog, pricing, and stock levels
- SALES - Sales headers
- SALES_DETAILS - Line items for each sale
- PURCHASES - Purchase headers
- PURCHASE_DETAILS - Line items for purchases
- HOLIDAYS - Public and test holidays used by the weekday and holiday rule
- AUDIT_LOG - Security and trigger audit trail

---

## 6. How to Run

Run the scripts in this exact order in Oracle SQL Developer or SQL Plus.

### Phase A - PDB and Environment Setup (Run as SYSDBA)

1. database/setup/01_create_pdb.sql
2. database/setup/02_create_user.sql
3. database/setup/03_tablespaces.sql
4. database/setup/04_archive_log.sql
5. database/setup/05_verify.sql

### Phase B - DDL (Connect as egide_admin to mon_28873_egide_stockwise_db)

6. database/ddl/01_create_tables.sql
7. database/ddl/02_constraints.sql
8. database/ddl/03_indexes.sql
9. database/ddl/04_views.sql

### Phase C - DML and Data Loading

10. database/dml/05_staging_load.sql
11. database/dml/06_clean.sql
12. database/dml/07_load_tables.sql

### Phase D - PL/SQL Business Logic

13. plsql/procedures/01_procedures.sql
14. plsql/procedures/02_bulk_cursor.sql
15. plsql/functions/01_functions.sql
16. plsql/packages/01_package.sql
17. plsql/analytics/01_window_functions.sql

### Phase E - Triggers, Auditing and Security

18. plsql/triggers/01_setup_audit.sql
19. plsql/triggers/02_date_function_and_triggers.sql
20. plsql/triggers/03_security.sql
21. plsql/triggers/04_trace_test.sql

### Phase F - Tests and Audit Queries

22. database/tests/08_constraint_tests.sql
23. database/tests/09_cascade_tests.sql
24. database/tests/10_validation.sql
25. queries/audit_queries.sql

### Phase G - Innovation User Interface (Streamlit)

Open a terminal in the innovation folder and run:

cd innovation
python -m pip install -r requirements.txt
python -m streamlit run app.py

Then open your browser at http://localhost:8501

Note: make sure the .env file contains DB_USER, DB_PASSWORD and DB_DSN. Never commit the .env file to GitHub.

---

## 7. PL/SQL, Triggers and Security Summary

- Procedures: prc_record_sale validates stock, records the sale, and deducts stock. prc_apply_discount modifies price. prc_restock_product adds stock. prc_bulk_replenish uses an explicit cursor with BULK COLLECT and FORALL. prc_log_attempt writes audit entries. prc_secure_search and prc_vulnerable_search demonstrate secure and insecure dynamic SQL.
- Functions: fn_check_stock_status returns LOW STOCK or OK. fn_calculate_sale_total returns revenue for a sale. fn_get_supplier_city returns the supplier city. fn_is_workday enforces the weekday and holiday rule.
- Package: pkg_stockwise exposes the public function fn_get_total_inventory_value and public procedure prc_update_product_price, and hides the private helper get_expensive_product_count.
- Triggers: trg_block_products, trg_block_customers and the compound trigger trg_block_sales block INSERT, UPDATE and DELETE on weekdays and holidays through fn_is_workday, recording DENIED or ALLOWED in AUDIT_LOG.
- Auditing: AUDIT_LOG is written by prc_log_attempt using PRAGMA AUTONOMOUS_TRANSACTION so denied attempts are stored even when the main transaction rolls back.
- Security: prc_secure_search uses bind variables to prevent SQL injection. Access control is managed through the dedicated egide_admin user and privileges.

---

## 8. Innovation

- What it does: Interactive Streamlit user interface connected live to the Oracle PDB. Users can call PL/SQL procedures, view live KPIs, stock status alerts, window-function analytics, audit log, and explore tables.
- Tool Used: Python 3, Streamlit, python-oracledb, Pandas.
- Folder: innovation/
- Documentation: innovation/README.md

---

## 9. Data Pipeline, Challenges and Future Work

### Data Pipeline

See the full 8-stage diagram: docs/pipeline/data_pipeline.png

Stages:

1. Data Source
2. Quality Check and Design
3. Database
4. Cleaning and Loading
5. Business Logic
6. Rules, Security and Auditing
7. Innovation
8. Final Results

### Challenges Faced and Solutions

1. Data Quality Issues: raw CSV contained duplicates and inconsistent formats. Solved using staging tables and cleaning scripts.
2. Mutating Table Error: row-level triggers on SALES could cause mutating table errors. Solved with a compound trigger named trg_block_sales.
3. Logging Denied Transactions: standard inserts roll back when a trigger raises an error. Solved with PRAGMA AUTONOMOUS_TRANSACTION in prc_log_attempt.
4. Secure UI Integration: connecting Python to Oracle without bypassing PL/SQL rules or exposing passwords. Solved with .env, bind variables, and procedure-only calls.

### Future Work

1. Add role-based authentication and multi-user login in the UI.
2. Schedule automated low-stock email alerts using DBMS_SCHEDULER and UTL_MAIL.
3. Add demand forecasting and predictive analytics using Oracle Machine Learning or Python.
4. Integrate Grafana or Oracle Enterprise Manager for real-time database security monitoring.

---

## 10. References (APA)

- Oracle Corporation. (2024). Oracle Database PL/SQL Language Reference 21c. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/
- Oracle Corporation. (2024). Oracle Database Security Guide 21c. https://docs.oracle.com/en/database/oracle/oracle-database/21/dbseg/
- Streamlit Inc. (2024). Streamlit documentation. https://docs.streamlit.io/
- Python Software Foundation. (2024). python-oracledb documentation. https://python-oracledb.readthedocs.io/
