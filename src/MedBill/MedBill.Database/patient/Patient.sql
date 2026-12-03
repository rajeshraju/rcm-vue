-- System-versioned temporal table: every change is kept in patient.Patient_History.
-- Ssn: created as plaintext so the project builds. Encrypt it with the SSMS
-- Always Encrypted wizard (deterministic only if exact-match lookup is required),
-- then import the column master key and column encryption key into this project.
-- No CHECK constraint on Ssn: constraints cannot reference Always Encrypted columns.
CREATE TABLE [patient].[Patient]
(
    [PatientId]           BIGINT         IDENTITY (1, 1) NOT NULL,
    [MedicalRecordNumber] VARCHAR(20)    NOT NULL,
    [FirstName]           NVARCHAR(100)  NOT NULL,
    [MiddleName]          NVARCHAR(100)  NULL,
    [LastName]            NVARCHAR(100)  NOT NULL,
    [Suffix]              NVARCHAR(10)   NULL,
    [DateOfBirth]         DATE           NOT NULL,
    [Sex]                 CHAR(1)        NOT NULL,  -- administrative sex as billed on 837 (F, M, U)
    [Ssn]                 CHAR(9)        COLLATE Latin1_General_BIN2 NULL,
    [SsnLast4]            CHAR(4)        NULL,      -- set by the application for display and search
    [AddressLine1]        NVARCHAR(200)  NULL,
    [AddressLine2]        NVARCHAR(200)  NULL,
    [City]                NVARCHAR(100)  NULL,
    [StateCode]           CHAR(2)        NULL,
    [PostalCode]          VARCHAR(10)    NULL,
    [Phone]               VARCHAR(20)    NULL,
    [Email]               NVARCHAR(254)  NULL,
    [IsActive]            BIT            NOT NULL CONSTRAINT [DF_Patient_IsActive] DEFAULT (1),
    [CreatedAtUtc]        DATETIME2(3)   NOT NULL CONSTRAINT [DF_Patient_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(128)  NOT NULL,
    [UpdatedAtUtc]        DATETIME2(3)   NULL,
    [UpdatedBy]           NVARCHAR(128)  NULL,
    [ValidFrom]           DATETIME2(7)   GENERATED ALWAYS AS ROW START NOT NULL,
    [ValidTo]             DATETIME2(7)   GENERATED ALWAYS AS ROW END NOT NULL,
    PERIOD FOR SYSTEM_TIME ([ValidFrom], [ValidTo]),

    CONSTRAINT [PK_Patient] PRIMARY KEY CLUSTERED ([PatientId]),
    CONSTRAINT [UQ_Patient_MedicalRecordNumber] UNIQUE ([MedicalRecordNumber]),
    CONSTRAINT [CK_Patient_Sex] CHECK ([Sex] IN ('F', 'M', 'U')),
    CONSTRAINT [CK_Patient_SsnLast4] CHECK ([SsnLast4] IS NULL OR [SsnLast4] LIKE '[0-9][0-9][0-9][0-9]')
)
WITH
(
    SYSTEM_VERSIONING = ON
    (
        HISTORY_TABLE = [patient].[Patient_History],
        HISTORY_RETENTION_PERIOD = 10 YEARS
    )
);
GO
CREATE NONCLUSTERED INDEX [IX_Patient_Name_DateOfBirth]
    ON [patient].[Patient] ([LastName], [FirstName], [DateOfBirth]);
GO
CREATE NONCLUSTERED INDEX [IX_Patient_DateOfBirth]
    ON [patient].[Patient] ([DateOfBirth])
    INCLUDE ([LastName], [FirstName]);