-- Student: Egide Niyonzima
-- Student ID: 28873
-- Group: Monday
-- Project: StockWise
-- Task: Audit Log Queries

-- Query 1: View all audit logs (most recent first)
SELECT * FROM AUDIT_LOG ORDER BY LogDate DESC;

-- Query 2: View only the DENIED attempts
SELECT * FROM AUDIT_LOG WHERE Result = 'DENIED' ORDER BY LogDate DESC;

-- Query 3: Count how many times a specific user tried to break the rules
SELECT UserName, COUNT(*) as Denied_Attempts 
FROM AUDIT_LOG 
WHERE Result = 'DENIED' 
GROUP BY UserName;