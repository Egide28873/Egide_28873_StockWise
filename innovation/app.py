import streamlit as st
import pandas as pd
import oracledb
from db import get_connection

st.set_page_config(
    page_title="StockWise | Inventory System",
    page_icon="📦",
    layout="wide",
    initial_sidebar_state="expanded"
)

# Custom CSS for a clean professional look
st.markdown("""
<style>
    .main-header {
        font-size: 2.2rem;
        font-weight: 700;
        color: #1E3A8A;
        margin-bottom: 0.2rem;
    }
    .sub-header {
        font-size: 0.95rem;
        color: #64748B;
        margin-bottom: 1.5rem;
    }
    .kpi-card {
        background-color: #F8FAFC;
        border: 1px solid #E2E8F0;
        border-radius: 10px;
        padding: 1rem;
        text-align: center;
        box-shadow: 0 1px 2px rgba(0,0,0,0.03);
    }
    .kpi-value {
        font-size: 1.6rem;
        font-weight: 700;
        color: #1E3A8A;
    }
    .kpi-label {
        font-size: 0.85rem;
        color: #64748B;
    }
</style>
""", unsafe_allow_html=True)


def run_query(sql, params=None):
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params or {})
            cols = [d[0] for d in cur.description]
            rows = cur.fetchall()
            return pd.DataFrame(rows, columns=cols)


def get_scalar(sql, params=None):
    df = run_query(sql, params)
    return df.iloc[0, 0] if not df.empty else None


def style_stock_status(df):
    return df.style.map(
        lambda v: "color: red; font-weight: bold;" if v == "LOW STOCK" else "",
        subset=["STOCKSTATUS"]
    )


def style_audit_result(df):
    return df.style.map(
        lambda v: "color: #DC2626; font-weight: bold;" if v == "DENIED" else "color: #16A34A;",
        subset=["RESULT"]
    )


# -------------------------
# HEADER
# -------------------------
st.markdown('<div class="main-header">📦 StockWise — Interactive Inventory System</div>', unsafe_allow_html=True)
st.markdown(
    '<div class="sub-header">Egide Niyonzima &nbsp;|&nbsp; Student ID: 28873 &nbsp;|&nbsp; '
    'Group: Monday &nbsp;|&nbsp; PDB: <code>mon_28873_egide_stockwise_db</code></div>',
    unsafe_allow_html=True
)

# -------------------------
# SIDEBAR
# -------------------------
st.sidebar.title("🔌 Database Connection")
st.sidebar.markdown("**PDB:** `mon_28873_egide_stockwise_db`")
st.sidebar.markdown("**User:** `egide_admin`")

if st.sidebar.button("🔄 Test Connection", use_container_width=True):
    try:
        df = run_query("""
            SELECT USER AS db_user,
                   SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
                   TO_CHAR(SYSDATE, 'DY DD-MON-YYYY HH24:MI') AS db_time
            FROM DUAL
        """)
        row = df.iloc[0]
        st.sidebar.success(f"Connected to **{row['PDB_NAME']}**")
        st.sidebar.caption(f"User: `{row['DB_USER']}` · Time: {row['DB_TIME']}")
    except Exception as e:
        st.sidebar.error(f"Connection error: {e}")

st.sidebar.divider()
st.sidebar.info(
    "💡 **Demo Tip:** Try modifying Products or Sales on a weekday/holiday. "
    "The trigger will block it and log `DENIED` in `AUDIT_LOG`."
)

# -------------------------
# TOP KPI CARDS
# -------------------------
try:
    kpi_df = run_query("""
        SELECT
            (SELECT COUNT(*) FROM PRODUCTS) AS Total_Products,
            (SELECT COUNT(*) FROM CUSTOMERS) AS Total_Customers,
            (SELECT COUNT(*) FROM SALES) AS Total_Sales,
            NVL(pkg_stockwise.fn_get_total_inventory_value, 0) AS Total_Inventory_Value,
            (SELECT COUNT(*) FROM PRODUCTS WHERE CurrentStock <= MinimumStock) AS Low_Stock_Count
        FROM DUAL
    """)
    k = kpi_df.iloc[0]
    c1, c2, c3, c4, c5 = st.columns(5)
    c1.markdown(f'<div class="kpi-card"><div class="kpi-value">{int(k["TOTAL_PRODUCTS"])}</div><div class="kpi-label">Products</div></div>', unsafe_allow_html=True)
    c2.markdown(f'<div class="kpi-card"><div class="kpi-value">{int(k["TOTAL_CUSTOMERS"])}</div><div class="kpi-label">Customers</div></div>', unsafe_allow_html=True)
    c3.markdown(f'<div class="kpi-card"><div class="kpi-value">{int(k["TOTAL_SALES"])}</div><div class="kpi-label">Sales</div></div>', unsafe_allow_html=True)
    c4.markdown(f'<div class="kpi-card"><div class="kpi-value">{float(k["TOTAL_INVENTORY_VALUE"]):,.0f}</div><div class="kpi-label">Inventory Value</div></div>', unsafe_allow_html=True)
    c5.markdown(f'<div class="kpi-card"><div class="kpi-value">{int(k["LOW_STOCK_COUNT"])}</div><div class="kpi-label">Low Stock Items</div></div>', unsafe_allow_html=True)
