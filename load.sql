

USE LinkedInDW;
GO

PRINT 'Starting data load process from staging tables...';
GO

-- ==========================================================================
-- Step 1: Load Dimension Tables
-- ==========================================================================


PRINT 'Truncating all tables...';
-- Bridge Tables (dependent tables first)
TRUNCATE TABLE dbo.BridgeCompanySpeciality;
TRUNCATE TABLE dbo.BridgeJobBenefit;
TRUNCATE TABLE dbo.BridgeJobIndustry;
TRUNCATE TABLE dbo.BridgeJobSkill;
-- Fact Tables
TRUNCATE TABLE dbo.FactJobPosting;
TRUNCATE TABLE dbo.FactCompanySnapshot;
-- Dimension Tables (with proper order for foreign key dependencies)
DELETE FROM dbo.DimJob;
DELETE FROM dbo.DimCompensationDetails;
DELETE FROM dbo.DimSpeciality;
DELETE FROM dbo.DimBenefitType;
DELETE FROM dbo.DimExperienceLevel;
DELETE FROM dbo.DimIndustry;
DELETE FROM dbo.DimSkill;
DELETE FROM dbo.DimLocation;
DELETE FROM dbo.DimCompany;
DELETE FROM dbo.DimDate;
PRINT 'All tables truncated.';
GO

-- Load DimDate 
PRINT 'Loading DimDate...';
INSERT INTO dbo.DimDate (
    DateSK, DateValue, DayOfWeek, DayNumInMonth, DayNumOverall,
    DayName, DayAbbrev, IsWeekend, WeekNumInYear, WeekNumOverall,
    WeekBeginDate, WeekBeginDateKey, Month, MonthNumOverall,
    MonthName, MonthAbbrev, Quarter, Year, YearMonth,
    FiscalMonth, FiscalQuarter, FiscalYear, LastDayInMonthFlag, SameDayYearAgoDate
)
SELECT DISTINCT -- Add DISTINCT 
    date_key AS DateSK,
    full_date AS DateValue,
    day_of_week AS DayOfWeek,
    day_num_in_month AS DayNumInMonth,
    day_num_overall AS DayNumOverall,
    day_name AS DayName,
    day_abbrev AS DayAbbrev,
    CASE WHEN weekday_flag = 'Weekend' THEN 1 ELSE 0 END AS IsWeekend,
    week_num_in_year AS WeekNumInYear,
    week_num_overall AS WeekNumOverall,
    week_begin_date AS WeekBeginDate,
    week_begin_date_key AS WeekBeginDateKey,
    month AS Month,
    month_num_overall AS MonthNumOverall,
    month_name AS MonthName,
    month_abbrev AS MonthAbbrev,
    quarter AS Quarter,
    year AS Year,
    yearmo AS YearMonth,
    fiscal_month AS FiscalMonth,
    fiscal_quarter AS FiscalQuarter,
    fiscal_year AS FiscalYear,
    CASE WHEN last_day_in_month_flag = 'LastDay' THEN 1 ELSE 0 END AS LastDayInMonthFlag,
    same_day_year_ago_date AS SameDayYearAgoDate
FROM JobDWStage.dbo.Stg_DimDate;
PRINT 'DimDate loaded.';
GO

-- Load DimCompany
PRINT 'Loading DimCompany...';
INSERT INTO dbo.DimCompany (
    CompanyID, Name, Description, CompanySizeRaw,
    State, Country, City, ZipCode, Address, URL,
    EmployeeCount, FollowerCount, SourceTimeRecorded,
    ValidFrom, ValidTo, IsCurrent
)
SELECT
    c.CompanyID,
    c.Name,
    c.Description,
    c.CompanySizeRaw,
    c.State,
    c.Country,
    c.City,
    c.ZipCode,
    c.Address,
    c.URL,
    s.EmployeeCount,
    s.FollowerCount,
    c.SourceTimeRecorded,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimCompany c
LEFT JOIN (
    SELECT 
        CompanyID, 
        MAX(EmployeeCount) AS EmployeeCount, 
        MAX(FollowerCount) AS FollowerCount
    FROM JobDWStage.dbo.Stg_FactCompanySnapshot
    GROUP BY CompanyID
) s ON c.CompanyID = s.CompanyID;
PRINT 'DimCompany loaded.';
GO

