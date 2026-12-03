-- ResolutionNotes is free text and will end up containing PHI: include it in the
-- access audit and never copy it into logs.
CREATE TABLE [billing].[Denial]
(
    [DenialId]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [ClaimLineId]        BIGINT          NOT NULL,
    [AdjustmentId]       BIGINT          NULL,
    [GroupCode]          CHAR(2)         NOT NULL,
    [ReasonCode]         VARCHAR(5)      NOT NULL,
    [DeniedAmount]       DECIMAL(19, 4)  NOT NULL,
    [DenialCategory]     VARCHAR(30)     NOT NULL CONSTRAINT [DF_Denial_DenialCategory] DEFAULT ('Other'),
    [WorkflowStatus]     VARCHAR(20)     NOT NULL CONSTRAINT [DF_Denial_WorkflowStatus] DEFAULT ('Open'),
    [AppealDeadlineDate] DATE            NULL,
    [AssignedToUserId]   NVARCHAR(128)   NULL,
    [ResolvedAtUtc]      DATETIME2(3)    NULL,
    [ResolutionNotes]    NVARCHAR(2000)  NULL,
    [RowVersion]         ROWVERSION      NOT NULL,
    [CreatedAtUtc]       DATETIME2(3)    NOT NULL CONSTRAINT [DF_Denial_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]          NVARCHAR(128)   NOT NULL,
    [UpdatedAtUtc]       DATETIME2(3)    NULL,
    [UpdatedBy]          NVARCHAR(128)   NULL,

    CONSTRAINT [PK_Denial] PRIMARY KEY CLUSTERED ([DenialId]),
    CONSTRAINT [FK_Denial_ClaimLine] FOREIGN KEY ([ClaimLineId]) REFERENCES [billing].[ClaimLine] ([ClaimLineId]),
    CONSTRAINT [FK_Denial_Adjustment] FOREIGN KEY ([AdjustmentId]) REFERENCES [billing].[Adjustment] ([AdjustmentId]),
    CONSTRAINT [FK_Denial_ReasonCode] FOREIGN KEY ([ReasonCode]) REFERENCES [ref].[AdjustmentReasonCode] ([ReasonCode]),
    CONSTRAINT [CK_Denial_GroupCode] CHECK ([GroupCode] IN ('CO', 'CR', 'OA', 'PI', 'PR')),
    CONSTRAINT [CK_Denial_DeniedAmount] CHECK ([DeniedAmount] >= 0),
    CONSTRAINT [CK_Denial_DenialCategory] CHECK ([DenialCategory] IN
        ('Eligibility', 'Authorization', 'Coding', 'MedicalNecessity', 'TimelyFiling', 'Duplicate', 'CoordinationOfBenefits', 'Other')),
    CONSTRAINT [CK_Denial_WorkflowStatus] CHECK ([WorkflowStatus] IN ('Open', 'InProgress', 'Appealed', 'Resolved', 'WrittenOff')),
    CONSTRAINT [CK_Denial_Resolved] CHECK (
        ([WorkflowStatus] IN ('Resolved', 'WrittenOff') AND [ResolvedAtUtc] IS NOT NULL) OR
        ([WorkflowStatus] NOT IN ('Resolved', 'WrittenOff') AND [ResolvedAtUtc] IS NULL))
);
GO
CREATE NONCLUSTERED INDEX [IX_Denial_OpenQueue]
    ON [billing].[Denial] ([AppealDeadlineDate])
    INCLUDE ([ClaimLineId], [ReasonCode], [DeniedAmount], [AssignedToUserId], [WorkflowStatus])
    WHERE [WorkflowStatus] IN ('Open', 'InProgress', 'Appealed');
GO
CREATE NONCLUSTERED INDEX [IX_Denial_ClaimLineId]
    ON [billing].[Denial] ([ClaimLineId]);