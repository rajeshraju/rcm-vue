-- Sequence is the diagnosis pointer used by billing.Charge (837P allows 12).
CREATE TABLE [billing].[EncounterDiagnosis]
(
    [EncounterDiagnosisId] BIGINT         IDENTITY (1, 1) NOT NULL,
    [EncounterId]          BIGINT         NOT NULL,
    [Icd10Code]            VARCHAR(7)     NOT NULL,
    [Sequence]             TINYINT        NOT NULL,
    [CreatedAtUtc]         DATETIME2(3)   NOT NULL CONSTRAINT [DF_EncounterDiagnosis_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(128)  NOT NULL,

    CONSTRAINT [PK_EncounterDiagnosis] PRIMARY KEY CLUSTERED ([EncounterDiagnosisId]),
    CONSTRAINT [FK_EncounterDiagnosis_Encounter] FOREIGN KEY ([EncounterId]) REFERENCES [billing].[Encounter] ([EncounterId]),
    CONSTRAINT [FK_EncounterDiagnosis_DiagnosisCode] FOREIGN KEY ([Icd10Code]) REFERENCES [ref].[DiagnosisCode] ([Icd10Code]),
    CONSTRAINT [UQ_EncounterDiagnosis_Encounter_Sequence] UNIQUE ([EncounterId], [Sequence]),
    CONSTRAINT [UQ_EncounterDiagnosis_Encounter_Code] UNIQUE ([EncounterId], [Icd10Code]),
    CONSTRAINT [CK_EncounterDiagnosis_Sequence] CHECK ([Sequence] BETWEEN 1 AND 12)
);