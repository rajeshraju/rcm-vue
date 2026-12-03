-- Diagnosis pointers are composite foreign keys to billing.EncounterDiagnosis
-- (EncounterId, Sequence), so a charge cannot point at a diagnosis that does not
-- exist on its own encounter. Consequence: diagnoses must be inserted before charges,
-- and re-sequencing diagnoses requires updating the pointers in the same transaction.
CREATE TABLE [billing].[Charge]
(
    [ChargeId]          BIGINT          IDENTITY (1, 1) NOT NULL,
    [EncounterId]       BIGINT          NOT NULL,
    [LineNumber]        SMALLINT        NOT NULL,
    [ServiceDateFrom]   DATE            NOT NULL,
    [ServiceDateTo]     DATE            NOT NULL,
    [ProcedureCode]     VARCHAR(5)      NOT NULL,
    [Modifier1]         CHAR(2)         NULL,
    [Modifier2]         CHAR(2)         NULL,
    [Modifier3]         CHAR(2)         NULL,
    [Modifier4]         CHAR(2)         NULL,
    [Units]             DECIMAL(9, 3)   NOT NULL,
    [UnitOfMeasure]     CHAR(2)         NOT NULL CONSTRAINT [DF_Charge_UnitOfMeasure] DEFAULT ('UN'),
    [ChargeAmount]      DECIMAL(19, 4)  NOT NULL,
    [DiagnosisPointer1] TINYINT         NOT NULL,
    [DiagnosisPointer2] TINYINT         NULL,
    [DiagnosisPointer3] TINYINT         NULL,
    [DiagnosisPointer4] TINYINT         NULL,
    [NdcCode]           VARCHAR(11)     NULL,
    [ChargeStatus]      VARCHAR(20)     NOT NULL CONSTRAINT [DF_Charge_ChargeStatus] DEFAULT ('Active'),
    [CreatedAtUtc]      DATETIME2(3)    NOT NULL CONSTRAINT [DF_Charge_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(128)   NOT NULL,
    [UpdatedAtUtc]      DATETIME2(3)    NULL,
    [UpdatedBy]         NVARCHAR(128)   NULL,

    CONSTRAINT [PK_Charge] PRIMARY KEY CLUSTERED ([ChargeId]),
    CONSTRAINT [UQ_Charge_Encounter_LineNumber] UNIQUE ([EncounterId], [LineNumber]),
    CONSTRAINT [FK_Charge_Encounter] FOREIGN KEY ([EncounterId]) REFERENCES [billing].[Encounter] ([EncounterId]),
    CONSTRAINT [FK_Charge_ProcedureCode] FOREIGN KEY ([ProcedureCode]) REFERENCES [ref].[ProcedureCode] ([ProcedureCode]),
    CONSTRAINT [FK_Charge_Modifier1] FOREIGN KEY ([Modifier1]) REFERENCES [ref].[Modifier] ([ModifierCode]),
    CONSTRAINT [FK_Charge_Modifier2] FOREIGN KEY ([Modifier2]) REFERENCES [ref].[Modifier] ([ModifierCode]),
    CONSTRAINT [FK_Charge_Modifier3] FOREIGN KEY ([Modifier3]) REFERENCES [ref].[Modifier] ([ModifierCode]),
    CONSTRAINT [FK_Charge_Modifier4] FOREIGN KEY ([Modifier4]) REFERENCES [ref].[Modifier] ([ModifierCode]),
    CONSTRAINT [FK_Charge_DiagnosisPointer1] FOREIGN KEY ([EncounterId], [DiagnosisPointer1])
        REFERENCES [billing].[EncounterDiagnosis] ([EncounterId], [Sequence]),
    CONSTRAINT [FK_Charge_DiagnosisPointer2] FOREIGN KEY ([EncounterId], [DiagnosisPointer2])
        REFERENCES [billing].[EncounterDiagnosis] ([EncounterId], [Sequence]),
    CONSTRAINT [FK_Charge_DiagnosisPointer3] FOREIGN KEY ([EncounterId], [DiagnosisPointer3])
        REFERENCES [billing].[EncounterDiagnosis] ([EncounterId], [Sequence]),
    CONSTRAINT [FK_Charge_DiagnosisPointer4] FOREIGN KEY ([EncounterId], [DiagnosisPointer4])
        REFERENCES [billing].[EncounterDiagnosis] ([EncounterId], [Sequence]),
    CONSTRAINT [CK_Charge_LineNumber] CHECK ([LineNumber] > 0),
    CONSTRAINT [CK_Charge_ServiceDates] CHECK ([ServiceDateTo] >= [ServiceDateFrom]),
    CONSTRAINT [CK_Charge_Units] CHECK ([Units] > 0),
    CONSTRAINT [CK_Charge_UnitOfMeasure] CHECK ([UnitOfMeasure] IN ('UN', 'MJ')),
    CONSTRAINT [CK_Charge_ChargeAmount] CHECK ([ChargeAmount] >= 0),
    CONSTRAINT [CK_Charge_ModifierOrder] CHECK (
        ([Modifier2] IS NULL OR [Modifier1] IS NOT NULL) AND
        ([Modifier3] IS NULL OR [Modifier2] IS NOT NULL) AND
        ([Modifier4] IS NULL OR [Modifier3] IS NOT NULL)),
    CONSTRAINT [CK_Charge_PointerOrder] CHECK (
        ([DiagnosisPointer3] IS NULL OR [DiagnosisPointer2] IS NOT NULL) AND
        ([DiagnosisPointer4] IS NULL OR [DiagnosisPointer3] IS NOT NULL)),
    CONSTRAINT [CK_Charge_ChargeStatus] CHECK ([ChargeStatus] IN ('Active', 'Voided'))
);
GO
CREATE NONCLUSTERED INDEX [IX_Charge_ProcedureCode]
    ON [billing].[Charge] ([ProcedureCode], [ServiceDateFrom]);