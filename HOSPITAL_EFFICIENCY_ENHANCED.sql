-- ============================================================================
-- HOSPITAL EFFICIENCY PROJECT — Enhanced SQL Analysis
-- Schema: HOSPITAL_EFFICIENCY_PROJECT.PUBLIC
-- Tables: PATIENTS, ENCOUNTERS, PROCEDURES, PAYERS, ORGANIZATIONS
-- ============================================================================

-- ============================================================================
-- SECTION 1: DATA QUALITY CHECKS
-- ============================================================================

-- 1.1  Row counts across all five tables
SELECT 'PATIENTS'      AS table_name, COUNT(*) AS row_count FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PATIENTS
UNION ALL
SELECT 'ENCOUNTERS',                  COUNT(*)              FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
UNION ALL
SELECT 'PROCEDURES',                  COUNT(*)              FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PROCEDURES
UNION ALL
SELECT 'PAYERS',                      COUNT(*)              FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PAYERS
UNION ALL
SELECT 'ORGANIZATIONS',               COUNT(*)              FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ORGANIZATIONS
ORDER BY table_name;

-- 1.2  Null-value audit — PATIENTS
SELECT
    COUNT(*)                              AS total_rows,
    SUM(CASE WHEN ID          IS NULL THEN 1 ELSE 0 END) AS null_id,
    SUM(CASE WHEN BIRTHDATE   IS NULL THEN 1 ELSE 0 END) AS null_birthdate,
    SUM(CASE WHEN GENDER      IS NULL THEN 1 ELSE 0 END) AS null_gender,
    SUM(CASE WHEN RACE        IS NULL THEN 1 ELSE 0 END) AS null_race,
    SUM(CASE WHEN ZIP         IS NULL THEN 1 ELSE 0 END) AS null_zip,       -- 142 expected
    SUM(CASE WHEN ADDRESS     IS NULL THEN 1 ELSE 0 END) AS null_address
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PATIENTS;

-- 1.3  Null-value audit — ENCOUNTERS
SELECT
    COUNT(*)                                             AS total_rows,
    SUM(CASE WHEN START_TIME        IS NULL THEN 1 ELSE 0 END) AS null_start,
    SUM(CASE WHEN STOP_TIME         IS NULL THEN 1 ELSE 0 END) AS null_stop,
    SUM(CASE WHEN ENCOUNTERCLASS    IS NULL THEN 1 ELSE 0 END) AS null_class,
    SUM(CASE WHEN PAYER             IS NULL THEN 1 ELSE 0 END) AS null_payer,
    SUM(CASE WHEN REASONCODE        IS NULL THEN 1 ELSE 0 END) AS null_reasoncode,       -- 19 541 expected
    SUM(CASE WHEN REASONDESCRIPTION IS NULL THEN 1 ELSE 0 END) AS null_reasondesc,
    SUM(CASE WHEN TOTAL_CLAIM_COST  IS NULL THEN 1 ELSE 0 END) AS null_total_claim,
    SUM(CASE WHEN PAYER_COVERAGE    IS NULL THEN 1 ELSE 0 END) AS null_coverage
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS;

-- 1.4  Null-value audit — PROCEDURES
SELECT
    COUNT(*)                                                AS total_rows,
    SUM(CASE WHEN REASONCODE        IS NULL THEN 1 ELSE 0 END) AS null_reasoncode,    -- 36 945 expected
    SUM(CASE WHEN REASONDESCRIPTION IS NULL THEN 1 ELSE 0 END) AS null_reasondesc,
    SUM(CASE WHEN BASE_COST         IS NULL THEN 1 ELSE 0 END) AS null_base_cost
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PROCEDURES;

-- 1.5  Duplicate check — ENCOUNTERS
SELECT ID, COUNT(*) AS duplicate_count
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY ID
HAVING COUNT(*) > 1;

-- 1.6  Negative-value check — financial columns
SELECT
    SUM(CASE WHEN BASE_ENCOUNTER_COST < 0 THEN 1 ELSE 0 END) AS neg_base_cost,
    SUM(CASE WHEN TOTAL_CLAIM_COST    < 0 THEN 1 ELSE 0 END) AS neg_claim_cost,
    SUM(CASE WHEN PAYER_COVERAGE      < 0 THEN 1 ELSE 0 END) AS neg_coverage
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS;


