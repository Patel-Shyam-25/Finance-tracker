-- ============================================================
-- Personal Finance Tracker - Seed Data
-- ============================================================

-- ============================================================
-- Insert Users
-- ============================================================
INSERT INTO dbo.Users (FirstName, LastName, Email) VALUES
    ('Alice',   'Johnson', 'alice.johnson@email.com'),
    ('Bob',     'Smith',   'bob.smith@email.com'),
    ('Carol',   'White',   'carol.white@email.com');

-- ============================================================
-- Insert Categories
-- ============================================================
INSERT INTO dbo.Categories (CategoryName, CategoryType) VALUES
    ('Salary',           'Income'),
    ('Freelance',        'Income'),
    ('Investment Return','Income'),
    ('Groceries',        'Expense'),
    ('Rent',             'Expense'),
    ('Utilities',        'Expense'),
    ('Transport',        'Expense'),
    ('Dining Out',       'Expense'),
    ('Entertainment',    'Expense'),
    ('Healthcare',       'Expense'),
    ('Shopping',         'Expense'),
    ('Savings Transfer', 'Expense');

-- ============================================================
-- Insert Accounts
-- ============================================================
INSERT INTO dbo.Accounts (UserID, AccountName, AccountType, Balance) VALUES
    (1, 'Alice Checking',     'Checking',    4250.75),
    (1, 'Alice Savings',      'Savings',     12000.00),
    (1, 'Alice Credit Card',  'Credit Card', -850.00),
    (2, 'Bob Checking',       'Checking',    2100.50),
    (2, 'Bob Savings',        'Savings',     5500.00),
    (3, 'Carol Checking',     'Checking',    3800.00),
    (3, 'Carol Investment',   'Investment',  22000.00);

-- ============================================================
-- Insert Transactions (last 3 months of activity)
-- ============================================================

-- Alice - Checking Account (AccountID = 1)
INSERT INTO dbo.Transactions (AccountID, CategoryID, Amount, TransactionDate, Description, TransactionType) VALUES
    (1, 1,  3500.00, '2025-12-01', 'Monthly salary deposit',       'Credit'),
    (1, 5,  1200.00, '2025-12-02', 'December rent payment',        'Debit'),
    (1, 4,   145.30, '2025-12-05', 'Whole Foods grocery run',      'Debit'),
    (1, 8,    62.50, '2025-12-07', 'Dinner at Olive Garden',       'Debit'),
    (1, 6,    95.00, '2025-12-10', 'Electric & internet bill',     'Debit'),
    (1, 7,    55.20, '2025-12-12', 'Monthly transit pass',         'Debit'),
    (1, 9,    30.00, '2025-12-15', 'Netflix & Spotify',            'Debit'),
    (1, 4,   112.80, '2025-12-18', 'Costco grocery run',           'Debit'),
    (1, 11,  200.00, '2025-12-20', 'Christmas shopping',           'Debit'),
    (1, 12,  500.00, '2025-12-22', 'Transfer to savings',          'Debit'),
    (1, 1,  3500.00, '2026-01-01', 'Monthly salary deposit',       'Credit'),
    (1, 5,  1200.00, '2026-01-02', 'January rent payment',         'Debit'),
    (1, 4,   130.00, '2026-01-06', 'Trader Joe grocery run',       'Debit'),
    (1, 2,   750.00, '2026-01-10', 'Freelance web project',        'Credit'),
    (1, 8,    45.00, '2026-01-12', 'Sushi lunch with team',        'Debit'),
    (1, 6,    88.00, '2026-01-15', 'Utility bills',                'Debit'),
    (1, 7,    22.00, '2026-01-18', 'Uber rides',                   'Debit'),
    (1, 10,  150.00, '2026-01-20', 'Dentist appointment',          'Debit'),
    (1, 11,   75.00, '2026-01-25', 'New shoes',                    'Debit'),
    (1, 12,  600.00, '2026-01-28', 'Transfer to savings',          'Debit'),
    (1, 1,  3500.00, '2026-02-01', 'Monthly salary deposit',       'Credit'),
    (1, 5,  1200.00, '2026-02-02', 'February rent payment',        'Debit'),
    (1, 4,   160.00, '2026-02-05', 'Weekly grocery run',           'Debit'),
    (1, 8,    90.00, '2026-02-14', 'Valentines Day dinner',        'Debit'),
    (1, 9,    15.00, '2026-02-18', 'Movie tickets',                'Debit'),
    (1, 6,    92.00, '2026-02-20', 'Utility bills',                'Debit');

