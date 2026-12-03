CREATE TABLE [ref].[PlaceOfService]
(
    [PlaceOfServiceCode] CHAR(2)        NOT NULL,
    [Name]               NVARCHAR(100)  NOT NULL,
    [Description]        NVARCHAR(500)  NULL,
    [EffectiveDate]      DATE           NOT NULL,
    [TerminationDate]    DATE           NULL,
    [CreatedAtUtc]       DATETIME2(3)   NOT NULL CONSTRAINT [DF_PlaceOfService_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [UpdatedAtUtc]       DATETIME2(3)   NULL,

    CONSTRAINT [PK_PlaceOfService] PRIMARY KEY CLUSTERED ([PlaceOfServiceCode]),
    CONSTRAINT [CK_PlaceOfService_Code] CHECK ([PlaceOfServiceCode] LIKE '[0-9][0-9]'),
    CONSTRAINT [CK_PlaceOfService_Dates] CHECK ([TerminationDate] IS NULL OR [TerminationDate] >= [EffectiveDate])
);