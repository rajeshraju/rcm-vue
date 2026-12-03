
/*
Post-deployment script. In Visual Studio, set this file's Build Action to "PostDeploy".
Seeds only the claim status lookup, whose IDs the filtered index on billing.Claim
depends on. Load CPT/HCPCS, ICD-10-CM, modifiers, place of service, CARC and RARC
from their official (and, for CPT, licensed) sources with a separate import job.
Re-runnable: MERGE inserts missing rows and corrects changed ones.
*/
MERGE INTO [ref].[ClaimStatus] AS [target]
USING (VALUES
    (CAST(1  AS TINYINT), 'Draft',           N'Draft',                   CAST(1 AS BIT), CAST(1  AS TINYINT)),
    (CAST(2  AS TINYINT), 'Scrubbed',        N'Scrubbed',                CAST(1 AS BIT), CAST(2  AS TINYINT)),
    (CAST(3  AS TINYINT), 'ReadyToSubmit',   N'Ready to submit',         CAST(1 AS BIT), CAST(3  AS TINYINT)),
    (CAST(4  AS TINYINT), 'Submitted',       N'Submitted',               CAST(1 AS BIT), CAST(4  AS TINYINT)),
    (CAST(5  AS TINYINT), 'Rejected',        N'Rejected (front end)',    CAST(1 AS BIT), CAST(5  AS TINYINT)),
    (CAST(6  AS TINYINT), 'AcceptedByPayer', N'Accepted by payer',       CAST(1 AS BIT), CAST(6  AS TINYINT)),
    (CAST(7  AS TINYINT), 'Adjudicated',     N'Adjudicated',             CAST(1 AS BIT), CAST(7  AS TINYINT)),
    (CAST(8  AS TINYINT), 'Paid',            N'Paid',                    CAST(1 AS BIT), CAST(8  AS TINYINT)),
    (CAST(9  AS TINYINT), 'PartiallyPaid',   N'Partially paid',          CAST(1 AS BIT), CAST(9  AS TINYINT)),
    (CAST(10 AS TINYINT), 'Denied',          N'Denied',                  CAST(1 AS BIT), CAST(10 AS TINYINT)),
    (CAST(11 AS TINYINT), 'Appealed',        N'Appealed',                CAST(1 AS BIT), CAST(11 AS TINYINT)),
    (CAST(12 AS TINYINT), 'PatientBilled',   N'Billed to patient',       CAST(1 AS BIT), CAST(12 AS TINYINT)),
    (CAST(13 AS TINYINT), 'Closed',          N'Closed',                  CAST(0 AS BIT), CAST(13 AS TINYINT)),
    (CAST(14 AS TINYINT), 'Voided',          N'Voided',                  CAST(0 AS BIT), CAST(14 AS TINYINT))
) AS [source] ([ClaimStatusId], [Code], [Name], [IsOpen], [SortOrder])
ON [target].[ClaimStatusId] = [source].[ClaimStatusId]
WHEN MATCHED AND (
        [target].[Code]      <> [source].[Code] OR
        [target].[Name]      <> [source].[Name] OR
        [target].[IsOpen]    <> [source].[IsOpen] OR
        [target].[SortOrder] <> [source].[SortOrder])
    THEN UPDATE SET
        [Code]      = [source].[Code],
        [Name]      = [source].[Name],
        [IsOpen]    = [source].[IsOpen],
        [SortOrder] = [source].[SortOrder]
WHEN NOT MATCHED BY TARGET
    THEN INSERT ([ClaimStatusId], [Code], [Name], [IsOpen], [SortOrder])
         VALUES ([source].[ClaimStatusId], [source].[Code], [source].[Name], [source].[IsOpen], [source].[SortOrder]);
GO
