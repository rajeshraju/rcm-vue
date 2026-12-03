CREATE TABLE [payer].[Payer]
(
    [PayerId]                      INT            IDENTITY (1, 1) NOT NULL,
    [PayerCode]                    VARCHAR(20)    NOT NULL,
    [Name]                         NVARCHAR(200)  NOT NULL,
    [ElectronicPayerId]            VARCHAR(20)    NULL,      -- clearinghouse payer ID
    [ClaimFilingIndicatorCode]     CHAR(2)        NOT NULL,  -- 837 SBR09, e.g. CI, MB, MC, BL
    [TimelyFilingDays]             SMALLINT       NOT NULL CONSTRAINT [DF_Payer_TimelyFilingDays] DEFAULT (365),
    [SupportsElectronicClaims]     BIT            NOT NULL CONSTRAINT [DF_Payer_SupportsElectronicClaims] DEFAULT (1),
    [SupportsElectronicRemittance] BIT            NOT NULL CONSTRAINT [DF_Payer_SupportsElectronicRemittance] DEFAULT (1),
    [SupportsEligibilityInquiry]   BIT            NOT NULL CONSTRAINT [DF_Payer_SupportsEligibilityInquiry] DEFAULT (1),
    [AddressLine1]                 NVARCHAR(200)  NULL,
    [AddressLine2]                 NVARCHAR(200)  NULL,
    [City]                         NVARCHAR(100)  NULL,
    [StateCode]                    CHAR(2)        NULL,
    [PostalCode]                   VARCHAR(10)    NULL,
    [Phone]                        VARCHAR(20)    NULL,
    [IsActive]                     BIT            NOT NULL CONSTRAINT [DF_Payer_IsActive] DEFAULT (1),
    [CreatedAtUtc]                 DATETIME2(3)   NOT NULL CONSTRAINT [DF_Payer_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                    NVARCHAR(128)  NOT NULL,
    [UpdatedAtUtc]                 DATETIME2(3)   NULL,
    [UpdatedBy]                    NVARCHAR(128)  NULL,

    CONSTRAINT [PK_Payer] PRIMARY KEY CLUSTERED ([PayerId]),
    CONSTRAINT [UQ_Payer_PayerCode] UNIQUE ([PayerCode]),
    CONSTRAINT [CK_Payer_TimelyFilingDays] CHECK ([TimelyFilingDays] > 0)
);
GO
CREATE NONCLUSTERED INDEX [IX_Payer_ElectronicPayerId]
    ON [payer].[Payer] ([ElectronicPayerId])
    WHERE [ElectronicPayerId] IS NOT NULL;