-- Bob - Checking Account (AccountID = 4)
INSERT INTO dbo.Transactions (AccountID, CategoryID, Amount, TransactionDate, Description, TransactionType) VALUES
    (4, 1,  2800.00, '2025-12-01', 'Monthly salary deposit',       'Credit'),
    (4, 5,   950.00, '2025-12-02', 'December rent payment',        'Debit'),
    (4, 4,    98.50, '2025-12-04', 'Grocery store',                'Debit'),
    (4, 6,    78.00, '2025-12-08', 'Phone & internet bill',        'Debit'),
    (4, 8,    35.00, '2025-12-11', 'Fast food runs',               'Debit'),
    (4, 7,    42.00, '2025-12-15', 'Gas station',                  'Debit'),
    (4, 9,    50.00, '2025-12-20', 'Video game purchase',          'Debit'),
    (4, 1,  2800.00, '2026-01-01', 'Monthly salary deposit',       'Credit'),
    (4, 5,   950.00, '2026-01-02', 'January rent payment',         'Debit'),
    (4, 4,   110.00, '2026-01-05', 'Grocery store',                'Debit'),
    (4, 7,    38.00, '2026-01-10', 'Gas station',                  'Debit'),
    (4, 8,    60.00, '2026-01-14', 'Restaurant dinner',            'Debit'),
    (4, 6,    72.00, '2026-01-18', 'Utility bills',                'Debit'),
    (4, 1,  2800.00, '2026-02-01', 'Monthly salary deposit',       'Credit'),
    (4, 5,   950.00, '2026-02-02', 'February rent payment',        'Debit'),
    (4, 4,    95.00, '2026-02-07', 'Grocery store',                'Debit'),
    (4, 9,    25.00, '2026-02-12', 'Streaming subscriptions',      'Debit');

-- Carol - Checking Account (AccountID = 6)
INSERT INTO dbo.Transactions (AccountID, CategoryID, Amount, TransactionDate, Description, TransactionType) VALUES
    (6, 1,  4200.00, '2025-12-01', 'Monthly salary deposit',       'Credit'),
    (6, 5,  1500.00, '2025-12-02', 'December rent payment',        'Debit'),
    (6, 4,   200.00, '2025-12-03', 'Weekly groceries x2',         'Debit'),
    (6, 3,   350.00, '2025-12-05', 'Dividend payment',             'Credit'),
    (6, 6,   110.00, '2025-12-09', 'Utilities',                    'Debit'),
    (6, 11,  400.00, '2025-12-15', 'Holiday gifts shopping',       'Debit'),
    (6, 8,    80.00, '2025-12-19', 'Holiday dinner out',           'Debit'),
    (6, 1,  4200.00, '2026-01-01', 'Monthly salary deposit',       'Credit'),
    (6, 5,  1500.00, '2026-01-02', 'January rent payment',         'Debit'),
    (6, 4,   185.00, '2026-01-06', 'Grocery run',                  'Debit'),
    (6, 3,   420.00, '2026-01-10', 'Investment return',            'Credit'),
    (6, 7,    65.00, '2026-01-12', 'Transport costs',              'Debit'),
    (6, 10,  200.00, '2026-01-20', 'Annual health check',          'Debit'),
    (6, 1,  4200.00, '2026-02-01', 'Monthly salary deposit',       'Credit'),
    (6, 5,  1500.00, '2026-02-02', 'February rent payment',        'Debit'),
    (6, 4,   175.00, '2026-02-05', 'Grocery run',                  'Debit'),
    (6, 8,    55.00, '2026-02-10', 'Dinner out',                   'Debit'),
    (6, 6,   105.00, '2026-02-15', 'Utilities',                    'Debit');
