
-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task 1: Create PDB

-- Run as SYSDBA in CDB$ROOT

CREATE PLUGGABLE DATABASE mon_28873_egide_stockwise_db
ADMIN USER egide_admin
IDENTIFIED BY Egide
ROLES = (DBA)
FILE_NAME_CONVERT = (
'C:\APP\HP\PRODUCT\21C\ORADATA\XE\PDBSEED\',
'C:\APP\HP\PRODUCT\21C\ORADATA\XE\MON_28873_EGIDE_STOCKWISE_DB\'
);

ALTER PLUGGABLE DATABASE mon_28873_egide_stockwise_db OPEN;

ALTER PLUGGABLE DATABASE mon_28873_egide_stockwise_db SAVE STATE;
