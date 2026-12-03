-- ModifierCode NULL = rate for the procedure without a pricing modifier.
CREATE TABLE [ref].[FeeScheduleRate]
(
    [FeeScheduleRateId] BIGINT          IDENTITY (1, 1) NOT NULL,
    [FeeScheduleId]     INT             NOT NULL,
    [ProcedureCode]     VARCHAR(5)      NOT NULL,
    [ModifierCode]      CHAR(2)         NULL,
    [Amount]            DECIMAL(19, 4)  NOT NULL,
    [EffectiveDate]     DATE            NOT NULL,
    [TerminationDate]   DATE            NULL,
    [CreatedAtUtc]      DATETIME2(3)    NOT NULL CONSTRAINT [DF_FeeScheduleRate_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(128)   NOT NULL,

    CONSTRAINT [PK_FeeScheduleRate] PRIMARY KEY CLUSTERED ([FeeScheduleRateId]),
    CONSTRAINT [FK_FeeScheduleRate_FeeSchedule] FOREIGN KEY ([FeeScheduleId]) REFERENCES [ref].[FeeSchedule] ([FeeScheduleId]),
    CONSTRAINT [FK_FeeScheduleRate_ProcedureCode] FOREIGN KEY ([ProcedureCode]) REFERENCES [ref].[ProcedureCode] ([ProcedureCode]),
    CONSTRAINT [FK_FeeScheduleRate_Modifier] FOREIGN KEY ([ModifierCode]) REFERENCES [ref].[Modifier] ([ModifierCode]),
    CONSTRAINT [UQ_FeeScheduleRate] UNIQUE ([FeeScheduleId], [ProcedureCode], [ModifierCode], [EffectiveDate]),
    CONSTRAINT [CK_FeeScheduleRate_Amount] CHECK ([Amount] >= 0),
    CONSTRAINT [CK_FeeScheduleRate_Dates] CHECK ([TerminationDate] IS NULL OR [TerminationDate] >= [EffectiveDate])
);