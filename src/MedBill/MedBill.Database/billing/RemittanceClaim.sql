-- One row per 835 claim payment (CLP loop). Raw payer values are stored as received;
-- ClaimId is NULL until the claim is matched to one of ours.
CREATE TABLE [billing].[RemittanceClaim]
(
    [RemittanceClaimId]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [RemittanceId]                BIGINT          NOT NULL,
    [ClaimId]                     BIGINT          NULL,
    [PatientControlNumber]        VARCHAR(38)     NOT NULL,  -- CLP01 as received
    [ClaimStatusCode]             VARCHAR(2)      NOT NULL,  -- CLP02, e.g. 1 primary, 2 secondary, 4 denied, 22 reversal
    [TotalChargeAmount]           DECIMAL(19, 4)  NOT NULL,
    [PaymentAmount]               DECIMAL(19, 4)  NOT NULL,
    [PatientResponsibilityAmount] DECIMAL(19, 4)  NULL,
    [PayerClaimControlNumber]     VARCHAR(50)     NULL,      -- CLP07
    [MatchStatus]                 VARCHAR(20)     NOT NULL CONSTRAINT [DF_RemittanceClaim_MatchStatus] DEFAULT ('Unmatched'),
    [CreatedAtUtc]                DATETIME2(3)    NOT NULL CONSTRAINT [DF_RemittanceClaim_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT [PK_RemittanceClaim] PRIMARY KEY CLUSTERED ([RemittanceClaimId]),
    CONSTRAINT [FK_RemittanceClaim_Remittance] FOREIGN KEY ([RemittanceId]) REFERENCES [billing].[Remittance] ([RemittanceId]),
    CONSTRAINT [FK_RemittanceClaim_Claim] FOREIGN KEY ([ClaimId]) REFERENCES [billing].[Claim] ([ClaimId]),
    CONSTRAINT [CK_RemittanceClaim_MatchStatus] CHECK ([MatchStatus] IN ('Unmatched', 'Matched', 'ManuallyMatched')),
    CONSTRAINT [CK_RemittanceClaim_Match] CHECK (
        ([MatchStatus] = 'Unmatched' AND [ClaimId] IS NULL) OR
        ([MatchStatus] <> 'Unmatched' AND [ClaimId] IS NOT NULL))
);
GO
CREATE NONCLUSTERED INDEX [IX_RemittanceClaim_RemittanceId]
    ON [billing].[RemittanceClaim] ([RemittanceId]);
GO
CREATE NONCLUSTERED INDEX [IX_RemittanceClaim_ClaimId]
    ON [billing].[RemittanceClaim] ([ClaimId])
    WHERE [ClaimId] IS NOT NULL;
GO
CREATE NONCLUSTERED INDEX [IX_RemittanceClaim_Unmatched]
    ON [billing].[RemittanceClaim] ([PatientControlNumber])
    WHERE [MatchStatus] = 'Unmatched';