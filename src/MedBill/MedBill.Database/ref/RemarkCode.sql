-- RARC: Remittance Advice Remark Codes (X12 code list).
CREATE TABLE [ref].[RemarkCode]
(
    [RemarkCode]    VARCHAR(7)      NOT NULL,
    [Description]   NVARCHAR(2000)  NOT NULL,
    [StartDate]     DATE            NOT NULL,
    [StopDate]      DATE            NULL,
    [CreatedAtUtc]  DATETIME2(3)    NOT NULL CONSTRAINT [DF_RemarkCode_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [UpdatedAtUtc]  DATETIME2(3)    NULL,

    CONSTRAINT [PK_RemarkCode] PRIMARY KEY CLUSTERED ([RemarkCode]),
    CONSTRAINT [CK_RemarkCode_Dates] CHECK ([StopDate] IS NULL OR [StopDate] >= [StartDate])
);