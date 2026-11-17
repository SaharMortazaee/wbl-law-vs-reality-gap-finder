-- ============================================================
-- WOMEN'S RIGHTS: THE LAW VS. REALITY GAP FINDER
-- RAW DATA INGESTION: ALL 21 WORLD BANK CSV FILES
--
-- Source: Azure Blob Storage
-- Database: WOMENS_RIGHTS_DB
-- Schema: RAW
--
-- H = Header-based loading
-- P = Positional loading
--
-- Existing tables are preserved.
-- Missing tables are created and loaded.
-- ============================================================

USE DATABASE WOMENS_RIGHTS_DB;
USE WAREHOUSE COMPUTE_WH;


-- ============================================================
-- 1. VALIDATION RESULTS TABLE
-- ============================================================

CREATE OR REPLACE TEMP TABLE WBL_INGEST_CHECKS (
    TABLE_NAME VARCHAR,
    LOAD_ACTION VARCHAR,
    ACTUAL_ROWS NUMBER,
    EXPECTED_ROWS NUMBER,
    ACTUAL_COLUMNS NUMBER,
    EXPECTED_COLUMNS NUMBER
);


-- ============================================================
-- 2. AUTOMATED INGESTION FOR ALL 21 FILES
-- ============================================================

EXECUTE IMMEDIATE $$
DECLARE
    v_file_path VARCHAR;
    v_table_name VARCHAR;
    v_expected_rows NUMBER;
    v_expected_columns NUMBER;
    v_load_method VARCHAR;
    v_file_format VARCHAR;
    v_exists NUMBER;
    v_load_action VARCHAR;

    v_create_sql VARCHAR;
    v_copy_sql VARCHAR;
    v_check_sql VARCHAR;

    file_cursor CURSOR FOR
        SELECT
            COLUMN1 AS FILE_PATH,
            COLUMN2 AS TABLE_NAME,
            COLUMN3 AS EXPECTED_ROWS,
            COLUMN4 AS EXPECTED_COLUMNS,
            COLUMN5 AS LOAD_METHOD

        FROM VALUES

        -- ----------------------------------------------------
        -- WBL 2026: MAIN DATA AND REGIONAL SUMMARY
        -- ----------------------------------------------------

        ('wbl_2026/wbl_economy_scores.csv',
         'WBL_ECONOMY_SCORES', 570, 39, 'H'),

        ('wbl_2026/regions_and_income_groups.csv',
         'WBL_2026_REGIONS_INCOME', 17, 36, 'H'),

        -- ----------------------------------------------------
        -- WBL 2026: TEN RIGHTS CATEGORIES
        -- ----------------------------------------------------

        ('wbl_2026/1_safety.csv',
         'WBL_2026_SAFETY', 190, 80, 'H'),

        ('wbl_2026/2_mobility.csv',
         'WBL_2026_MOBILITY', 190, 41, 'H'),

        ('wbl_2026/3_work.csv',
         'WBL_2026_WORK', 190, 45, 'H'),

        ('wbl_2026/4_pay.csv',
         'WBL_2026_PAY', 190, 60, 'H'),

        ('wbl_2026/5_marriage.csv',
         'WBL_2026_MARRIAGE', 190, 38, 'P'),

        ('wbl_2026/6_parenthood.csv',
         'WBL_2026_PARENTHOOD', 190, 35, 'P'),

        ('wbl_2026/7_childcare.csv',
         'WBL_2026_CHILDCARE', 190, 58, 'P'),

        ('wbl_2026/8_entrepreneurship.csv',
         'WBL_2026_ENTREPRENEURSHIP', 190, 53, 'P'),

        ('wbl_2026/9_assets.csv',
         'WBL_2026_ASSETS', 190, 45, 'P'),

        ('wbl_2026/10_pension.csv',
         'WBL_2026_PENSION', 190, 49, 'P'),

        -- ----------------------------------------------------
        -- WBL HISTORICAL: MAIN PANEL (1971-2024)
        -- ----------------------------------------------------

        ('wbl_historical/wbl_panel_1971_2024.csv',
         'WBL_HISTORICAL_PANEL', 10260, 55, 'H'),

        -- ----------------------------------------------------
        -- WBL HISTORICAL: EIGHT RIGHTS CATEGORIES
        -- ----------------------------------------------------

        ('wbl_historical/1_mobility.csv',
         'WBL_HIST_MOBILITY', 10260, 19, 'P'),

        ('wbl_historical/2_workplace.csv',
         'WBL_HIST_WORKPLACE', 10260, 20, 'P'),

        ('wbl_historical/3_pay.csv',
         'WBL_HIST_PAY', 10260, 19, 'P'),

        ('wbl_historical/4_marriage.csv',
         'WBL_HIST_MARRIAGE', 10260, 22, 'P'),

        ('wbl_historical/5_parenthood.csv',
         'WBL_HIST_PARENTHOOD', 10260, 27, 'P'),

        ('wbl_historical/6_entrepreneurship.csv',
         'WBL_HIST_ENTREPRENEURSHIP', 10260, 19, 'P'),

        ('wbl_historical/7_assets.csv',
         'WBL_HIST_ASSETS', 10260, 22, 'P'),

        ('wbl_historical/8_pension.csv',
         'WBL_HIST_PENSION', 10260, 19, 'P');


