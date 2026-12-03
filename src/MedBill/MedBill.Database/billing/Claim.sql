-- System-versioned temporal table: every change is kept in billing.Claim_History.
-- PayerId is denormalized from the coverage for the work-queue index; the composite
-- foreign key FK_Claim_Coverage_Payer guarantees it always matches the coverage.
-- ClaimNumber is the patient control number sent in 837 CLM01 and returned in 835 CLP01.
-- It is kept to 20 characters because many payers truncate longer values.
CREATE TABLE [billing].[Claim]
(
    [ClaimId]                         BIGINT          IDENTITY (1, 1) NOT NULL,
    [ClaimNumber]                     VARCHAR(20)     NOT NULL,
    [EncounterId]                     BIGINT          NOT NULL,
    [CoverageId]                      BIGINT          NOT NULL,
    [PayerId]                         INT             NOT NULL,
    [PayerResponsibilitySequence]     CHAR(1)         NOT NULL,  -- P primary, S secondary, T tertiary
    [ClaimStatusId]                   TINYINT         NOT NULL,
    [ClaimFrequencyCode]              CHAR(1)         NOT NULL CONSTRAINT [DF_Claim_ClaimFrequencyCode] DEFAULT ('1'),
    [OriginalClaimId]                 BIGINT          NULL,      -- set for replacement (7) and void (8)
    [PayerClaimControlNumber]         VARCHAR(50)     NULL,
    [TotalChargeAmount]               DECIMAL(19, 4)  NOT NULL,  -- denormalized; must equal SUM(ClaimLine.BilledAmount)
    [FilingDeadlineDate]              DATE            NULL,
    [SubmittedAtUtc]                  DATETIME2(3)    NULL,
    [LastStatusChangeAtUtc]           DATETIME2(3)    NOT NULL CONSTRAINT [DF_Claim_LastStatusChangeAtUtc] DEFAULT (SYSUTCDATETIME()),
    [AssignedToUserId]                NVARCHAR(128)   NULL,
    [RowVersion]                      ROWVERSION      NOT NULL,
    [CreatedAtUtc]                    DATETIME2(3)    NOT NULL CONSTRAINT [DF_Claim_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                       NVARCHAR(128)   NOT NULL,
    [UpdatedAtUtc]                    DATETIME2(3)    NULL,
    [UpdatedBy]                       NVARCHAR(128)   NULL,
    [ValidFrom]                       DATETIME2(7)    GENERATED ALWAYS AS ROW START NOT NULL,
    [ValidTo]                         DATETIME2(7)    GENERATED ALWAYS AS ROW END NOT NULL,
    PERIOD FOR SYSTEM_TIME ([ValidFrom], [ValidTo]),

    CONSTRAINT [PK_Claim] PRIMARY KEY CLUSTERED ([ClaimId]),
    CONSTRAINT [UQ_Claim_ClaimNumber] UNIQUE ([ClaimNumber]),
    CONSTRAINT [FK_Claim_Encounter] FOREIGN KEY ([EncounterId]) REFERENCES [billing].[Encounter] ([EncounterId]),
    CONSTRAINT [FK_Claim_Coverage_Payer] FOREIGN KEY ([CoverageId], [PayerId])
        REFERENCES [patient].[Coverage] ([CoverageId], [PayerId]),
    CONSTRAINT [FK_Claim_Payer] FOREIGN KEY ([PayerId]) REFERENCES [payer].[Payer] ([PayerId]),
    CONSTRAINT [FK_Claim_ClaimStatus] FOREIGN KEY ([ClaimStatusId]) REFERENCES [ref].[ClaimStatus] ([ClaimStatusId]),
    CONSTRAINT [FK_Claim_OriginalClaim] FOREIGN KEY ([OriginalClaimId]) REFERENCES [billing].[Claim] ([ClaimId]),
    CONSTRAINT [CK_Claim_PayerResponsibilitySequence] CHECK ([PayerResponsibilitySequence] IN ('P', 'S', 'T')),
    CONSTRAINT [CK_Claim_ClaimFrequencyCode] CHECK ([ClaimFrequencyCode] IN ('1', '7', '8')),
    CONSTRAINT [CK_Claim_OriginalClaim] CHECK (
        ([ClaimFrequencyCode] = '1' AND [OriginalClaimId] IS NULL) OR
        ([ClaimFrequencyCode] IN ('7', '8') AND [OriginalClaimId] IS NOT NULL)),
    CONSTRAINT [CK_Claim_TotalChargeAmount] CHECK ([TotalChargeAmount] >= 0)
)
WITH
(
    SYSTEM_VERSIONING = ON
    (
        HISTORY_TABLE = [billing].[Claim_History],
        HISTORY_RETENTION_PERIOD = 10 YEARS
    )
);
GO
-- Work queue: open claims only (excludes 13 = Closed, 14 = Voided; see ref.ClaimStatus seed).
-- The optimizer uses a filtered index only when the query's predicate provably matches the
-- filter, so work-queue queries must include the same status exclusion as literals.
CREATE NONCLUSTERED INDEX [IX_Claim_OpenWorkQueue]
    ON [billing].[Claim] ([ClaimStatusId], [PayerId])
    INCLUDE ([ClaimNumber], [TotalChargeAmount], [SubmittedAtUtc], [FilingDeadlineDate], [AssignedToUserId])
    WHERE [ClaimStatusId] <> 13 AND [ClaimStatusId] <> 14;
GO
CREATE NONCLUSTERED INDEX [IX_Claim_EncounterId]
    ON [billing].[Claim] ([EncounterId]);
GO
CREATE NONCLUSTERED INDEX [IX_Claim_CoverageId]
    ON [billing].[Claim] ([CoverageId]);
GO
CREATE NONCLUSTERED INDEX [IX_Claim_PayerClaimControlNumber]
    ON [billing].[Claim] ([PayerId], [PayerClaimControlNumber])
    WHERE [PayerClaimControlNumber] IS NOT NULL;