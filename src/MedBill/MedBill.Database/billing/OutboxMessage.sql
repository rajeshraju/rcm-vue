-- Transactional outbox for domain events (ClaimSubmitted, RemittancePosted, ...).
-- Written in the same transaction as the business change; dispatched by MedBill.Worker.
-- Payload should carry IDs, not PHI.
CREATE TABLE [billing].[OutboxMessage]
(
    [OutboxMessageId] BIGINT            IDENTITY (1, 1) NOT NULL,
    [MessageId]       UNIQUEIDENTIFIER  NOT NULL,
    [MessageType]     VARCHAR(200)      NOT NULL,
    [Payload]         NVARCHAR(MAX)     NOT NULL,
    [OccurredAtUtc]   DATETIME2(3)      NOT NULL CONSTRAINT [DF_OutboxMessage_OccurredAtUtc] DEFAULT (SYSUTCDATETIME()),
    [ProcessedAtUtc]  DATETIME2(3)      NULL,
    [AttemptCount]    INT               NOT NULL CONSTRAINT [DF_OutboxMessage_AttemptCount] DEFAULT (0),
    [LastError]       NVARCHAR(2000)    NULL,

    CONSTRAINT [PK_OutboxMessage] PRIMARY KEY CLUSTERED ([OutboxMessageId]),
    CONSTRAINT [UQ_OutboxMessage_MessageId] UNIQUE ([MessageId]),
    CONSTRAINT [CK_OutboxMessage_Payload] CHECK (ISJSON([Payload]) = 1),
    CONSTRAINT [CK_OutboxMessage_AttemptCount] CHECK ([AttemptCount] >= 0)
);
GO
CREATE NONCLUSTERED INDEX [IX_OutboxMessage_Pending]
    ON [billing].[OutboxMessage] ([OutboxMessageId])
    INCLUDE ([AttemptCount])
    WHERE [ProcessedAtUtc] IS NULL;