except Exception as e:
    st.warning(f"Could not load KPIs: {e}")

st.write("")

# -------------------------
# TABS
# -------------------------
tab1, tab2, tab3, tab4 = st.tabs([
    "🛠 Operations (PL/SQL)",
    "📊 Dashboard & Analytics",
    "🔒 Security & Audit",
    "📋 Data Explorer"
])

# =========================================================
# TAB 1: OPERATIONS
# =========================================================
with tab1:
    st.subheader("Execute PL/SQL Business Operations")
    st.caption("All operations call your real procedures/packages. Database triggers enforce weekday/holiday rules.")

    col1, col2 = st.columns(2)

    with col1:
        with st.expander("🛒 1. Record a Sale — `prc_record_sale`", expanded=True):
            cust_id = st.number_input("Customer ID", min_value=1, value=1, key="cust_id")
            prod_id = st.number_input("Product ID", min_value=1, value=1, key="prod_id")
            qty = st.number_input("Quantity", min_value=1, value=1, key="qty")
            if st.button("Submit Sale", use_container_width=True):
                try:
                    with get_connection() as conn:
                        cur = conn.cursor()
                        sale_id = cur.var(oracledb.NUMBER)
                        msg = cur.var(str)
                        cur.callproc("prc_record_sale", [cust_id, prod_id, qty, sale_id, msg])
                        st.info(f"SaleID: {sale_id.getvalue()} | {msg.getvalue()}")
                except Exception as e:
                    st.error(f"Blocked/Failed: {e}")

        with st.expander("🏷️ 2. Apply Discount — `prc_apply_discount`"):
            d_prod = st.number_input("Product ID", min_value=1, value=1, key="d_prod")
            d_pct = st.number_input("Discount %", min_value=1, max_value=100, value=10, key="d_pct")
            if st.button("Apply Discount", use_container_width=True):
                try:
                    with get_connection() as conn:
                        cur = conn.cursor()
                        price_var = cur.var(oracledb.NUMBER)
                        cur.callproc("prc_apply_discount", [d_prod, d_pct, price_var])
                        st.success(f"New Unit Price: {price_var.getvalue()}")
                except Exception as e:
                    st.error(f"Blocked/Failed: {e}")

    with col2:
        with st.expander("📦 3. Restock Product — `prc_restock_product`", expanded=True):
            r_prod = st.number_input("Product ID", min_value=1, value=1, key="r_prod")
            r_qty = st.number_input("Add Quantity", min_value=1, value=50, key="r_qty")
            if st.button("Restock Product", use_container_width=True):
                try:
                    with get_connection() as conn:
                        cur = conn.cursor()
                        stock_var = cur.var(oracledb.NUMBER)
                        cur.callproc("prc_restock_product", [r_prod, r_qty, stock_var])
                        st.success(f"New Stock Level: {stock_var.getvalue()}")
                except Exception as e:
                    st.error(f"Blocked/Failed: {e}")

        with st.expander("⚡ 4. Bulk Replenish — `prc_bulk_replenish`"):
            if st.button("Run Bulk Replenish", use_container_width=True):
                try:
                    with get_connection() as conn:
                        cur = conn.cursor()
                        cur.callproc("prc_bulk_replenish")
                    st.success("Bulk replenish executed (100 units added to low-stock items).")
                except Exception as e:
                    st.error(f"Blocked/Failed: {e}")

        with st.expander("💰 5. Update Price via Package — `pkg_stockwise`"):
            p_prod = st.number_input("Product ID", min_value=1, value=1, key="p_prod")
            p_price = st.number_input("New Price", min_value=0.01, value=5000.00, key="p_price")
            if st.button("Update Price via Package", use_container_width=True):
                try:
                    with get_connection() as conn:
                        cur = conn.cursor()
                        cur.callproc("pkg_stockwise.prc_update_product_price", [p_prod, p_price])
                    st.success("Price updated via package.")
                except Exception as e:
                    st.error(f"Blocked/Failed: {e}")