-- ============================================================================
-- SECTION 2: EXPLORATORY DATA ANALYSIS — DEMOGRAPHICS
-- ============================================================================

-- 2.1  Age distribution buckets (real group labels, not numeric codes)
SELECT
    CASE
        WHEN DATEDIFF('year', BIRTHDATE, CURRENT_DATE) BETWEEN  0 AND 17 THEN '0–17  (Paediatric)'
        WHEN DATEDIFF('year', BIRTHDATE, CURRENT_DATE) BETWEEN 18 AND 34 THEN '18–34 (Young Adult)'
        WHEN DATEDIFF('year', BIRTHDATE, CURRENT_DATE) BETWEEN 35 AND 49 THEN '35–49 (Adult)'
        WHEN DATEDIFF('year', BIRTHDATE, CURRENT_DATE) BETWEEN 50 AND 64 THEN '50–64 (Middle-Aged)'
        WHEN DATEDIFF('year', BIRTHDATE, CURRENT_DATE) BETWEEN 65 AND 79 THEN '65–79 (Senior)'
        ELSE                                                                     '80+   (Elderly)'
    END AS age_group,
    COUNT(*) AS patient_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_total
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PATIENTS
GROUP BY age_group
ORDER BY MIN(DATEDIFF('year', BIRTHDATE, CURRENT_DATE));

-- 2.2  Gender distribution
SELECT
    CASE WHEN GENDER = 'M' THEN 'Male' ELSE 'Female' END AS gender_label,
    COUNT(*)                                              AS patient_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)   AS pct_of_total
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PATIENTS
GROUP BY GENDER;

-- 2.3  Racial breakdown — actual race labels on all axes
SELECT
    RACE                                                  AS race_label,   -- e.g. "white", "black" — NOT numeric codes
    COUNT(*)                                              AS patient_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)   AS pct_of_total
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PATIENTS
GROUP BY RACE
ORDER BY patient_count DESC;


-- ============================================================================
-- SECTION 3: ENCOUNTER ANALYSIS
-- ============================================================================

-- 3.1  Encounter count by class (real names)
SELECT
    ENCOUNTERCLASS                                        AS encounter_class,  -- ambulatory, wellness, etc.
    COUNT(*)                                              AS total_encounters,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)   AS pct_of_total
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY ENCOUNTERCLASS
ORDER BY total_encounters DESC;

-- 3.2  Encounter trend by year
SELECT
    YEAR(START_TIME)                                    AS encounter_year,
    COUNT(*)                                            AS total_encounters
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY YEAR(START_TIME)
ORDER BY encounter_year;

-- 3.3  Encounter class share by year
SELECT
    YEAR(START_TIME)                                    AS encounter_year,
    ENCOUNTERCLASS                                      AS encounter_class,
    COUNT(*)                                            AS encounters,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY YEAR(START_TIME)),
        2
    )                                                   AS pct_of_year
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY YEAR(START_TIME), ENCOUNTERCLASS
ORDER BY encounter_year, encounters DESC;

-- 3.4  Duration split: over vs under 24 hours
SELECT
    CASE
        WHEN DATEDIFF('hour', START_TIME, STOP_TIME) > 24 THEN 'Over 24 Hours'
        ELSE 'Under 24 Hours'
    END                                                  AS duration_category,
    COUNT(*)                                             AS total_encounters,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)  AS pct_of_total
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY duration_category;

-- 3.5  Average duration (hours) by encounter class
SELECT
    ENCOUNTERCLASS                                       AS encounter_class,
    ROUND(AVG(DATEDIFF('minute', START_TIME, STOP_TIME)) / 60.0, 2) AS avg_duration_hrs,
    ROUND(MIN(DATEDIFF('minute', START_TIME, STOP_TIME)) / 60.0, 2) AS min_duration_hrs,
    ROUND(MAX(DATEDIFF('minute', START_TIME, STOP_TIME)) / 60.0, 2) AS max_duration_hrs
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY ENCOUNTERCLASS
ORDER BY avg_duration_hrs DESC;


