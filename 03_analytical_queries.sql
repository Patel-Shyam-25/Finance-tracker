-- ============================================================
-- Personal Finance Tracker - Analytical Queries
-- ============================================================


-- ============================================================
-- QUERY 1: Full transaction history for a user with account
--          and category details (JOIN across all tables)
-- ============================================================
SELECT
    u.FirstName + ' ' + u.LastName   AS UserName,
    a.AccountName,
    a.AccountType,
    t.TransactionDate,
    t.Description,
    t.TransactionType,
    c.CategoryName,
    c.CategoryType,
    t.Amount
FROM dbo.Transactions t
JOIN dbo.Accounts   a ON t.AccountID  = a.AccountID
JOIN dbo.Users      u ON a.UserID     = u.UserID
JOIN dbo.Categories c ON t.CategoryID = c.CategoryID
WHERE u.Email = 'alice.johnson@email.com'
ORDER BY t.TransactionDate DESC;


-- ============================================================
-- QUERY 2: Monthly income vs expenses summary per user
-- ============================================================
SELECT
    u.FirstName + ' ' + u.LastName                    AS UserName,
    FORMAT(t.TransactionDate, 'yyyy-MM')              AS Month,
    SUM(CASE WHEN c.CategoryType = 'Income'  THEN t.Amount ELSE 0 END) AS TotalIncome,
    SUM(CASE WHEN c.CategoryType = 'Expense' THEN t.Amount ELSE 0 END) AS TotalExpenses,
    SUM(CASE WHEN c.CategoryType = 'Income'  THEN t.Amount ELSE 0 END)
  - SUM(CASE WHEN c.CategoryType = 'Expense' THEN t.Amount ELSE 0 END) AS NetSavings
FROM dbo.Transactions t
JOIN dbo.Accounts   a ON t.AccountID  = a.AccountID
JOIN dbo.Users      u ON a.UserID     = u.UserID
JOIN dbo.Categories c ON t.CategoryID = c.CategoryID
GROUP BY u.UserID, u.FirstName, u.LastName, FORMAT(t.TransactionDate, 'yyyy-MM')
ORDER BY UserName, Month;


-- ============================================================
-- QUERY 3: Top spending categories for each user
-- ============================================================
SELECT
    u.FirstName + ' ' + u.LastName AS UserName,
    c.CategoryName,
    COUNT(*)                        AS TransactionCount,
    SUM(t.Amount)                   AS TotalSpent,
    ROUND(SUM(t.Amount) * 100.0 /
        SUM(SUM(t.Amount)) OVER (PARTITION BY u.UserID), 2) AS PctOfTotalSpend
FROM dbo.Transactions t
JOIN dbo.Accounts   a ON t.AccountID  = a.AccountID
JOIN dbo.Users      u ON a.UserID     = u.UserID
JOIN dbo.Categories c ON t.CategoryID = c.CategoryID
WHERE c.CategoryType = 'Expense'
GROUP BY u.UserID, u.FirstName, u.LastName, c.CategoryName
ORDER BY UserName, TotalSpent DESC;


-- ============================================================
-- QUERY 4: Running balance over time using window functions
-- ============================================================
SELECT
    a.AccountName,
    t.TransactionDate,
    t.Description,
    t.TransactionType,
    t.Amount,
    SUM(
        CASE WHEN t.TransactionType = 'Credit' THEN  t.Amount
             WHEN t.TransactionType = 'Debit'  THEN -t.Amount
        END
    ) OVER (
        PARTITION BY t.AccountID
        ORDER BY t.TransactionDate, t.TransactionID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningBalance
FROM dbo.Transactions t
JOIN dbo.Accounts a ON t.AccountID = a.AccountID
WHERE a.AccountName = 'Alice Checking'
ORDER BY t.TransactionDate, t.TransactionID;


-- ============================================================
-- QUERY 5: Accounts with balance below a warning threshold
-- ============================================================
SELECT
    u.FirstName + ' ' + u.LastName AS UserName,
    a.AccountName,
    a.AccountType,
    a.Balance,
    CASE
        WHEN a.Balance < 0      THEN 'Overdrawn'
        WHEN a.Balance < 500    THEN 'Low Balance'
        WHEN a.Balance < 1000   THEN 'Warning'
        ELSE                         'Healthy'
    END AS BalanceStatus
FROM dbo.Accounts a
JOIN dbo.Users u ON a.UserID = u.UserID
ORDER BY a.Balance ASC;


-- ============================================================
-- QUERY 6: Average transaction amount by category and type
--          (with HAVING filter)
-- ============================================================
SELECT
    c.CategoryName,
    c.CategoryType,
    COUNT(*)                        AS TotalTransactions,
    ROUND(AVG(t.Amount), 2)         AS AvgAmount,
    MIN(t.Amount)                   AS MinAmount,
    MAX(t.Amount)                   AS MaxAmount
FROM dbo.Transactions t
JOIN dbo.Categories c ON t.CategoryID = c.CategoryID
GROUP BY c.CategoryID, c.CategoryName, c.CategoryType
HAVING COUNT(*) > 1
ORDER BY c.CategoryType, TotalTransactions DESC;


-- ============================================================
-- QUERY 7: Users who spent more than they earned in any month
-- ============================================================
WITH MonthlySummary AS (
    SELECT
        u.UserID,
        u.FirstName + ' ' + u.LastName          AS UserName,
        FORMAT(t.TransactionDate, 'yyyy-MM')     AS Month,
        SUM(CASE WHEN c.CategoryType = 'Income'  THEN t.Amount ELSE 0 END) AS TotalIncome,
        SUM(CASE WHEN c.CategoryType = 'Expense' THEN t.Amount ELSE 0 END) AS TotalExpenses
    FROM dbo.Transactions t
    JOIN dbo.Accounts   a ON t.AccountID  = a.AccountID
    JOIN dbo.Users      u ON a.UserID     = u.UserID
    JOIN dbo.Categories c ON t.CategoryID = c.CategoryID
    GROUP BY u.UserID, u.FirstName, u.LastName, FORMAT(t.TransactionDate, 'yyyy-MM')
)
SELECT
    UserName,
    Month,
    TotalIncome,
    TotalExpenses,
    TotalExpenses - TotalIncome AS Deficit
FROM MonthlySummary
WHERE TotalExpenses > TotalIncome
ORDER BY Deficit DESC;
