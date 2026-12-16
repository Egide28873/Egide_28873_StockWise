# StockWise Innovation - Interactive User Interface

## Student Information

- Student Name: Egide Niyonzima
- Student ID: 28873
- Group: Monday (Group I)
- Project: StockWise
- PDB Name: mon_28873_egide_stockwise_db
- Database User: egide_admin

## What the Innovation Does

This innovation is a live interactive web interface built with Streamlit that connects directly to our Oracle 21c Pluggable Database (PDB) named mon_28873_egide_stockwise_db. It allows users to view, operate, and monitor StockWise data outside of SQL Developer.

The interface has four main sections:

1. Operations (PL/SQL) - Calls stored procedures and packages such as prc_record_sale, prc_apply_discount, prc_restock_product, prc_bulk_replenish, and pkg_stockwise.prc_update_product_price.
2. Dashboard and Analytics - Displays live KPIs using pkg_stockwise.fn_get_total_inventory_value, product stock status using fn_check_stock_status, and window-function analytics using RANK, DENSE_RANK, and LAG.
3. Security and Audit - Shows the AUDIT_LOG table filtered by ALLOWED or DENIED results, and demonstrates SQL injection protection comparing prc_secure_search (bind variables) with prc_vulnerable_search.
4. Data Explorer - Allows live viewing of all 10 StockWise tables.

## How Business Rules Are Enforced

The interface does not bypass any database rules. Every action calls PL/SQL procedures, and the Phase VI triggers trg_block_products, trg_block_customers, and trg_block_sales enforce the weekday and holiday restriction through fn_is_workday. Every attempt, whether allowed or denied, is written to AUDIT_LOG by prc_log_attempt using an autonomous transaction.

## Tools and Versions Used

- Python 3.13
- Streamlit 1.40 or newer
- python-oracledb 2.5 or newer
- Pandas 2.2 or newer
- python-dotenv 1.0 or newer

## How to Connect to the PDB

1. Copy the file .env.example to .env inside the innovation folder.
2. Fill in your database credentials in .env:

DB_USER=egide_admin
DB_PASSWORD=your_password_here
DB_DSN=localhost:1521/mon_28873_egide_stockwise_db

3. Do not commit the .env file to GitHub. Passwords and secrets must never be pushed to the repository.
4. Make sure the PDB is open before starting the app.

## How to Run the Interface

Open a terminal inside the innovation folder and run:

cd innovation
python -m pip install -r requirements.txt
python -m streamlit run app.py

Then open your browser at http://localhost:8501

## Screenshots

All working screenshots are stored in innovation/screenshots/ and show the live interface connected to the PDB mon_28873_egide_stockwise_db.