-- ============================================================================
-- SECTION 4: COST & COVERAGE ANALYSIS  (single source of truth)
-- ============================================================================

-- 4.1  Overall cost KPIs
SELECT
    ROUND(AVG(TOTAL_CLAIM_COST),   2) AS avg_claim_cost,
    ROUND(MEDIAN(TOTAL_CLAIM_COST),2) AS median_claim_cost,
    ROUND(MAX(TOTAL_CLAIM_COST),   2) AS max_claim_cost,
    ROUND(AVG(BASE_ENCOUNTER_COST),2) AS avg_base_cost,
    ROUND(AVG(PAYER_COVERAGE),     2) AS avg_payer_coverage,
    ROUND(AVG(PAYER_COVERAGE / NULLIF(TOTAL_CLAIM_COST,0)) * 100, 2) AS avg_coverage_rate_pct
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS;

-- 4.2  Coverage rate by payer (canonical numbers — use these everywhere)
--      NOTE: These values are the authoritative source; all slides/dashboards
--      must reference this query to avoid conflicting figures.
SELECT
    py.NAME                                              AS payer_name,
    COUNT(e.ID)                                          AS total_encounters,
    ROUND(AVG(e.TOTAL_CLAIM_COST),         2)            AS avg_claim_cost,
    ROUND(AVG(e.PAYER_COVERAGE),           2)            AS avg_payer_coverage,
    ROUND(
        AVG(e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)) * 100,
        2
    )                                                    AS coverage_rate_pct   -- USE THIS VALUE IN ALL SLIDES
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS e
JOIN HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PAYERS py
    ON e.PAYER = py.ID
GROUP BY py.NAME
ORDER BY coverage_rate_pct DESC;

-- 4.3  Encounters with zero payer coverage
SELECT
    COUNT(*)                                             AS zero_coverage_encounters,
    ROUND(COUNT(*) * 100.0 /
          (SELECT COUNT(*) FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS), 2)
                                                         AS pct_of_total
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
WHERE PAYER_COVERAGE = 0;

-- 4.4  Cost by encounter class
SELECT
    ENCOUNTERCLASS                                       AS encounter_class,
    ROUND(AVG(TOTAL_CLAIM_COST),  2)                     AS avg_claim_cost,
    ROUND(MEDIAN(TOTAL_CLAIM_COST),2)                    AS median_claim_cost,
    COUNT(*)                                             AS encounters
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY ENCOUNTERCLASS
ORDER BY avg_claim_cost DESC;

-- 4.5  High-cost threshold (75th percentile)
SELECT
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY TOTAL_CLAIM_COST) AS p75_claim_cost,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY TOTAL_CLAIM_COST) AS p90_claim_cost,
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY TOTAL_CLAIM_COST) AS p95_claim_cost
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS;


-- ============================================================================
-- SECTION 5: PROCEDURE ANALYSIS  (with real procedure names, not "Procedure A–J")
-- ============================================================================

-- 5.1  Top 10 most-performed procedures — REAL names from DESCRIPTION column
SELECT
    DESCRIPTION                                          AS procedure_name,   -- e.g. "Medication Reconciliation"
    COUNT(*)                                             AS procedure_count,
    ROUND(AVG(BASE_COST), 2)                             AS avg_base_cost,
    ROUND(SUM(BASE_COST), 2)                             AS total_cost
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PROCEDURES
GROUP BY DESCRIPTION
ORDER BY procedure_count DESC
LIMIT 10;

-- 5.2  Top 10 highest average base cost — real names
SELECT
    DESCRIPTION                                          AS procedure_name,
    ROUND(AVG(BASE_COST), 2)                             AS avg_base_cost,
    COUNT(*)                                             AS times_performed,
    ROUND(SUM(BASE_COST), 2)                             AS total_cost
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PROCEDURES
GROUP BY DESCRIPTION
ORDER BY avg_base_cost DESC
LIMIT 10;