-- Load DimLocation
PRINT 'Loading DimLocation...';
INSERT INTO dbo.DimLocation (
    LocationString, City, State, ZipCode, FIPS,
    ValidFrom, ValidTo, IsCurrent
)
SELECT DISTINCT -- Using DISTINCT
    LocationString,
    City,
    State,
    ZipCode,
    FIPS,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimLocation
WHERE LocationString IS NOT NULL;
PRINT 'DimLocation loaded.';
GO

-- Load DimSkill
PRINT 'Loading DimSkill...';
INSERT INTO dbo.DimSkill (
    SkillAbr, SkillName, ValidFrom, ValidTo, IsCurrent
)
SELECT 
    SkillAbr,
    MAX(SkillName) AS SkillName,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimSkill
WHERE SkillAbr IS NOT NULL
GROUP BY SkillAbr;
PRINT 'DimSkill loaded.';
GO

-- Load DimIndustry
PRINT 'Loading DimIndustry...';
INSERT INTO dbo.DimIndustry (
    IndustryID, IndustryName, ValidFrom, ValidTo, IsCurrent
)
SELECT 
    IndustryID,
    ISNULL(MAX(IndustryName),'N/A') AS IndustryName,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimIndustry
WHERE IndustryID IS NOT NULL
GROUP BY IndustryID; 
PRINT 'DimIndustry loaded.';
GO

-- Load DimExperienceLevel
PRINT 'Loading DimExperienceLevel...';
INSERT INTO dbo.DimExperienceLevel (
    FormattedExperienceLevel, ValidFrom, ValidTo, IsCurrent
)
SELECT DISTINCT
    FormattedExperienceLevel,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimExperienceLevel
WHERE FormattedExperienceLevel IS NOT NULL;
PRINT 'DimExperienceLevel loaded.';
GO

-- Load DimBenefitType
PRINT 'Loading DimBenefitType...';
INSERT INTO dbo.DimBenefitType (
    BenefitName, ValidFrom, ValidTo, IsCurrent
)
SELECT DISTINCT
    BenefitName,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimBenefitType
WHERE BenefitName IS NOT NULL;
PRINT 'DimBenefitType loaded.';
GO

-- Load DimSpeciality
INSERT INTO dbo.DimSpeciality (
    SpecialityName, ValidFrom, ValidTo, IsCurrent
)
SELECT DISTINCT
    LTRIM(RTRIM(
        REPLACE(
            REPLACE(
                REPLACE(
                    REPLACE(SpecialityName, '#', ''),
                '&', ''),
            '?', ''),
        '+', '')
    )) AS SpecialityNameCleaned,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimSpeciality
WHERE SpecialityName IS NOT NULL
  AND LTRIM(RTRIM(SpecialityName)) <> '';
PRINT 'DimSpeciality loaded.';
GO

-- Load DimCompensationDetails
PRINT 'Loading DimCompensationDetails...';
INSERT INTO dbo.DimCompensationDetails (
    PayPeriod, Currency, CompensationType, ValidFrom, ValidTo, IsCurrent
)
SELECT DISTINCT
    PayPeriod,
    Currency,
    CompensationType,
    GETDATE() AS ValidFrom,
    '9999-12-31' AS ValidTo,
    1 AS IsCurrent
FROM JobDWStage.dbo.Stg_DimCompensationDetails;
PRINT 'DimCompensationDetails loaded.';
GO