BEGIN

    FOR rec IN file_cursor DO

        -- ----------------------------------------------------
        -- A. Get file information
        -- ----------------------------------------------------

        v_file_path := rec.FILE_PATH;
        v_table_name := rec.TABLE_NAME;
        v_expected_rows := rec.EXPECTED_ROWS;
        v_expected_columns := rec.EXPECTED_COLUMNS;
        v_load_method := rec.LOAD_METHOD;

        -- Select the correct CSV format

        IF (v_load_method = 'H') THEN
            v_file_format :=
                'WOMENS_RIGHTS_DB.RAW.WBL_CSV_FORMAT';
        ELSE
            v_file_format :=
                'WOMENS_RIGHTS_DB.RAW.WBL_CSV_POSITIONAL_TEST';
        END IF;


        -- ----------------------------------------------------
        -- B. Check whether the RAW table already exists
        -- ----------------------------------------------------

        SELECT COUNT(*)
        INTO :v_exists
        FROM WOMENS_RIGHTS_DB.INFORMATION_SCHEMA.TABLES
        WHERE TABLE_SCHEMA = 'RAW'
          AND TABLE_NAME = :v_table_name
          AND TABLE_TYPE = 'BASE TABLE';


        -- ----------------------------------------------------
        -- C. Create and load only missing tables
        -- ----------------------------------------------------

        IF (v_exists = 0) THEN

            -- Create all columns as VARCHAR.
            -- H preserves original CSV column names.
            -- P uses positional names such as C1, C2, C3.

            v_create_sql :=
                'CREATE TABLE WOMENS_RIGHTS_DB.RAW.'
                || v_table_name
                || ' USING TEMPLATE ('
                || 'SELECT ARRAY_AGG(OBJECT_CONSTRUCT('
                || '''COLUMN_NAME'', COLUMN_NAME, '
                || '''TYPE'', ''VARCHAR'', '
                || '''NULLABLE'', TRUE'
                || ')) WITHIN GROUP (ORDER BY ORDER_ID) '
                || 'FROM TABLE(INFER_SCHEMA('
                || 'LOCATION => '
                || '''@WOMENS_RIGHTS_DB.RAW.WBL_AZURE_STAGE/'
                || v_file_path || ''', '
                || 'FILE_FORMAT => '''
                || v_file_format
                || ''')))';

            EXECUTE IMMEDIATE :v_create_sql;


            -- Load the CSV using the selected method

            v_copy_sql :=
                'COPY INTO WOMENS_RIGHTS_DB.RAW.'
                || v_table_name
                || ' FROM @WOMENS_RIGHTS_DB.RAW.WBL_AZURE_STAGE/'
                || v_file_path
                || ' FILE_FORMAT = (FORMAT_NAME = '''
                || v_file_format || ''')';

            IF (v_load_method = 'H') THEN
                v_copy_sql := v_copy_sql
                    || ' MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE';
            END IF;

            v_copy_sql := v_copy_sql
                || ' ON_ERROR = ABORT_STATEMENT';

            EXECUTE IMMEDIATE :v_copy_sql;

            v_load_action := 'CREATED_AND_LOADED';

        ELSE

            -- Do not reload previously created tables.

            v_load_action := 'EXISTING';

        END IF;


        -- ----------------------------------------------------
        -- D. Validate the table
        -- ----------------------------------------------------

        v_check_sql :=
            'INSERT INTO WBL_INGEST_CHECKS '
            || 'SELECT '''
            || v_table_name || ''', '
            || '''' || v_load_action || ''', '
            || 'COUNT(*), '
            || v_expected_rows || ', '
            || '(SELECT COUNT(*) '
            || 'FROM WOMENS_RIGHTS_DB.INFORMATION_SCHEMA.COLUMNS '
            || 'WHERE TABLE_SCHEMA = ''RAW'' '
            || 'AND TABLE_NAME = '''
            || v_table_name || '''), '
            || v_expected_columns
            || ' FROM WOMENS_RIGHTS_DB.RAW.'
            || v_table_name;

        EXECUTE IMMEDIATE :v_check_sql;

    END FOR;

    RETURN 'All 21 files processed. Review validation results.';

END;
$$;


-- ============================================================
-- 3. VALIDATE EACH TABLE
-- ============================================================

SELECT
    TABLE_NAME,
    LOAD_ACTION,
    ACTUAL_ROWS,
    EXPECTED_ROWS,
    ACTUAL_COLUMNS,
    EXPECTED_COLUMNS,

    CASE
        WHEN ACTUAL_ROWS = EXPECTED_ROWS
         AND ACTUAL_COLUMNS = EXPECTED_COLUMNS
        THEN 'PASS'
        ELSE 'CHECK'
    END AS STATUS

FROM WBL_INGEST_CHECKS
ORDER BY TABLE_NAME;


-- ============================================================
-- 4. OVERALL VALIDATION SUMMARY
-- ============================================================

SELECT
    COUNT(*) AS TOTAL_TABLES,

    COUNT_IF(
        ACTUAL_ROWS = EXPECTED_ROWS
        AND ACTUAL_COLUMNS = EXPECTED_COLUMNS
    ) AS TABLES_PASSED,

    COUNT_IF(
        ACTUAL_ROWS <> EXPECTED_ROWS
        OR ACTUAL_COLUMNS <> EXPECTED_COLUMNS
    ) AS TABLES_TO_CHECK

FROM WBL_INGEST_CHECKS;