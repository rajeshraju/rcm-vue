-- One row per 835 transaction (BPR/TRN). SourceFileHash makes ingestion idempotent:
-- the same file cannot be loaded twice.
CREATE TABLE [billing].[Remittance]
(
    [RemittanceId]       BIGINT          IDENTITY (1, 1) NOT NULL,
    [PayerId]            INT             NOT NULL,
    [PaymentMethodCode]  VARCHAR(3)      NOT NULL,  -- 835 BPR04
    [TraceNumber]        VARCHAR(50)     NOT NULL,  -- 835 TRN02: check or EFT trace number
    [PaymentDate]        DATE            NOT NULL,
    [TotalPaymentAmount] DECIMAL(19, 4)  NOT NULL,
    [SourceFileName]     NVARCHAR(260)   NOT NULL,
    [SourceFileHash]     CHAR(64)        NOT NULL,  -- SHA-256 hex of the raw file
    [PostingStatus]      VARCHAR(20)     NOT NULL CONSTRAINT [DF_Remittance_PostingStatus] DEFAULT ('Received'),
    [ReceivedAtUtc]      DATETIME2(3)    NOT NULL CONSTRAINT [DF_Remittance_ReceivedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [PostedAtUtc]        DATETIME2(3)    NULL,
    [PostedBy]           NVARCHAR(128)   NULL,
    [RowVersion]         ROWVERSION      NOT NULL,

    CONSTRAINT [PK_Remittance] PRIMARY KEY CLUSTERED ([RemittanceId]),
    CONSTRAINT [UQ_Remittance_SourceFileHash] UNIQUE ([SourceFileHash]),
    CONSTRAINT [FK_Remittance_Payer] FOREIGN KEY ([PayerId]) REFERENCES [payer].[Payer] ([PayerId]),
    CONSTRAINT [CK_Remittance_PaymentMethodCode] CHECK ([PaymentMethodCode] IN ('ACH', 'BOP', 'CHK', 'FWT', 'NON')),
    CONSTRAINT [CK_Remittance_PostingStatus] CHECK ([PostingStatus] IN ('Received', 'PartiallyPosted', 'Posted', 'Exception'))
);
GO
CREATE NONCLUSTERED INDEX [IX_Remittance_Payer_TraceNumber]
    ON [billing].[Remittance] ([PayerId], [TraceNumber]);
GO
CREATE NONCLUSTERED INDEX [IX_Remittance_Unposted]
    ON [billing].[Remittance] ([ReceivedAtUtc])
    INCLUDE ([PayerId], [TotalPaymentAmount])
    WHERE [PostingStatus] <> 'Posted';