-- 5.3  Procedures with highest total spend (useful for budget planning)
SELECT
    DESCRIPTION                                          AS procedure_name,
    ROUND(SUM(BASE_COST),  2)                            AS total_spend,
    COUNT(*)                                             AS volume,
    ROUND(AVG(BASE_COST),  2)                            AS avg_cost
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PROCEDURES
GROUP BY DESCRIPTION
ORDER BY total_spend DESC
LIMIT 15;


-- ============================================================================
-- SECTION 6: PATIENT BEHAVIOUR & READMISSION ANALYSIS
-- ============================================================================

-- 6.1  Unique patients per quarter
SELECT
    YEAR(START_TIME)                                     AS year,
    QUARTER(START_TIME)                                  AS quarter,
    COUNT(DISTINCT PATIENT)                              AS unique_patients
FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
GROUP BY YEAR(START_TIME), QUARTER(START_TIME)
ORDER BY year, quarter;

-- 6.2  30-day readmission rate (overall)
WITH gap AS (
    SELECT
        PATIENT,
        START_TIME,
        LAG(START_TIME) OVER (PARTITION BY PATIENT ORDER BY START_TIME) AS prev_start
    FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
)
SELECT
    COUNT(*)                                             AS readmissions_within_30d,
    ROUND(COUNT(*) * 100.0 /
          (SELECT COUNT(*) FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS), 2)
                                                         AS readmission_rate_pct
FROM gap
WHERE DATEDIFF('day', prev_start, START_TIME) <= 30;

-- 6.3  30-day readmission rate by encounter class (for EDA slide)
WITH gap AS (
    SELECT
        PATIENT,
        ENCOUNTERCLASS,
        START_TIME,
        LAG(START_TIME) OVER (PARTITION BY PATIENT ORDER BY START_TIME) AS prev_start
    FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
)
SELECT
    ENCOUNTERCLASS                                       AS encounter_class,
    COUNT(*)                                             AS readmissions,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    )                                                    AS pct_of_all_readmissions
FROM gap
WHERE DATEDIFF('day', prev_start, START_TIME) <= 30
GROUP BY ENCOUNTERCLASS
ORDER BY readmissions DESC;

-- 6.4  Top 10 patients with most readmissions (for operational triage)
WITH gap AS (
    SELECT
        PATIENT,
        START_TIME,
        LAG(START_TIME) OVER (PARTITION BY PATIENT ORDER BY START_TIME) AS prev_start
    FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS
)
SELECT
    PATIENT                                              AS patient_id,
    COUNT(*)                                             AS readmissions_within_30d
FROM gap
WHERE DATEDIFF('day', prev_start, START_TIME) <= 30
GROUP BY PATIENT
ORDER BY readmissions_within_30d DESC
LIMIT 10;

-- 6.5  Age group vs readmission rate (matches Python EDA Tab 5)
WITH ages AS (
    SELECT
        p.ID,
        DATEDIFF('year', p.BIRTHDATE, CURRENT_DATE) AS age
    FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PATIENTS p
),
gap AS (
    SELECT
        e.PATIENT,
        e.START_TIME,
        LAG(e.START_TIME) OVER (PARTITION BY e.PATIENT ORDER BY e.START_TIME) AS prev_start
    FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS e
),
readmit AS (
    SELECT PATIENT, 1 AS was_readmitted
    FROM gap
    WHERE DATEDIFF('day', prev_start, START_TIME) <= 30
)
SELECT
    CASE
        WHEN a.age BETWEEN  0 AND 18 THEN '0–18'
        WHEN a.age BETWEEN 19 AND 35 THEN '19–35'
        WHEN a.age BETWEEN 36 AND 50 THEN '36–50'
        WHEN a.age BETWEEN 51 AND 65 THEN '51–65'
        WHEN a.age BETWEEN 66 AND 80 THEN '66–80'
        ELSE '81+'
    END                                                  AS age_group,
    COUNT(DISTINCT a.ID)                                 AS patients,
    COUNT(r.was_readmitted)                              AS readmissions,
    ROUND(COUNT(r.was_readmitted) * 100.0 /
          NULLIF(COUNT(DISTINCT a.ID), 0), 2)            AS readmission_rate_pct
