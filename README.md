# LinkedIn Jobs Data Warehouse

## Overview
This data warehouse stores and organizes LinkedIn job posting data to enable analytics and business intelligence operations. The warehouse follows a snowflake schema design with SCD Type 2 implementation for historical tracking of changes.

## Schema Design
The data warehouse uses a snowflake schema with the following components:
- A central fact table for job postings
- Multiple dimension tables for entities like companies, locations, skills, etc.
- Bridge tables to handle many-to-many relationships
- SCD Type 2 implementation for historical tracking

## Dimension Tables

### DimDate
Time dimension that supports all date-based analysis.

### DimCompany (SCD Type 2)
Tracks companies posting jobs, including their attributes like size, location, and employee count over time.

### DimLocation (SCD Type 2)
Stores location information for jobs with normalized city, state, country data.

### DimSkill (SCD Type 2)
Contains skills required for jobs, allowing for skill demand analysis.

### DimIndustry (SCD Type 2)
Tracks industries for both jobs and companies.

### DimExperienceLevel (SCD Type 2)
Stores job experience level classifications.

### DimBenefitType (SCD Type 2)
Contains job benefit types.

### DimSpeciality (SCD Type 2)
Stores company specialities.

### DimCompensationDetails (SCD Type 2)
Stores unique combinations of pay period, currency, and compensation type.

### DimJob
Stores job posting details like title, description, work type, etc.

## Fact Table

### FactJobPosting
Central fact table that links to dimensions and contains measures like:
- Views
- Applies
- Salary information (min, max, median)
- Normalized salary

## Bridge Tables

Bridge tables handle many-to-many relationships:
- BridgeJobSkill: Links jobs to required skills
- BridgeJobIndustry: Links jobs to industries
- BridgeJobBenefit: Links jobs to offered benefits
- BridgeCompanyIndustry: Links companies to industries
- BridgeCompanySpeciality: Links companies to specialities

## Business Requirements Support

### Job Market Trends Analysis
- Track demand for skills across time periods
- Analyze remote work trends
- Examine geographic distribution of job types
- Analyze experience level distribution

### Salary and Compensation Insights
- Compare salary ranges across locations and industries
- Analyze salary trends for different skills
- Track benefits offered across different sectors

### Company Hiring Patterns
- Identify top hiring companies by sector
- Analyze skills demanded by company size
- Examine geographic distribution of company hiring

### Skill Demand and Supply
- Track skill demand across industries
- Identify emerging skills in recent job postings

## ETL Process

The ETL process follows these steps:
1. Populate DimDate with a date range covering all job postings
2. Load dimension tables with SCD Type 2 logic:
   - For new records: Insert with ValidFrom = load_time, ValidTo = high_date, IsCurrent = TRUE
   - For changed records: Close existing record and insert new version
3. Load DimJob table
4. Load FactJobPosting with resolved dimension keys
5. Load bridge tables with appropriate relationships

## Query Examples

### Top in-demand skills in IT industry (US)
```sql
SELECT 
    s.SkillName, 
    COUNT(*) as demand_count
FROM BridgeJobSkill bjs
JOIN DimSkill s ON bjs.SkillSK = s.SkillSK AND s.IsCurrent = TRUE
JOIN DimJob j ON bjs.JobSK = j.JobSK
JOIN FactJobPosting f ON j.JobSK = f.JobSK
JOIN BridgeJobIndustry bji ON j.JobSK = bji.JobSK
JOIN DimIndustry i ON bji.IndustrySK = i.IndustrySK AND i.IsCurrent = TRUE
JOIN DimLocation l ON f.LocationSK = l.LocationSK AND l.IsCurrent = TRUE
JOIN DimDate d ON f.ListedDateSK = d.DateSK
WHERE 
    i.IndustryName = 'Information Technology'
    AND l.Country = 'United States'
    AND d.Year = YEAR(CURRENT_DATE()) - 1
GROUP BY s.SkillName
ORDER BY demand_count DESC
LIMIT 10;
```

### Remote job trends
```sql
SELECT 
    d.Year,
    d.Month,
    COUNT(CASE WHEN j.RemoteAllowed = TRUE THEN 1 END) as remote_jobs,
    COUNT(*) as total_jobs,
    (COUNT(CASE WHEN j.RemoteAllowed = TRUE THEN 1 END) * 100.0 / COUNT(*)) as remote_percentage
FROM FactJobPosting f
JOIN DimJob j ON f.JobSK = j.JobSK
JOIN DimDate d ON f.ListedDateSK = d.DateSK
GROUP BY d.Year, d.Month
ORDER BY d.Year, d.Month;
```

## Indexing Strategy

The schema includes indexes on:
- Primary keys for all tables
- Foreign keys in fact and bridge tables
- Common filtering columns
- SCD Type 2 specific indexes (current version lookups)

## Maintenance Considerations

- Regular updates to dimension tables using SCD Type 2 logic
- Partitioning of the fact table by date for performance
- Creation of materialized views for common queries
- Regular statistics updates for query optimization 