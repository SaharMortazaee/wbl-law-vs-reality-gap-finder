
from pathlib import Path
import pandas as pd

# Locate our project data folder
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data"

DATASETS = {
    "WBL 2026": "WBL_2026.xlsx",
    "WBL Historical": "WBL_Historical_1971_2024.xlsx"
}

# Inspect every worksheet in both workbooks
for dataset_name, filename in DATASETS.items():

    file_path = DATA_DIR / filename
    excel_file = pd.ExcelFile(file_path)

    print(f"\n{'=' * 65}")
    print(f"DATASET: {dataset_name}")
    print(f"NUMBER OF SHEETS: {len(excel_file.sheet_names)}")

    for sheet_name in excel_file.sheet_names:

        # Read without assuming which row is the header
        df = pd.read_excel(
            excel_file,
            sheet_name=sheet_name,
            header=None
        )

        print(f"\n{'-' * 55}")
        print(f"SHEET: {sheet_name}")
        print(f"ROWS: {df.shape[0]}")
        print(f"COLUMNS: {df.shape[1]}")

        # Preview the first 6 rows and 6 columns
        print("\nFIRST 6 ROWS AND 6 COLUMNS:")
        print(
            df.iloc[:6, :6].to_string(
                index=False,
                header=False
            )
        )

print("\nInspection completed!")
