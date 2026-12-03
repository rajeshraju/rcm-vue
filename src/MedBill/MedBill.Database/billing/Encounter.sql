CREATE TABLE [billing].[Encounter]
(
    [EncounterId]              BIGINT         IDENTITY (1, 1) NOT NULL,
    [PatientId]                BIGINT         NOT NULL,
    [RenderingProviderId]      INT            NOT NULL,
    [BillingProviderId]        INT            NOT NULL,
    [ReferringProviderId]      INT            NULL,
    [DateOfService]            DATE           NOT NULL,
    [PlaceOfServiceCode]       CHAR(2)        NOT NULL,
    [PriorAuthorizationNumber] VARCHAR(50)    NULL,
    [EncounterStatus]          VARCHAR(20)    NOT NULL CONSTRAINT [DF_Encounter_EncounterStatus] DEFAULT ('Open'),
    [RowVersion]               ROWVERSION     NOT NULL,
    [CreatedAtUtc]             DATETIME2(3)   NOT NULL CONSTRAINT [DF_Encounter_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                NVARCHAR(128)  NOT NULL,
    [UpdatedAtUtc]             DATETIME2(3)   NULL,
    [UpdatedBy]                NVARCHAR(128)  NULL,

    CONSTRAINT [PK_Encounter] PRIMARY KEY CLUSTERED ([EncounterId]),
    CONSTRAINT [FK_Encounter_Patient] FOREIGN KEY ([PatientId]) REFERENCES [patient].[Patient] ([PatientId]),
    CONSTRAINT [FK_Encounter_RenderingProvider] FOREIGN KEY ([RenderingProviderId]) REFERENCES [billing].[Provider] ([ProviderId]),
    CONSTRAINT [FK_Encounter_BillingProvider] FOREIGN KEY ([BillingProviderId]) REFERENCES [billing].[Provider] ([ProviderId]),
    CONSTRAINT [FK_Encounter_ReferringProvider] FOREIGN KEY ([ReferringProviderId]) REFERENCES [billing].[Provider] ([ProviderId]),
    CONSTRAINT [FK_Encounter_PlaceOfService] FOREIGN KEY ([PlaceOfServiceCode]) REFERENCES [ref].[PlaceOfService] ([PlaceOfServiceCode]),
    CONSTRAINT [CK_Encounter_EncounterStatus] CHECK ([EncounterStatus] IN ('Open', 'ReadyToBill', 'Billed', 'Void'))
);
GO
CREATE NONCLUSTERED INDEX [IX_Encounter_Patient_DateOfService]
    ON [billing].[Encounter] ([PatientId], [DateOfService]);
GO
CREATE NONCLUSTERED INDEX [IX_Encounter_ReadyToBill]
    ON [billing].[Encounter] ([DateOfService])
    INCLUDE ([PatientId], [BillingProviderId])
    WHERE [EncounterStatus] = 'ReadyToBill';