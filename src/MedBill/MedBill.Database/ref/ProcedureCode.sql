-- CPT and HCPCS Level II procedure codes.
-- CPT descriptors are licensed by the AMA: load them only under a valid license.
CREATE TABLE [ref].[ProcedureCode]
(
    [ProcedureCode]    VARCHAR(5)      NOT NULL,
    [CodeSystem]       VARCHAR(5)      NOT NULL,
    [ShortDescription] NVARCHAR(100)   NOT NULL,
    [LongDescription]  NVARCHAR(1000)  NULL,
    [EffectiveDate]    DATE            NOT NULL,
    [TerminationDate]  DATE            NULL,
    [CreatedAtUtc]     DATETIME2(3)    NOT NULL CONSTRAINT [DF_ProcedureCode_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [UpdatedAtUtc]     DATETIME2(3)    NULL,

    CONSTRAINT [PK_ProcedureCode] PRIMARY KEY CLUSTERED ([ProcedureCode]),
    CONSTRAINT [CK_ProcedureCode_CodeSystem] CHECK ([CodeSystem] IN ('CPT', 'HCPCS')),
    CONSTRAINT [CK_ProcedureCode_Dates] CHECK ([TerminationDate] IS NULL OR [TerminationDate] >= [EffectiveDate])
);