-- Load DimJob
PRINT 'Loading DimJob...';
INSERT INTO dbo.DimJob (
    JobID, CompanySK_at_listing, ExperienceLevelSK, Title, Description,
    FormattedWorkType, RemoteAllowed, JobPostingURL, ApplicationURL,
    ApplicationType, SkillsDesc, PostingDomain, Sponsored, WorkType,
    OriginalListedTime_raw, ListedTime_raw, Expiry_raw,
    OriginalListedTimestamp, ListedTimestamp, ExpiryTimestamp
)
SELECT 
    j.JobID,
    c.CompanySK AS CompanySK_at_listing,
    e.ExperienceLevelSK,
    j.Title,
    j.Description,
    j.FormattedWorkType,
    ISNULL(j.RemoteAllowed,0) AS RemoteAllowed,
    j.JobPostingURL,
    ISNULL(j.ApplicationURL,'N/A') AS ApplicationURL,
    j.ApplicationType,
    ISNULL(j.SkillsDesc,'N/A') AS SkillsDesc,
    ISNULL(j.PostingDomain,'N/A') AS PostingDomain,
    j.Sponsored,
    ISNULL(j.WorkType,'N/A') AS WorkType,
    CASE 
        WHEN j.OriginalListedTime_raw IS NULL THEN NULL
        ELSE CAST(j.OriginalListedTime_raw AS decimal(20,0))
    END,
    CASE 
        WHEN j.ListedTime_raw IS NULL THEN NULL
        ELSE CAST(j.ListedTime_raw AS decimal(20,0))
    END,
    CASE 
        WHEN j.Expiry_raw IS NULL THEN NULL
        ELSE CAST(j.Expiry_raw AS decimal(20,0))
    END,
    j.OriginalListedTimestamp,
    j.ListedTimestamp,
    j.ExpiryTimestamp
FROM JobDWStage.dbo.Stg_DimJob j
LEFT JOIN dbo.DimCompany c ON j.CompanyID = c.CompanyID AND c.IsCurrent = 1
LEFT JOIN dbo.DimExperienceLevel e ON j.FormattedExperienceLevel = e.FormattedExperienceLevel AND e.IsCurrent = 1;
PRINT 'DimJob loaded.';
GO

-- ==========================================================================
-- Step 2: Load Fact Tables
-- ==========================================================================

-- Load FactJobPosting
PRINT 'Loading FactJobPosting...';
INSERT INTO dbo.FactJobPosting (
    JobSK, CompanySK, LocationSK, ExperienceLevelSK, CompensationDetailsSK,
    ListedDateSK, ExpiryDateSK, OriginalListedDateSK,
    Views, Applies, MaxSalary, MinSalary, MedSalary, NormalizedSalary,
    job_df_MaxSalary, job_df_MinSalary, job_df_MedSalary, 
    job_df_PayPeriod, job_df_Currency, job_df_CompensationType
)
SELECT
    j.JobSK,
    c.CompanySK,
    l.LocationSK,
    e.ExperienceLevelSK,
    cd.CompensationDetailsSK,
    -- Make sure date keys exist in DimDate
    d1.DateSK AS ListedDateSK,
    d2.DateSK AS ExpiryDateSK,
    d3.DateSK AS OriginalListedDateSK,
    ISNULL(f.Views,-1) AS Views,
    ISNULL(f.Applies,-1) AS Applies,
    ISNULL(f.MaxSalary,-1) AS MaxSalary,
    ISNULL(f.MinSalary,-1) AS MinSalary,
    ISNULL(f.MedSalary,-1) AS MedSalary,
    ISNULL(f.NormalizedSalary,-1) AS NormalizedSalary,
    ISNULL(f.job_df_MaxSalary,-1) AS job_df_MaxSalary,
    ISNULL(f.job_df_MinSalary,-1) AS job_df_MinSalary,
    ISNULL(f.job_df_MedSalary,-1) AS job_df_MedSalary,
    ISNULL(f.job_df_PayPeriod,'N/A') AS job_df_PayPeriod,
    ISNULL(f.job_df_Currency,'N/A') AS job_df_Currency,
    ISNULL(f.job_df_CompensationType,'N/A') AS job_df_CompensationType
FROM JobDWStage.dbo.Stg_FactJobPosting f
INNER JOIN dbo.DimJob j ON f.JobID = j.JobID
INNER JOIN dbo.DimCompany c ON c.CompanyID = f.CompanyID AND c.IsCurrent = 1
LEFT JOIN dbo.DimLocation l ON l.LocationString = f.Location AND l.IsCurrent = 1
LEFT JOIN dbo.DimExperienceLevel e ON e.FormattedExperienceLevel = f.FormattedExperienceLevel AND e.IsCurrent = 1
LEFT JOIN dbo.DimCompensationDetails cd ON 
    ISNULL(cd.PayPeriod, 'N/A') = ISNULL(f.job_df_PayPeriod, 'N/A') AND
    ISNULL(cd.Currency, 'N/A') = ISNULL(f.job_df_Currency, 'N/A') AND
    ISNULL(cd.CompensationType, 'N/A') = ISNULL(f.job_df_CompensationType, 'N/A') AND
    cd.IsCurrent = 1

