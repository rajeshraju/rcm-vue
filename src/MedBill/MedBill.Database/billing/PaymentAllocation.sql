-- Applies part of a payment to a claim line. Rows are never updated or deleted:
-- a correction is a new row with a negative Amount that points at the row it reverses.
CREATE TABLE [billing].[PaymentAllocation]
(
    [PaymentAllocationId]          BIGINT          IDENTITY (1, 1) NOT NULL,
    [PaymentId]                    BIGINT          NOT NULL,
    [ClaimLineId]                  BIGINT          NOT NULL,
    [Amount]                       DECIMAL(19, 4)  NOT NULL,
    [ReversesPaymentAllocationId]  BIGINT          NULL,
    [AllocatedAtUtc]               DATETIME2(3)    NOT NULL CONSTRAINT [DF_PaymentAllocation_AllocatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [AllocatedBy]                  NVARCHAR(128)   NOT NULL,

    CONSTRAINT [PK_PaymentAllocation] PRIMARY KEY CLUSTERED ([PaymentAllocationId]),
    CONSTRAINT [FK_PaymentAllocation_Payment] FOREIGN KEY ([PaymentId]) REFERENCES [billing].[Payment] ([PaymentId]),
    CONSTRAINT [FK_PaymentAllocation_ClaimLine] FOREIGN KEY ([ClaimLineId]) REFERENCES [billing].[ClaimLine] ([ClaimLineId]),
    CONSTRAINT [FK_PaymentAllocation_Reverses] FOREIGN KEY ([ReversesPaymentAllocationId]) REFERENCES [billing].[PaymentAllocation] ([PaymentAllocationId]),
    CONSTRAINT [CK_PaymentAllocation_Amount] CHECK ([Amount] <> 0),
    CONSTRAINT [CK_PaymentAllocation_Reversal] CHECK (
        ([ReversesPaymentAllocationId] IS NULL AND [Amount] > 0) OR
        ([ReversesPaymentAllocationId] IS NOT NULL AND [Amount] < 0))
);
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_PaymentAllocation_Reverses]
    ON [billing].[PaymentAllocation] ([ReversesPaymentAllocationId])
    WHERE [ReversesPaymentAllocationId] IS NOT NULL;
GO
CREATE NONCLUSTERED INDEX [IX_PaymentAllocation_PaymentId]
    ON [billing].[PaymentAllocation] ([PaymentId]);
GO
CREATE NONCLUSTERED INDEX [IX_PaymentAllocation_ClaimLineId]
    ON [billing].[PaymentAllocation] ([ClaimLineId])
    INCLUDE ([Amount]);