FROM ages a
LEFT JOIN readmit r ON a.ID = r.PATIENT
GROUP BY age_group
ORDER BY MIN(a.age);


-- ============================================================================
-- SECTION 7: KPIs — COMPUTED VALUES  (not just definitions)
-- ============================================================================

-- 7.1  Master KPI summary — single query, all values for Slide 22 / Slide 39
SELECT

    -- Length of Stay
    ROUND(AVG(DATEDIFF('minute', e.START_TIME, e.STOP_TIME)) / 60.0, 2)
        AS avg_los_hours,

    -- Readmission rate (approximate via window function)
    ROUND(
        SUM(CASE
            WHEN DATEDIFF('day',
                 LAG(e.START_TIME) OVER (PARTITION BY e.PATIENT ORDER BY e.START_TIME),
                 e.START_TIME) <= 30
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    )                                                    AS readmission_rate_30d_pct,

    -- Average claim cost
    ROUND(AVG(e.TOTAL_CLAIM_COST), 2)                   AS avg_claim_cost_usd,

    -- Median claim cost (more robust central measure)
    ROUND(MEDIAN(e.TOTAL_CLAIM_COST), 2)                AS median_claim_cost_usd,

    -- Overall payer coverage rate
    ROUND(AVG(e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)) * 100, 2)
        AS overall_coverage_rate_pct,

    -- Zero-coverage encounters
    ROUND(SUM(CASE WHEN e.PAYER_COVERAGE = 0 THEN 1.0 ELSE 0 END) * 100 / COUNT(*), 2)
        AS zero_coverage_pct,

    -- Inpatient share
    ROUND(SUM(CASE WHEN e.ENCOUNTERCLASS = 'inpatient' THEN 1.0 ELSE 0 END) * 100 / COUNT(*), 2)
        AS inpatient_pct,

    -- Emergency share
    ROUND(SUM(CASE WHEN e.ENCOUNTERCLASS = 'emergency' THEN 1.0 ELSE 0 END) * 100 / COUNT(*), 2)
        AS emergency_pct

FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS e;


-- ============================================================================
-- SECTION 8: JOINED ANALYTICAL VIEW  (patient + encounter + payer)
-- ============================================================================

-- 8.1  Full analytical join — used as the base for Power BI / Databricks models
CREATE OR REPLACE VIEW HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.VW_PATIENT_ENCOUNTERS AS
SELECT
    p.ID                                                 AS patient_id,
    DATEDIFF('year', p.BIRTHDATE, CURRENT_DATE)          AS age,
    p.GENDER,
    p.RACE,
    p.ETHNICITY,
    p.MARITAL,
    p.ZIP,

    e.ID                                                 AS encounter_id,
    e.START_TIME,
    e.STOP_TIME,
    DATEDIFF('minute', e.START_TIME, e.STOP_TIME) / 60.0 AS duration_hours,
    e.ENCOUNTERCLASS                                     AS encounter_class,
    e.CODE                                               AS encounter_code,
    e.REASONDESCRIPTION                                  AS reason_description,

    e.BASE_ENCOUNTER_COST,
    e.TOTAL_CLAIM_COST,
    e.PAYER_COVERAGE,
    CASE WHEN e.TOTAL_CLAIM_COST > 0
         THEN e.PAYER_COVERAGE / e.TOTAL_CLAIM_COST
         ELSE NULL
    END                                                  AS coverage_ratio,    -- computed, never zero-filled

    py.NAME                                              AS payer_name,

    o.NAME                                               AS organization_name

FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PATIENTS p
INNER JOIN HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ENCOUNTERS e  ON p.ID = e.PATIENT
LEFT  JOIN HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.PAYERS     py ON e.PAYER = py.ID
LEFT  JOIN HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.ORGANIZATIONS o ON e.ORGANIZATION = o.ID;

-- 8.2  Quick preview of the view
SELECT * FROM HOSPITAL_EFFICIENCY_PROJECT.PUBLIC.VW_PATIENT_ENCOUNTERS LIMIT 20;