LEFT JOIN dbo.DimDate d1 ON d1.DateValue = CAST(f.ListedTimestamp AS DATE)
LEFT JOIN dbo.DimDate d2 ON d2.DateValue = CAST(f.ExpiryTimestamp AS DATE)
LEFT JOIN dbo.DimDate d3 ON d3.DateValue = CAST(f.OriginalListedTimestamp AS DATE)

WHERE d1.DateSK IS NOT NULL;
PRINT 'FactJobPosting loaded.';
GO

-- Load FactCompanySnapshot
PRINT 'Loading FactCompanySnapshot...';
INSERT INTO dbo.FactCompanySnapshot (
     CompanySK, EmployeeCount, FollowerCount
)
SELECT
    c.CompanySK,
    s.EmployeeCount,
    s.FollowerCount
FROM JobDWStage.dbo.Stg_FactCompanySnapshot s
INNER JOIN dbo.DimCompany c ON s.CompanyID = c.CompanyID AND c.IsCurrent = 1;
PRINT 'FactCompanySnapshot loaded.';
GO

-- ==========================================================================
-- Step 3: Load Bridge Tables
-- ==========================================================================

-- Load BridgeJobSkill
PRINT 'Loading BridgeJobSkill...';
INSERT INTO dbo.BridgeJobSkill (
    JobSK, SkillSK
)
SELECT DISTINCT
    j.JobSK,
    s.SkillSK
FROM JobDWStage.dbo.Stg_BridgeJobSkill b
INNER JOIN dbo.DimJob j ON b.JobID = j.JobID
INNER JOIN dbo.DimSkill s ON b.SkillAbr = s.SkillAbr AND s.IsCurrent = 1;
PRINT 'BridgeJobSkill loaded.';
GO

-- Load BridgeJobIndustry
PRINT 'Loading BridgeJobIndustry...';
INSERT INTO dbo.BridgeJobIndustry (
    JobSK, IndustrySK
)
SELECT DISTINCT 
    j.JobSK,
    i.IndustrySK
FROM JobDWStage.dbo.Stg_BridgeJobIndustry b
INNER JOIN dbo.DimJob j ON b.JobID = j.JobID
INNER JOIN dbo.DimIndustry i ON b.IndustryID = i.IndustryID AND i.IsCurrent = 1;
PRINT 'BridgeJobIndustry loaded.';
GO

-- Load BridgeJobBenefit
PRINT 'Loading BridgeJobBenefit...';
INSERT INTO dbo.BridgeJobBenefit (
    JobSK, BenefitTypeSK, IsInferredBenefit
)
SELECT DISTINCT 
    j.JobSK,
    bt.BenefitTypeSK,
    b.IsInferredBenefit
FROM JobDWStage.dbo.Stg_BridgeJobBenefit b
INNER JOIN dbo.DimJob j ON b.JobID = j.JobID
INNER JOIN dbo.DimBenefitType bt ON b.BenefitType = bt.BenefitName AND bt.IsCurrent = 1;
PRINT 'BridgeJobBenefit loaded.';
GO


-- Load BridgeCompanySpeciality 
PRINT 'Loading BridgeCompanySpeciality...';
;WITH CompanySpecialityCTE AS (
    SELECT
        c.CompanySK,
        s.SpecialitySK,
        ROW_NUMBER() OVER (PARTITION BY c.CompanySK, s.SpecialitySK ORDER BY c.CompanySK) AS RowNum
    FROM JobDWStage.dbo.Stg_BridgeCompanySpeciality b
    INNER JOIN dbo.DimCompany c ON b.CompanyID = c.CompanyID AND c.IsCurrent = 1
    INNER JOIN dbo.DimSpeciality s ON b.SpecialityName = s.SpecialityName AND s.IsCurrent = 1
)
INSERT INTO dbo.BridgeCompanySpeciality (CompanySK, SpecialitySK)
SELECT
    CompanySK,
    SpecialitySK
FROM CompanySpecialityCTE
WHERE RowNum = 1;
PRINT 'BridgeCompanySpeciality loaded.';
GO

PRINT 'Data load complete!';
GO