-- PayerId NULL = the practice's own standard charge schedule.
CREATE TABLE [ref].[FeeSchedule]
(
    [FeeScheduleId]   INT            IDENTITY (1, 1) NOT NULL,
    [Name]            NVARCHAR(100)  NOT NULL,
    [PayerId]         INT            NULL,
    [EffectiveDate]   DATE           NOT NULL,
    [TerminationDate] DATE           NULL,
    [CreatedAtUtc]    DATETIME2(3)   NOT NULL CONSTRAINT [DF_FeeSchedule_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]       NVARCHAR(128)  NOT NULL,
    [UpdatedAtUtc]    DATETIME2(3)   NULL,
    [UpdatedBy]       NVARCHAR(128)  NULL,

    CONSTRAINT [PK_FeeSchedule] PRIMARY KEY CLUSTERED ([FeeScheduleId]),
    CONSTRAINT [UQ_FeeSchedule_Name] UNIQUE ([Name]),
    CONSTRAINT [FK_FeeSchedule_Payer] FOREIGN KEY ([PayerId]) REFERENCES [payer].[Payer] ([PayerId]),
    CONSTRAINT [CK_FeeSchedule_Dates] CHECK ([TerminationDate] IS NULL OR [TerminationDate] >= [EffectiveDate])
);
GO
CREATE NONCLUSTERED INDEX [IX_FeeSchedule_PayerId]
    ON [ref].[FeeSchedule] ([PayerId], [EffectiveDate]);