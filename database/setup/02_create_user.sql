
-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task 2: Configure PDB Administrator

-- Run as SYSDBA

ALTER SESSION SET CONTAINER =
mon_28873_egide_stockwise_db;

ALTER USER egide_admin
IDENTIFIED BY Egide
ACCOUNT UNLOCK;

GRANT DBA TO egide_admin;

-- Verify administrator
SELECT USERNAME, ACCOUNT_STATUS
FROM DBA_USERS
WHERE USERNAME = 'EGIDE_ADMIN';

SELECT GRANTED_ROLE
FROM DBA_ROLE_PRIVS
WHERE GRANTEE = 'EGIDE_ADMIN';
