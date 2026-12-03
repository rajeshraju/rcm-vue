-- Append-only. Grant the application INSERT and SELECT only; never UPDATE or DELETE.
CREATE TABLE [billing].[ClaimStatusHistory]
(
    [ClaimStatusHistoryId] BIGINT         IDENTITY (1, 1) NOT NULL,
    [ClaimId]              BIGINT         NOT NULL,
    [FromClaimStatusId]    TINYINT        NULL,
    [ToClaimStatusId]      TINYINT        NOT NULL,
    [Source]               VARCHAR(20)    NOT NULL,
    [Reason]               NVARCHAR(500)  NULL,
    [ChangedAtUtc]         DATETIME2(3)   NOT NULL CONSTRAINT [DF_ClaimStatusHistory_ChangedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [ChangedBy]            NVARCHAR(128)  NOT NULL,

    CONSTRAINT [PK_ClaimStatusHistory] PRIMARY KEY CLUSTERED ([ClaimStatusHistoryId]),
    CONSTRAINT [FK_ClaimStatusHistory_Claim] FOREIGN KEY ([ClaimId]) REFERENCES [billing].[Claim] ([ClaimId]),
    CONSTRAINT [FK_ClaimStatusHistory_FromStatus] FOREIGN KEY ([FromClaimStatusId]) REFERENCES [ref].[ClaimStatus] ([ClaimStatusId]),
    CONSTRAINT [FK_ClaimStatusHistory_ToStatus] FOREIGN KEY ([ToClaimStatusId]) REFERENCES [ref].[ClaimStatus] ([ClaimStatusId]),
    CONSTRAINT [CK_ClaimStatusHistory_Source] CHECK ([Source] IN ('User', 'Scrubber', 'Clearinghouse', 'Payer', 'System')),
    CONSTRAINT [CK_ClaimStatusHistory_Transition] CHECK ([FromClaimStatusId] IS NULL OR [FromClaimStatusId] <> [ToClaimStatusId])
);
GO
CREATE NONCLUSTERED INDEX [IX_ClaimStatusHistory_Claim_ChangedAt]
    ON [billing].[ClaimStatusHistory] ([ClaimId], [ChangedAtUtc]);