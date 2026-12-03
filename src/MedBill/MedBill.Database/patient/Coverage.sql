-- System-versioned temporal table: every change is kept in patient.Coverage_History.
-- UQ_Coverage_CoverageId_PayerId exists so billing.Claim can enforce that its
-- PayerId matches the coverage's payer through a composite foreign key.
CREATE TABLE [patient].[Coverage]
(
    [CoverageId]                 BIGINT          IDENTITY (1, 1) NOT NULL,
    [PatientId]                  BIGINT          NOT NULL,
    [PayerId]                    INT             NOT NULL,
    [CoveragePriority]           TINYINT         NOT NULL,  -- 1 primary, 2 secondary, 3 tertiary
    [MemberId]                   VARCHAR(50)     NOT NULL,
    [GroupNumber]                VARCHAR(50)     NULL,
    [PlanName]                   NVARCHAR(200)   NULL,
    [SubscriberRelationshipCode] CHAR(2)         NOT NULL,  -- 837 individual relationship code: 18 = self
    [SubscriberFirstName]        NVARCHAR(100)   NULL,      -- NULL when the patient is the subscriber
    [SubscriberLastName]         NVARCHAR(100)   NULL,
    [SubscriberDateOfBirth]      DATE            NULL,
    [SubscriberSex]              CHAR(1)         NULL,
    [CopayAmount]                DECIMAL(19, 4)  NULL,
    [CoinsurancePercent]         DECIMAL(5, 2)   NULL,
    [EffectiveDate]              DATE            NOT NULL,
    [TerminationDate]            DATE            NULL,
    [LastEligibilityCheckAtUtc]  DATETIME2(3)    NULL,
    [LastEligibilityStatus]      VARCHAR(20)     NULL,
    [IsActive]                   BIT             NOT NULL CONSTRAINT [DF_Coverage_IsActive] DEFAULT (1),
    [CreatedAtUtc]               DATETIME2(3)    NOT NULL CONSTRAINT [DF_Coverage_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                  NVARCHAR(128)   NOT NULL,
    [UpdatedAtUtc]               DATETIME2(3)    NULL,
    [UpdatedBy]                  NVARCHAR(128)   NULL,
    [ValidFrom]                  DATETIME2(7)    GENERATED ALWAYS AS ROW START NOT NULL,
    [ValidTo]                    DATETIME2(7)    GENERATED ALWAYS AS ROW END NOT NULL,
    PERIOD FOR SYSTEM_TIME ([ValidFrom], [ValidTo]),

    CONSTRAINT [PK_Coverage] PRIMARY KEY CLUSTERED ([CoverageId]),
    CONSTRAINT [UQ_Coverage_CoverageId_PayerId] UNIQUE ([CoverageId], [PayerId]),
    CONSTRAINT [FK_Coverage_Patient] FOREIGN KEY ([PatientId]) REFERENCES [patient].[Patient] ([PatientId]),
    CONSTRAINT [FK_Coverage_Payer] FOREIGN KEY ([PayerId]) REFERENCES [payer].[Payer] ([PayerId]),
    CONSTRAINT [CK_Coverage_Priority] CHECK ([CoveragePriority] BETWEEN 1 AND 3),
    CONSTRAINT [CK_Coverage_SubscriberSex] CHECK ([SubscriberSex] IS NULL OR [SubscriberSex] IN ('F', 'M', 'U')),
    CONSTRAINT [CK_Coverage_CopayAmount] CHECK ([CopayAmount] IS NULL OR [CopayAmount] >= 0),
    CONSTRAINT [CK_Coverage_CoinsurancePercent] CHECK ([CoinsurancePercent] IS NULL OR [CoinsurancePercent] BETWEEN 0 AND 100),
    CONSTRAINT [CK_Coverage_Dates] CHECK ([TerminationDate] IS NULL OR [TerminationDate] >= [EffectiveDate])
)
WITH
(
    SYSTEM_VERSIONING = ON
    (
        HISTORY_TABLE = [patient].[Coverage_History],
        HISTORY_RETENTION_PERIOD = 10 YEARS
    )
);
GO
-- One active coverage per priority per patient. Overlapping date ranges
-- cannot be enforced by an index; the domain layer must check them.
CREATE UNIQUE NONCLUSTERED INDEX [UX_Coverage_Patient_Priority_Active]
    ON [patient].[Coverage] ([PatientId], [CoveragePriority])
    WHERE [IsActive] = 1;
GO
CREATE NONCLUSTERED INDEX [IX_Coverage_PayerId]
    ON [patient].[Coverage] ([PayerId]);