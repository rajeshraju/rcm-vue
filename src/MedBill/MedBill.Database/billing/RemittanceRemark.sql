-- 835 remark codes (RARC): MOA at claim level, LQ at line level.
-- RemittanceLineId NULL = claim-level remark. Stored raw, no foreign key to ref.RemarkCode.
CREATE TABLE [billing].[RemittanceRemark]
(
    [RemittanceRemarkId] BIGINT        IDENTITY (1, 1) NOT NULL,
    [RemittanceClaimId]  BIGINT        NOT NULL,
    [RemittanceLineId]   BIGINT        NULL,
    [RemarkCode]         VARCHAR(7)    NOT NULL,
    [CreatedAtUtc]       DATETIME2(3)  NOT NULL CONSTRAINT [DF_RemittanceRemark_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT [PK_RemittanceRemark] PRIMARY KEY CLUSTERED ([RemittanceRemarkId]),
    CONSTRAINT [FK_RemittanceRemark_RemittanceClaim] FOREIGN KEY ([RemittanceClaimId]) REFERENCES [billing].[RemittanceClaim] ([RemittanceClaimId]),
    CONSTRAINT [FK_RemittanceRemark_RemittanceLine] FOREIGN KEY ([RemittanceLineId]) REFERENCES [billing].[RemittanceLine] ([RemittanceLineId])
);
GO
CREATE NONCLUSTERED INDEX [IX_RemittanceRemark_RemittanceClaimId]
    ON [billing].[RemittanceRemark] ([RemittanceClaimId]);