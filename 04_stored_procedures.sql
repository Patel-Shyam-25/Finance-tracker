-- ============================================================
-- Personal Finance Tracker - Stored Procedures
-- ============================================================


-- ============================================================
-- PROCEDURE 1: Add a new transaction and update account balance
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.usp_AddTransaction
    @AccountID       INT,
    @CategoryID      INT,
    @Amount          DECIMAL(12,2),
    @TransactionDate DATE,
    @Description     NVARCHAR(255),
    @TransactionType NVARCHAR(20)   -- 'Credit' or 'Debit'
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate transaction type
    IF @TransactionType NOT IN ('Credit', 'Debit')
    BEGIN
        RAISERROR('TransactionType must be Credit or Debit.', 16, 1);
        RETURN;
    END

    -- Validate amount is positive
    IF @Amount <= 0
    BEGIN
        RAISERROR('Amount must be greater than zero.', 16, 1);
        RETURN;
    END

    BEGIN TRANSACTION;
    BEGIN TRY

        -- Insert the transaction
        INSERT INTO dbo.Transactions (AccountID, CategoryID, Amount, TransactionDate, Description, TransactionType)
        VALUES (@AccountID, @CategoryID, @Amount, @TransactionDate, @Description, @TransactionType);

        -- Update the account balance
        UPDATE dbo.Accounts
        SET Balance = Balance + CASE
                                    WHEN @TransactionType = 'Credit' THEN  @Amount
                                    WHEN @TransactionType = 'Debit'  THEN -@Amount
                                END
        WHERE AccountID = @AccountID;

        COMMIT TRANSACTION;
        PRINT 'Transaction added successfully.';

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Error: ' + ERROR_MESSAGE();
    END CATCH
END;
GO


-- ============================================================
-- PROCEDURE 2: Get monthly spending report for a user
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.usp_GetMonthlyReport
    @UserID INT,
    @Year   INT,
    @Month  INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.CategoryName,
        c.CategoryType,
        COUNT(*)          AS Transactions,
        SUM(t.Amount)     AS TotalAmount
    FROM dbo.Transactions t
    JOIN dbo.Accounts   a ON t.AccountID  = a.AccountID
    JOIN dbo.Categories c ON t.CategoryID = c.CategoryID
    WHERE a.UserID              = @UserID
      AND YEAR(t.TransactionDate)  = @Year
      AND MONTH(t.TransactionDate) = @Month
    GROUP BY c.CategoryName, c.CategoryType
    ORDER BY c.CategoryType, TotalAmount DESC;
END;
GO


-- ============================================================
-- PROCEDURE 3: Transfer funds between two accounts
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.usp_TransferFunds
    @FromAccountID INT,
    @ToAccountID   INT,
    @Amount        DECIMAL(12,2),
    @Description   NVARCHAR(255) = 'Account transfer'
AS
BEGIN
    SET NOCOUNT ON;

    IF @Amount <= 0
    BEGIN
        RAISERROR('Transfer amount must be greater than zero.', 16, 1);
        RETURN;
    END

    -- Check sufficient funds
    DECLARE @FromBalance DECIMAL(12,2);
    SELECT @FromBalance = Balance FROM dbo.Accounts WHERE AccountID = @FromAccountID;

    IF @FromBalance < @Amount
    BEGIN
        RAISERROR('Insufficient funds in source account.', 16, 1);
        RETURN;
    END

    -- Get a neutral category (use first Expense category as internal transfer)
    DECLARE @CategoryID INT;
    SELECT TOP 1 @CategoryID = CategoryID FROM dbo.Categories WHERE CategoryName = 'Savings Transfer';

    BEGIN TRANSACTION;
    BEGIN TRY

        -- Debit source account
        EXEC dbo.usp_AddTransaction
            @AccountID       = @FromAccountID,
            @CategoryID      = @CategoryID,
            @Amount          = @Amount,
            @TransactionDate = CAST(GETDATE() AS DATE),
            @Description     = @Description,
            @TransactionType = 'Debit';

        -- Credit destination account
        EXEC dbo.usp_AddTransaction
            @AccountID       = @ToAccountID,
            @CategoryID      = @CategoryID,
            @Amount          = @Amount,
            @TransactionDate = CAST(GETDATE() AS DATE),
            @Description     = @Description,
            @TransactionType = 'Credit';

        COMMIT TRANSACTION;
        PRINT 'Transfer completed successfully.';

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Transfer failed: ' + ERROR_MESSAGE();
    END CATCH
END;
GO


-- ============================================================
-- Example Usage (uncomment to run)
-- ============================================================

-- Add a new grocery transaction for Alice's checking account
-- EXEC dbo.usp_AddTransaction
--     @AccountID       = 1,
--     @CategoryID      = 4,
--     @Amount          = 85.50,
--     @TransactionDate = '2026-03-01',
--     @Description     = 'Weekly grocery run',
--     @TransactionType = 'Debit';

-- Get Alice's monthly report for January 2026
-- EXEC dbo.usp_GetMonthlyReport @UserID = 1, @Year = 2026, @Month = 1;

-- Transfer $200 from Alice Checking to Alice Savings
-- EXEC dbo.usp_TransferFunds
--     @FromAccountID = 1,
--     @ToAccountID   = 2,
--     @Amount        = 200.00,
--     @Description   = 'Monthly savings transfer';
