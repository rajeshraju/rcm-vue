-- One row per 835 service line (SVC loop). Procedure and modifier codes are stored
-- raw, without foreign keys: payers may return codes your reference tables lack,
-- and ingestion must never fail because of that.
CREATE TABLE [billing].[RemittanceLine]
(
    [RemittanceLineId]  BIGINT          IDENTITY (1, 1) NOT NULL,
    [RemittanceClaimId] BIGINT          NOT NULL,
    [ClaimLineId]       BIGINT          NULL,
    [ProcedureCode]     VARCHAR(5)      NOT NULL,
    [Modifier1]         CHAR(2)         NULL,
    [Modifier2]         CHAR(2)         NULL,
    [Modifier3]         CHAR(2)         NULL,
    [Modifier4]         CHAR(2)         NULL,
    [ChargeAmount]      DECIMAL(19, 4)  NOT NULL,
    [PaidAmount]        DECIMAL(19, 4)  NOT NULL,
    [AllowedAmount]     DECIMAL(19, 4)  NULL,       -- AMT*B6
    [Units]             DECIMAL(9, 3)   NULL,
    [ServiceDate]       DATE            NULL,
    [CreatedAtUtc]      DATETIME2(3)    NOT NULL CONSTRAINT [DF_RemittanceLine_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT [PK_RemittanceLine] PRIMARY KEY CLUSTERED ([RemittanceLineId]),
    CONSTRAINT [FK_RemittanceLine_RemittanceClaim] FOREIGN KEY ([RemittanceClaimId]) REFERENCES [billing].[RemittanceClaim] ([RemittanceClaimId]),
    CONSTRAINT [FK_RemittanceLine_ClaimLine] FOREIGN KEY ([ClaimLineId]) REFERENCES [billing].[ClaimLine] ([ClaimLineId])
);
GO
CREATE NONCLUSTERED INDEX [IX_RemittanceLine_RemittanceClaimId]
    ON [billing].[RemittanceLine] ([RemittanceClaimId]);
GO
CREATE NONCLUSTERED INDEX [IX_RemittanceLine_ClaimLineId]
    ON [billing].[RemittanceLine] ([ClaimLineId])
    WHERE [ClaimLineId] IS NOT NULL;