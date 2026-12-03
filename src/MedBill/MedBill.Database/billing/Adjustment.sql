-- 835 CAS adjustments. RemittanceLineId NULL = claim-level adjustment.
-- ReasonCode has no foreign key for the same reason as RemittanceLine: an outdated
-- CARC list must not block ingestion. Unknown codes are flagged by the application.
CREATE TABLE [billing].[Adjustment]
(
    [AdjustmentId]      BIGINT          IDENTITY (1, 1) NOT NULL,
    [RemittanceClaimId] BIGINT          NOT NULL,
    [RemittanceLineId]  BIGINT          NULL,
    [GroupCode]         CHAR(2)         NOT NULL,
    [ReasonCode]        VARCHAR(5)      NOT NULL,
    [Amount]            DECIMAL(19, 4)  NOT NULL,   -- can be negative on reversals
    [Quantity]          DECIMAL(9, 3)   NULL,
    [CreatedAtUtc]      DATETIME2(3)    NOT NULL CONSTRAINT [DF_Adjustment_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT [PK_Adjustment] PRIMARY KEY CLUSTERED ([AdjustmentId]),
    CONSTRAINT [FK_Adjustment_RemittanceClaim] FOREIGN KEY ([RemittanceClaimId]) REFERENCES [billing].[RemittanceClaim] ([RemittanceClaimId]),
    CONSTRAINT [FK_Adjustment_RemittanceLine] FOREIGN KEY ([RemittanceLineId]) REFERENCES [billing].[RemittanceLine] ([RemittanceLineId]),
    CONSTRAINT [CK_Adjustment_GroupCode] CHECK ([GroupCode] IN ('CO', 'CR', 'OA', 'PI', 'PR'))
);
GO
CREATE NONCLUSTERED INDEX [IX_Adjustment_RemittanceClaimId]
    ON [billing].[Adjustment] ([RemittanceClaimId]);
GO
CREATE NONCLUSTERED INDEX [IX_Adjustment_RemittanceLineId]
    ON [billing].[Adjustment] ([RemittanceLineId])
    WHERE [RemittanceLineId] IS NOT NULL;
GO
CREATE NONCLUSTERED INDEX [IX_Adjustment_Group_Reason]
    ON [billing].[Adjustment] ([GroupCode], [ReasonCode])
    INCLUDE ([Amount]);