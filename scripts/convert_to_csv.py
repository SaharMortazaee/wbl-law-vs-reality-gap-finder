
from pathlib import Path
import pandas as pd

# --------------------------------------------------
# 1. Define project folders
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data"
STAGING_DIR = DATA_DIR / "staging"

STAGING_DIR.mkdir(parents=True, exist_ok=True)


# --------------------------------------------------
# 2. Configure datasets and worksheets
# --------------------------------------------------

DATASETS = {
    "wbl_2026": {
        "file": "WBL_2026.xlsx",
        "sheets": {
            "WBL Economy Scores": {
                "header": 3,
                "output": "wbl_economy_scores.csv"
            },
            "Regions and Income Groups": {
                "header": 3,
                "output": "regions_and_income_groups.csv"
            },
            "1. Safety": {
                "header": 2,
                "output": "1_safety.csv"
            },
            "2. Mobility": {
                "header": 2,
                "output": "2_mobility.csv"
            },
            "3. Work": {
                "header": 2,
                "output": "3_work.csv"
            },
            "4. Pay": {
                "header": 2,
                "output": "4_pay.csv"
            },
            "5. Marriage": {
                "header": 2,
                "output": "5_marriage.csv"
            },
            "6. Parenthood": {
                "header": 2,
                "output": "6_parenthood.csv"
            },
            "7. Childcare": {
                "header": 2,
                "output": "7_childcare.csv"
            },
            "8. Entrepreneurship": {
                "header": 2,
                "output": "8_entrepreneurship.csv"
            },
            "9. Assets": {
                "header": 2,
                "output": "9_assets.csv"
            },
            "10. Pension": {
                "header": 2,
                "output": "10_pension.csv"
            }
        }
    },

    "wbl_historical": {
        "file": "WBL_Historical_1971_2024.xlsx",
        "sheets": {
            "WBL Panel 2024": {
                "header": 0,
                "output": "wbl_panel_1971_2024.csv"
            },
            "Mobility": {
                "header": 0,
                "output": "1_mobility.csv"
            },
            "Workplace": {
                "header": 0,
                "output": "2_workplace.csv"
            },
            "Pay": {
                "header": 0,
                "output": "3_pay.csv"
            },
            "Marriage": {
                "header": 0,
                "output": "4_marriage.csv"
            },
            "Parenthood": {
                "header": 0,
                "output": "5_parenthood.csv"
            },
            "Entrepreneurship": {
                "header": 0,
                "output": "6_entrepreneurship.csv"
            },
            "Assets": {
                "header": 0,
                "output": "7_assets.csv"
            },
            "Pension": {
                "header": 0,
                "output": "8_pension.csv"
            }
        }
    }
}


# --------------------------------------------------
# 3. Convert Excel worksheets into CSV files
# --------------------------------------------------

total_files = 0

for dataset_name, config in DATASETS.items():

    excel_path = DATA_DIR / config["file"]
    output_dir = STAGING_DIR / dataset_name
    output_dir.mkdir(parents=True, exist_ok=True)

    if not excel_path.exists():
        raise FileNotFoundError(
            f"Source Excel file not found: {excel_path}"
        )

    print(f"\n{'=' * 60}")
    print(f"Processing dataset: {dataset_name}")
    print(f"{'=' * 60}")

    with pd.ExcelFile(excel_path) as workbook:

        # First, check that all expected sheets exist
        missing_sheets = [
            sheet for sheet in config["sheets"]
            if sheet not in workbook.sheet_names
        ]

        if missing_sheets:
            raise ValueError(
                f"Missing worksheets: {missing_sheets}"
            )

        for sheet_name, sheet_config in config["sheets"].items():

            df = pd.read_excel(
                workbook,
                sheet_name=sheet_name,
                header=sheet_config["header"]
            )

            csv_path = output_dir / sheet_config["output"]

            # Preserve all records and export to CSV
            df.to_csv(
                csv_path,
                index=False,
                encoding="utf-8-sig"
            )

            # Verify the exported file
            csv_header = pd.read_csv(csv_path, nrows=0)

            if len(csv_header.columns) != len(df.columns):
                raise ValueError(
                    f"Column count mismatch: {sheet_name}"
                )

            print(
                f"{sheet_name} -> {csv_path.name} | "
                f"{df.shape[0]} rows | "
                f"{df.shape[1]} columns"
            )

            total_files += 1


# --------------------------------------------------
# 4. Print completion summary
# --------------------------------------------------

print(f"\n{'=' * 60}")
print("CSV conversion completed successfully!")
print(f"Total CSV files exported: {total_files}")
print(f"Output folder: {STAGING_DIR}")

