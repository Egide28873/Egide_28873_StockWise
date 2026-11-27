
-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task 4: Archive Logging

/*
ARCHIVELOG mode is configured at the CDB level.
It cannot be enabled for only one PDB.
Changing this setting affects the entire container database.
The following commands were used on the local Oracle XE installation.
*/

-- Run as SYSDBA in CDB$ROOT.
-- These are the steps used to enable ARCHIVELOG mode.
-- Do not execute again if already enabled.

-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;

SELECT NAME, LOG_MODE
FROM V$DATABASE;
