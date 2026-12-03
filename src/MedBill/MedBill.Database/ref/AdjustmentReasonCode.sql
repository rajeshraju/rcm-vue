-- CARC: Claim Adjustment Reason Codes (X12 code list).
CREATE TABLE [ref].[AdjustmentReasonCode]
(
    [ReasonCode]    VARCHAR(5)      NOT NULL,
    [Description]   NVARCHAR(1000)  NOT NULL,
    [StartDate]     DATE            NOT NULL,
    [StopDate]      DATE            NULL,
    [CreatedAtUtc]  DATETIME2(3)    NOT NULL CONSTRAINT [DF_AdjustmentReasonCode_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [UpdatedAtUtc]  DATETIME2(3)    NULL,

    CONSTRAINT [PK_AdjustmentReasonCode] PRIMARY KEY CLUSTERED ([ReasonCode]),
    CONSTRAINT [CK_AdjustmentReasonCode_Dates] CHECK ([StopDate] IS NULL OR [StopDate] >= [StartDate])
);