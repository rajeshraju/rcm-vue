-- Claim lifecycle states. IDs are fixed and seeded by Script.PostDeployment.sql;
-- the filtered work-queue index on billing.Claim depends on them.
CREATE TABLE [ref].[ClaimStatus]
(
    [ClaimStatusId] TINYINT        NOT NULL,
    [Code]          VARCHAR(30)    NOT NULL,
    [Name]          NVARCHAR(100)  NOT NULL,
    [IsOpen]        BIT            NOT NULL,
    [SortOrder]     TINYINT        NOT NULL,

    CONSTRAINT [PK_ClaimStatus] PRIMARY KEY CLUSTERED ([ClaimStatusId]),
    CONSTRAINT [UQ_ClaimStatus_Code] UNIQUE ([Code])
);