# Women's Rights: The Law vs. Reality Gap Finder

## Project Overview

This project uses the World Bank's **Women, Business and the Law (WBL) 2026** dataset to analyze differences between women's legal rights and perceived enforcement across 190 economies and 10 rights categories.

The repository contains the code for data ingestion, transformation, quality testing, and analytical modeling. The prepared datasets are used to create an interactive Power BI dashboard.

## Technology Stack

- **Python:** Data downloading, inspection, and preparation.
- **Azure Blob Storage:** Cloud storage for source datasets.
- **Snowflake:** Data warehouse for storing and processing data.
- **dbt Core:** Data transformation, analytical modeling, and testing.
- **Power BI:** Data visualization and analysis.

## Python Requirements

This project was developed using Python 3.10.11.

The required Python packages and their versions are listed in `requirements.txt`.

To install them, run the following command from the project's root directory:

`python -m pip install -r requirements.txt`

Using a virtual environment is recommended to keep project dependencies separate.

Azure, Snowflake, and Power BI require additional configuration and appropriate access.

## Repository Structure

| Directory / File | Description |
|---|---|
| `data/` | Local data files and supporting metadata |
| `scripts/` | Python scripts for downloading, preparing, and uploading data |
| `sql/` | Snowflake setup and RAW data ingestion scripts |
| `wbl_dbt/models/staging/` | Four SQL staging models and their YAML configurations |
| `wbl_dbt/models/analytics/` | Three analytical marts used for reporting |
| `wbl_dbt/tests/` | Custom SQL data quality tests |
| `wbl_dbt/dbt_project.yml` | dbt project configuration |
| `.gitignore` | Git exclusion rules |
| `requirements.txt` | Python packages and versions required for the project |


## Data Pipeline

The project follows this architecture:

**World Bank Excel Files → Python → Azure Blob Storage → Snowflake RAW → dbt Staging → dbt Analytical Marts → Power BI**

## Data Models

### Staging Models

Four staging models prepare the source datasets:

- `stg_wbl_economy_scores.sql`
- `stg_wbl_pay.sql`
- `stg_wbl_childcare.sql`
- `stg_wbl_work.sql`

These models handle data type conversions, column preparation, and missing values.

### Analytical Models

Three analytical marts were developed:

| Model | Description |
|---|---|
| `mart_wbl_2026_economy_category_gaps.sql` | Calculates LF–EP and LF–SF gaps across 190 economies and 10 rights categories |
| `mart_wbl_2026_category_summary.sql` | Calculates category averages, valid comparison counts, and rankings |
| `mart_wbl_2026_indicator_details.sql` | Combines 12 detailed LF and EP indicator pairs across Pay, Childcare, and Work, producing 2,280 records |

### Data-Driven Category Selection

The main gap calculation is:

**LF–EP Gap = LF Score − EP Score**

Average gaps were calculated using available LF–EP comparisons, excluding missing values.

The three categories with the largest average gaps were selected for deeper investigation:

| Rank | Category | Average LF–EP Gap |
|---|---|---:|
| 1 | Pay | 25.53 |
| 2 | Childcare | 21.79 |
| 3 | Work | 18.48 |


## Data Quality Testing

Data quality checks include:

- Missing and duplicate identifier checks.
- Valid score-range and numeric-conversion checks.
- Consistency checks between RAW, staging, and analytical datasets.

**All 74 dbt tests passed in the last confirmed validation run.**

## Running dbt

The project uses Python 3.10, dbt Core, and the Snowflake adapter. A working Snowflake connection and dbt profile are required.

From the `wbl_dbt` directory, run:

1. `dbt debug` — Verify the dbt configuration and Snowflake connection.
2. `dbt build` — Build the models and run their associated tests.
3. `dbt test` — Run data quality tests separately when needed.

The Python ingestion and Snowflake RAW setup steps must be completed before running the dbt models.

Database credentials and other secrets should be configured outside version-controlled source files.

## Power BI Dashboard

The analytical marts support three dashboard pages:

- **Global Overview:** Category rankings, LF–EP comparisons, and data coverage.
- **Comparative Analysis:** Regional and global comparisons, economy-level gaps, and benchmarks.
- **Detailed Indicator Explorer:** Detailed LF and EP indicator analysis for Pay, Childcare, and Work.

## Data Source and Limitations

**Source:** World Bank – Women, Business and the Law 2026.

The Power BI analysis focuses on the 2026 dataset. Historical data was also ingested but is outside the final analytical scope.