# =========================================================
# TAB 2: DASHBOARD & ANALYTICS
# =========================================================
with tab2:
    st.subheader("📈 Inventory Analytics")

    try:
        df_prod = run_query("""
            SELECT ProductID, ProductName, CurrentStock, MinimumStock, UnitPrice,
                   fn_check_stock_status(ProductID) AS StockStatus
            FROM PRODUCTS
            ORDER BY ProductID
        """)
        st.markdown("**Product Stock Status (`fn_check_stock_status`)**")
        st.dataframe(style_stock_status(df_prod), use_container_width=True)
    except Exception as e:
        st.warning(f"Products unavailable: {e}")

    st.divider()

    colA, colB = st.columns(2)

    with colA:
        st.markdown("**Top Selling Products (`RANK()`)**")
        try:
            df_top = run_query("""
                SELECT p.ProductName,
                       SUM(sd.Quantity) AS TotalUnitsSold,
                       RANK() OVER (ORDER BY SUM(sd.Quantity) DESC) AS Sales_Rank
                FROM PRODUCTS p
                JOIN SALES_DETAILS sd ON p.ProductID = sd.ProductID
                GROUP BY p.ProductName
                ORDER BY Sales_Rank
                FETCH FIRST 10 ROWS ONLY
            """)
            st.dataframe(df_top, use_container_width=True)
            if not df_top.empty:
                st.bar_chart(df_top.set_index("PRODUCTNAME")["TOTALUNITSSOLD"])
        except Exception as e:
            st.warning(f"Analytics unavailable: {e}")

    with colB:
        st.markdown("**Category Stock Value (`DENSE_RANK()`)**")
        try:
            df_cat = run_query("""
                SELECT c.CategoryName,
                       SUM(p.CurrentStock * p.UnitPrice) AS Total_Stock_Value,
                       DENSE_RANK() OVER (ORDER BY SUM(p.CurrentStock * p.UnitPrice) DESC) AS Value_Rank
                FROM CATEGORIES c
                JOIN PRODUCTS p ON c.CategoryID = p.CategoryID
                GROUP BY c.CategoryName
                ORDER BY Value_Rank
            """)
            st.dataframe(df_cat, use_container_width=True)
            if not df_cat.empty:
                st.bar_chart(df_cat.set_index("CATEGORYNAME")["TOTAL_STOCK_VALUE"])
        except Exception as e:
            st.warning(f"Category analytics unavailable: {e}")

    st.divider()

    st.markdown("**Sale Revenue Lookup (`fn_calculate_sale_total`)**")
    sc1, sc2 = st.columns([1, 2])
    sale_lookup = sc1.number_input("SaleID", min_value=1, value=1, key="sale_lookup")
    if sc2.button("Calculate Sale Total"):
        try:
            val = get_scalar("SELECT fn_calculate_sale_total(:1) FROM DUAL", {"1": sale_lookup})
            st.success(f"Total Revenue for SaleID {sale_lookup}: **{val}**")
        except Exception as e:
            st.error(f"Error: {e}")

# =========================================================
# TAB 3: SECURITY & AUDIT
# =========================================================
with tab3:
    st.subheader("🔒 Security Monitoring & Audit Trail")

    colF1, colF2 = st.columns([1, 2])
    filter_result = colF1.selectbox("Filter by Result", ["ALL", "DENIED", "ALLOWED"])
    if colF2.button("🔄 Refresh Audit Log", use_container_width=True):
        st.rerun()

    try:
        if filter_result == "ALL":
            df_audit = run_query("""
                SELECT LogID, UserName, LogDate, TableName, Operation, Result
                FROM AUDIT_LOG
                ORDER BY LogID DESC
                FETCH FIRST 100 ROWS ONLY
            """)
        else:
            df_audit = run_query("""
                SELECT LogID, UserName, LogDate, TableName, Operation, Result
                FROM AUDIT_LOG
                WHERE Result = :1
                ORDER BY LogID DESC
                FETCH FIRST 100 ROWS ONLY
            """, {"1": filter_result})

        st.dataframe(style_audit_result(df_audit), use_container_width=True)
    except Exception as e:
        st.error(f"Audit log unavailable: {e}")

    st.divider()

    st.subheader("🛡️ SQL Injection Protection Demo")
    st.caption("Compare secure bind-variable search vs vulnerable string concatenation.")
    search_term = st.text_input("Product name to search", value="Laptop")

    s1, s2 = st.columns(2)
    if s1.button("✅ Run SECURE Search (Bind Variable)", use_container_width=True):
        try:
            with get_connection() as conn:
                cur = conn.cursor()
                cur.callproc("prc_secure_search", [search_term])
            st.success("Secure search executed safely.")
        except Exception as e:
            st.error(f"Error: {e}")

    if s2.button("⚠️ Run VULNERABLE Search (Demo Only)", use_container_width=True):
        try:
            with get_connection() as conn:
                cur = conn.cursor()
                cur.callproc("prc_vulnerable_search", [search_term])
            st.warning("Vulnerable search executed.")
        except Exception as e:
            st.error(f"Error: {e}")

# =========================================================
# TAB 4: DATA EXPLORER
# =========================================================
with tab4:
    st.subheader("📋 Explore StockWise Tables")
    table_choice = st.selectbox(
        "Select a table to view",
        [
            "PRODUCTS", "CUSTOMERS", "SUPPLIERS", "CATEGORIES",
            "SALES", "SALES_DETAILS", "PURCHASES", "PURCHASE_DETAILS",
            "HOLIDAYS", "AUDIT_LOG"
        ]
    )
    try:
        df_table = run_query(f"SELECT * FROM {table_choice} FETCH FIRST 100 ROWS ONLY")
        st.dataframe(df_table, use_container_width=True)
    except Exception as e:
        st.error(f"Could not load {table_choice}: {e}")