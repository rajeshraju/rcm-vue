-- ICD-10-CM diagnosis codes, stored without the dot (E11.9 -> E119).
CREATE TABLE [ref].[DiagnosisCode]
(
    [Icd10Code]       VARCHAR(7)     NOT NULL,
    [Description]     NVARCHAR(400)  NOT NULL,
    [IsBillable]      BIT            NOT NULL CONSTRAINT [DF_DiagnosisCode_IsBillable] DEFAULT (1),
    [EffectiveDate]   DATE           NOT NULL,
    [TerminationDate] DATE           NULL,
    [CreatedAtUtc]    DATETIME2(3)   NOT NULL CONSTRAINT [DF_DiagnosisCode_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [UpdatedAtUtc]    DATETIME2(3)   NULL,

    CONSTRAINT [PK_DiagnosisCode] PRIMARY KEY CLUSTERED ([Icd10Code]),
    CONSTRAINT [CK_DiagnosisCode_NoDot] CHECK (CHARINDEX('.', [Icd10Code]) = 0),
    CONSTRAINT [CK_DiagnosisCode_Dates] CHECK ([TerminationDate] IS NULL OR [TerminationDate] >= [EffectiveDate])
);