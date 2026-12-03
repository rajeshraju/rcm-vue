-- HIPAA access audit: who viewed or changed which patient's data, and when.
-- No foreign keys on purpose: audit rows must survive deletes and must never block
-- the business transaction. Grant the application INSERT only; readers get SELECT
-- through a separate compliance role. On SQL Server 2022 consider an append-only
-- ledger table here for tamper evidence (see the notes that came with these scripts).
CREATE TABLE [audit].[PhiAccessLog]
(
    [PhiAccessLogId] BIGINT         IDENTITY (1, 1) NOT NULL,
    [OccurredAtUtc]  DATETIME2(3)   NOT NULL CONSTRAINT [DF_PhiAccessLog_OccurredAtUtc] DEFAULT (SYSUTCDATETIME()),
    [UserId]         NVARCHAR(128)  NOT NULL,
    [Action]         VARCHAR(20)    NOT NULL,
    [EntityType]     VARCHAR(50)    NOT NULL,
    [EntityId]       VARCHAR(50)    NOT NULL,
    [PatientId]      BIGINT         NULL,
    [CorrelationId]  VARCHAR(64)    NULL,
    [ClientIp]       VARCHAR(45)    NULL,
    [UserAgent]      NVARCHAR(512)  NULL,
    [Details]        NVARCHAR(1000) NULL,

    CONSTRAINT [PK_PhiAccessLog] PRIMARY KEY CLUSTERED ([PhiAccessLogId]),
    CONSTRAINT [CK_PhiAccessLog_Action] CHECK ([Action] IN ('View', 'Search', 'Create', 'Update', 'Delete', 'Export', 'Print', 'RevealSensitive'))
);
GO
CREATE NONCLUSTERED INDEX [IX_PhiAccessLog_Patient_OccurredAt]
    ON [audit].[PhiAccessLog] ([PatientId], [OccurredAtUtc])
    WHERE [PatientId] IS NOT NULL;
GO
CREATE NONCLUSTERED INDEX [IX_PhiAccessLog_User_OccurredAt]
    ON [audit].[PhiAccessLog] ([UserId], [OccurredAtUtc]);