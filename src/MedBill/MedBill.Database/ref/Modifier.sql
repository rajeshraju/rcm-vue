CREATE TABLE [ref].[Modifier]
(
    [ModifierCode]    CHAR(2)        NOT NULL,
    [Description]     NVARCHAR(255)  NOT NULL,
    [IsPricing]       BIT            NOT NULL CONSTRAINT [DF_Modifier_IsPricing] DEFAULT (0),
    [EffectiveDate]   DATE           NOT NULL,
    [TerminationDate] DATE           NULL,
    [CreatedAtUtc]    DATETIME2(3)   NOT NULL CONSTRAINT [DF_Modifier_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [UpdatedAtUtc]    DATETIME2(3)   NULL,

    CONSTRAINT [PK_Modifier] PRIMARY KEY CLUSTERED ([ModifierCode]),
    CONSTRAINT [CK_Modifier_Dates] CHECK ([TerminationDate] IS NULL OR [TerminationDate] >= [EffectiveDate])
);