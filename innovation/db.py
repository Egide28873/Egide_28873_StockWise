import os
import oracledb
from dotenv import load_dotenv

load_dotenv()

DB_USER = os.getenv("DB_USER", "egide_admin").strip()
DB_PASSWORD = os.getenv("DB_PASSWORD", "").strip()
DB_DSN = os.getenv("DB_DSN", "localhost:1521/mon_28873_egide_stockwise_db").strip().rstrip("~")

def get_connection():
    """Return a connection to the StockWise Oracle PDB."""
    if not DB_PASSWORD:
        raise ValueError("Missing DB_PASSWORD in innovation/.env")
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)