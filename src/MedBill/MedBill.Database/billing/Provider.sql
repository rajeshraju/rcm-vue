-- NPI check digit (Luhn) is validated in the domain layer; the CHECK only enforces format.
CREATE TABLE [billing].[Provider]
(
    [ProviderId]       INT            IDENTITY (1, 1) NOT NULL,
    [Npi]              CHAR(10)       NOT NULL,
    [EntityTypeCode]   CHAR(1)        NOT NULL,  -- 1 = individual, 2 = organization
    [FirstName]        NVARCHAR(100)  NULL,
    [LastName]         NVARCHAR(100)  NULL,
    [OrganizationName] NVARCHAR(200)  NULL,
    [TaxonomyCode]     CHAR(10)       NOT NULL,
    [TaxId]            CHAR(9)        NULL,
    [TaxIdType]        CHAR(1)        NULL,      -- E = EIN, S = SSN (treat S as sensitive)
    [AddressLine1]     NVARCHAR(200)  NULL,
    [AddressLine2]     NVARCHAR(200)  NULL,
    [City]             NVARCHAR(100)  NULL,
    [StateCode]        CHAR(2)        NULL,
    [PostalCode]       VARCHAR(10)    NULL,
    [IsActive]         BIT            NOT NULL CONSTRAINT [DF_Provider_IsActive] DEFAULT (1),
    [CreatedAtUtc]     DATETIME2(3)   NOT NULL CONSTRAINT [DF_Provider_CreatedAtUtc] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]        NVARCHAR(128)  NOT NULL,
    [UpdatedAtUtc]     DATETIME2(3)   NULL,
    [UpdatedBy]        NVARCHAR(128)  NULL,

    CONSTRAINT [PK_Provider] PRIMARY KEY CLUSTERED ([ProviderId]),
    CONSTRAINT [UQ_Provider_Npi] UNIQUE ([Npi]),
    CONSTRAINT [CK_Provider_Npi] CHECK ([Npi] LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT [CK_Provider_EntityTypeCode] CHECK ([EntityTypeCode] IN ('1', '2')),
    CONSTRAINT [CK_Provider_Name] CHECK (
        ([EntityTypeCode] = '1' AND [LastName] IS NOT NULL) OR
        ([EntityTypeCode] = '2' AND [OrganizationName] IS NOT NULL)),
    CONSTRAINT [CK_Provider_TaxId] CHECK ([TaxId] IS NULL OR [TaxId] LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT [CK_Provider_TaxIdType] CHECK (
        ([TaxId] IS NULL AND [TaxIdType] IS NULL) OR
        ([TaxId] IS NOT NULL AND [TaxIdType] IN ('E', 'S')))
);