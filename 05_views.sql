-- ============================================================
-- Personal Finance Tracker - Views
-- ============================================================


-- ============================================================
-- VIEW 1: Account summary with owner info
-- ============================================================
CREATE OR ALTER VIEW dbo.vw_AccountSummary AS
SELECT
    u.UserID,
    u.FirstName + ' ' + u.LastName   AS UserName,
    u.Email,
    a.AccountID,
    a.AccountName,
    a.AccountType,
    a.Balance,
    a.CurrencyCode,
    CASE
        WHEN a.Balance < 0    THEN 'Overdrawn'
        WHEN a.Balance < 500  THEN 'Low'
        WHEN a.Balance < 2000 THEN 'Medium'
        ELSE                       'Good'
    END AS BalanceStatus,
    a.CreatedAt AS AccountCreatedAt
FROM dbo.Accounts a
JOIN dbo.Users u ON a.UserID = u.UserID;
GO


-- ============================================================
-- VIEW 2: Full transaction detail (readable, joined view)
-- ============================================================
CREATE OR ALTER VIEW dbo.vw_TransactionDetail AS
SELECT
    t.TransactionID,
    u.FirstName + ' ' + u.LastName  AS UserName,
    a.AccountName,
    a.AccountType,
    t.TransactionDate,
    DATENAME(MONTH, t.TransactionDate) + ' ' + CAST(YEAR(t.TransactionDate) AS NVARCHAR) AS MonthYear,
    t.Description,
    t.TransactionType,
    c.CategoryName,
    c.CategoryType,
    t.Amount
FROM dbo.Transactions t
JOIN dbo.Accounts   a ON t.AccountID  = a.AccountID
JOIN dbo.Users      u ON a.UserID     = u.UserID
JOIN dbo.Categories c ON t.CategoryID = c.CategoryID;
GO


-- ============================================================
-- VIEW 3: Monthly spending by category per user
-- ============================================================
CREATE OR ALTER VIEW dbo.vw_MonthlySpendingByCategory AS
SELECT
    u.UserID,
    u.FirstName + ' ' + u.LastName          AS UserName,
    FORMAT(t.TransactionDate, 'yyyy-MM')     AS YearMonth,
    c.CategoryName,
    c.CategoryType,
    COUNT(*)                                 AS TransactionCount,
    SUM(t.Amount)                            AS TotalAmount
FROM dbo.Transactions t
JOIN dbo.Accounts   a ON t.AccountID  = a.AccountID
JOIN dbo.Users      u ON a.UserID     = u.UserID
JOIN dbo.Categories c ON t.CategoryID = c.CategoryID
GROUP BY
    u.UserID,
    u.FirstName,
    u.LastName,
    FORMAT(t.TransactionDate, 'yyyy-MM'),
    c.CategoryName,
    c.CategoryType;
GO


-- ============================================================
-- VIEW 4: Net worth snapshot per user (sum of all accounts)
-- ============================================================
CREATE OR ALTER VIEW dbo.vw_NetWorthByUser AS
SELECT
    u.UserID,
    u.FirstName + ' ' + u.LastName          AS UserName,
    u.Email,
    SUM(a.Balance)                           AS TotalNetWorth,
    SUM(CASE WHEN a.Balance > 0 THEN a.Balance ELSE 0 END)  AS TotalAssets,
    SUM(CASE WHEN a.Balance < 0 THEN a.Balance ELSE 0 END)  AS TotalLiabilities,
    COUNT(a.AccountID)                       AS NumberOfAccounts
FROM dbo.Users u
LEFT JOIN dbo.Accounts a ON u.UserID = a.UserID
GROUP BY u.UserID, u.FirstName, u.LastName, u.Email;
GO


-- ============================================================
-- Example Queries using Views (uncomment to run)
-- ============================================================

-- See all accounts and their status
-- SELECT * FROM dbo.vw_AccountSummary ORDER BY UserName, AccountType;

-- See all transactions for Bob
-- SELECT * FROM dbo.vw_TransactionDetail WHERE UserName = 'Bob Smith' ORDER BY TransactionDate DESC;

-- See monthly category breakdown for Alice
-- SELECT * FROM dbo.vw_MonthlySpendingByCategory WHERE UserName = 'Alice Johnson' ORDER BY YearMonth, TotalAmount DESC;

-- See net worth for all users
-- SELECT * FROM dbo.vw_NetWorthByUser ORDER BY TotalNetWorth DESC;
