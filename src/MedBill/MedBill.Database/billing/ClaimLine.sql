-- Posting invariant enforced in the domain layer, not here:
-- PaidAmount + AdjustmentAmount + PatientResponsibilityAmount = BilledAmount once adjudicated.
CREATE TABLE [billing].[ClaimLine]
(
    [ClaimLineId]                 BIGINT          IDENTITY (1, 1) NOT NULL,
    [ClaimId]                     BIGINT          NOT NULL,
    [ChargeId]                    BIGINT          NOT NULL,
    [LineNumber]                  SMALLINT        NOT NULL,
    [BilledAmount]                DECIMAL(19, 4)  NOT NULL,
    [AllowedAmount]               DECIMAL(19, 4)  NULL,
    [PaidAmount]                  DECIMAL(19, 4)  NOT NULL CONSTRAINT [DF_ClaimLine_PaidAmount] DEFAULT (0),
    [AdjustmentAmount]            DECIMAL(19, 4)  NOT NULL CONSTRAINT [DF_ClaimLine_AdjustmentAmount] DEFAULT (0),
    [PatientResponsibilityAmount] DECIMAL(19, 4)  NOT NULL CONSTRAINT [DF_ClaimLine_PatientResponsibilityAmount] DEFAULT (0),
    [LineStatus]                  VARCHAR(20)     NOT NULL CONSTRAINT [DF_ClaimLine_LineStatus] DEFAULT ('Pending'),
    [CreatedAtUtc]                DATETIME2(3)    NOT NULL CONSTRAINT [DF_ClaimLine_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                   NVARCHAR(128)   NOT NULL,
    [UpdatedAtUtc]                DATETIME2(3)    NULL,
    [UpdatedBy]                   NVARCHAR(128)   NULL,

    CONSTRAINT [PK_ClaimLine] PRIMARY KEY CLUSTERED ([ClaimLineId]),
    CONSTRAINT [UQ_ClaimLine_Claim_LineNumber] UNIQUE ([ClaimId], [LineNumber]),
    CONSTRAINT [UQ_ClaimLine_Claim_Charge] UNIQUE ([ClaimId], [ChargeId]),
    CONSTRAINT [FK_ClaimLine_Claim] FOREIGN KEY ([ClaimId]) REFERENCES [billing].[Claim] ([ClaimId]),
    CONSTRAINT [FK_ClaimLine_Charge] FOREIGN KEY ([ChargeId]) REFERENCES [billing].[Charge] ([ChargeId]),
    CONSTRAINT [CK_ClaimLine_LineNumber] CHECK ([LineNumber] BETWEEN 1 AND 50),
    CONSTRAINT [CK_ClaimLine_BilledAmount] CHECK ([BilledAmount] >= 0),
    CONSTRAINT [CK_ClaimLine_AllowedAmount] CHECK ([AllowedAmount] IS NULL OR [AllowedAmount] >= 0),
    CONSTRAINT [CK_ClaimLine_PatientResponsibilityAmount] CHECK ([PatientResponsibilityAmount] >= 0),
    CONSTRAINT [CK_ClaimLine_LineStatus] CHECK ([LineStatus] IN ('Pending', 'Paid', 'PartiallyPaid', 'Denied', 'Adjusted', 'Voided'))
);
GO
CREATE NONCLUSTERED INDEX [IX_ClaimLine_ChargeId]
    ON [billing].[ClaimLine] ([ChargeId]);