-- Money received from a payer or a patient. How it is applied to claim lines lives in
-- billing.PaymentAllocation. Never store card numbers here: keep only the processor's
-- transaction reference in ReferenceNumber.
CREATE TABLE [billing].[Payment]
(
    [PaymentId]       BIGINT            IDENTITY (1, 1) NOT NULL,
    [PaymentSource]   VARCHAR(10)       NOT NULL,
    [PayerId]         INT               NULL,
    [PatientId]       BIGINT            NULL,
    [RemittanceId]    BIGINT            NULL,
    [PaymentMethod]   VARCHAR(10)       NOT NULL,
    [ReferenceNumber] VARCHAR(50)       NULL,      -- check number, EFT trace or processor reference
    [PaymentDate]     DATE              NOT NULL,
    [Amount]          DECIMAL(19, 4)    NOT NULL,
    [PaymentStatus]   VARCHAR(20)       NOT NULL CONSTRAINT [DF_Payment_PaymentStatus] DEFAULT ('Received'),
    [IdempotencyKey]  UNIQUEIDENTIFIER  NOT NULL,
    [RowVersion]      ROWVERSION        NOT NULL,
    [CreatedAtUtc]    DATETIME2(3)      NOT NULL CONSTRAINT [DF_Payment_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]       NVARCHAR(128)     NOT NULL,
    [UpdatedAtUtc]    DATETIME2(3)      NULL,
    [UpdatedBy]       NVARCHAR(128)     NULL,

    CONSTRAINT [PK_Payment] PRIMARY KEY CLUSTERED ([PaymentId]),
    CONSTRAINT [UQ_Payment_IdempotencyKey] UNIQUE ([IdempotencyKey]),
    CONSTRAINT [FK_Payment_Payer] FOREIGN KEY ([PayerId]) REFERENCES [payer].[Payer] ([PayerId]),
    CONSTRAINT [FK_Payment_Patient] FOREIGN KEY ([PatientId]) REFERENCES [patient].[Patient] ([PatientId]),
    CONSTRAINT [FK_Payment_Remittance] FOREIGN KEY ([RemittanceId]) REFERENCES [billing].[Remittance] ([RemittanceId]),
    CONSTRAINT [CK_Payment_PaymentSource] CHECK (
        ([PaymentSource] = 'Payer'   AND [PayerId] IS NOT NULL AND [PatientId] IS NULL) OR
        ([PaymentSource] = 'Patient' AND [PatientId] IS NOT NULL AND [PayerId] IS NULL AND [RemittanceId] IS NULL)),
    CONSTRAINT [CK_Payment_PaymentMethod] CHECK ([PaymentMethod] IN ('EFT', 'Check', 'Card', 'Cash', 'Other')),
    CONSTRAINT [CK_Payment_Amount] CHECK ([Amount] > 0),
    CONSTRAINT [CK_Payment_PaymentStatus] CHECK ([PaymentStatus] IN ('Received', 'PartiallyApplied', 'Applied', 'Refunded', 'Voided'))
);
GO
CREATE NONCLUSTERED INDEX [IX_Payment_PayerId]
    ON [billing].[Payment] ([PayerId], [PaymentDate])
    WHERE [PayerId] IS NOT NULL;
GO
CREATE NONCLUSTERED INDEX [IX_Payment_PatientId]
    ON [billing].[Payment] ([PatientId], [PaymentDate])
    WHERE [PatientId] IS NOT NULL;
GO
CREATE NONCLUSTERED INDEX [IX_Payment_Unapplied]
    ON [billing].[Payment] ([PaymentDate])
    WHERE [PaymentStatus] IN ('Received', 'PartiallyApplied');