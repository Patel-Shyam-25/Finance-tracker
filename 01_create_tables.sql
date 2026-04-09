-- ============================================================
-- Personal Finance Tracker - Database Schema
-- Azure SQL Database
-- ============================================================

-- Drop tables if they exist (for clean re-runs)
IF OBJECT_ID('dbo.Transactions', 'U') IS NOT NULL DROP TABLE dbo.Transactions;
IF OBJECT_ID('dbo.Accounts', 'U') IS NOT NULL DROP TABLE dbo.Accounts;
IF OBJECT_ID('dbo.Categories', 'U') IS NOT NULL DROP TABLE dbo.Categories;
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL DROP TABLE dbo.Users;

-- ============================================================
-- Users Table
-- ============================================================
CREATE TABLE dbo.Users (
    UserID      INT IDENTITY(1,1) PRIMARY KEY,
    FirstName   NVARCHAR(50)  NOT NULL,
    LastName    NVARCHAR(50)  NOT NULL,
    Email       NVARCHAR(100) NOT NULL UNIQUE,
    CreatedAt   DATETIME2     NOT NULL DEFAULT GETDATE()
);

-- ============================================================
-- Accounts Table
-- ============================================================
CREATE TABLE dbo.Accounts (
    AccountID     INT IDENTITY(1,1) PRIMARY KEY,
    UserID        INT            NOT NULL REFERENCES dbo.Users(UserID),
    AccountName   NVARCHAR(100)  NOT NULL,
    AccountType   NVARCHAR(50)   NOT NULL CHECK (AccountType IN ('Checking', 'Savings', 'Credit Card', 'Investment')),
    Balance       DECIMAL(12,2)  NOT NULL DEFAULT 0.00,
    CurrencyCode  CHAR(3)        NOT NULL DEFAULT 'USD',
    CreatedAt     DATETIME2      NOT NULL DEFAULT GETDATE()
);

-- ============================================================
-- Categories Table
-- ============================================================
CREATE TABLE dbo.Categories (
    CategoryID    INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName  NVARCHAR(50) NOT NULL UNIQUE,
    CategoryType  NVARCHAR(20) NOT NULL CHECK (CategoryType IN ('Income', 'Expense'))
);

-- ============================================================
-- Transactions Table
-- ============================================================
CREATE TABLE dbo.Transactions (
    TransactionID   INT IDENTITY(1,1) PRIMARY KEY,
    AccountID       INT             NOT NULL REFERENCES dbo.Accounts(AccountID),
    CategoryID      INT             NOT NULL REFERENCES dbo.Categories(CategoryID),
    Amount          DECIMAL(12,2)   NOT NULL,
    TransactionDate DATE            NOT NULL,
    Description     NVARCHAR(255)   NOT NULL,
    TransactionType NVARCHAR(20)    NOT NULL CHECK (TransactionType IN ('Credit', 'Debit')),
    CreatedAt       DATETIME2       NOT NULL DEFAULT GETDATE()
);

-- ============================================================
-- Indexes for performance
-- ============================================================
CREATE INDEX IX_Transactions_AccountID       ON dbo.Transactions(AccountID);
CREATE INDEX IX_Transactions_TransactionDate ON dbo.Transactions(TransactionDate);
CREATE INDEX IX_Transactions_CategoryID      ON dbo.Transactions(CategoryID);
CREATE INDEX IX_Accounts_UserID              ON dbo.Accounts(UserID);
