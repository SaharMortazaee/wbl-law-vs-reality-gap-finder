
from pathlib import Path
import csv

# Project folders
PROJECT_ROOT = Path(__file__).resolve().parent.parent
STAGING_DIR = PROJECT_ROOT / "data" / "staging"
METADATA_DIR = PROJECT_ROOT / "data" / "metadata"

METADATA_DIR.mkdir(parents=True, exist_ok=True)

# Tables loaded using positional column names
POSITIONAL_TABLES = {
    "WBL_2026_MARRIAGE": "wbl_2026/5_marriage.csv",
    "WBL_2026_PARENTHOOD": "wbl_2026/6_parenthood.csv",
    "WBL_2026_CHILDCARE": "wbl_2026/7_childcare.csv",
    "WBL_2026_ENTREPRENEURSHIP": "wbl_2026/8_entrepreneurship.csv",
    "WBL_2026_ASSETS": "wbl_2026/9_assets.csv",
    "WBL_2026_PENSION": "wbl_2026/10_pension.csv",

    "WBL_HIST_MOBILITY": "wbl_historical/1_mobility.csv",
    "WBL_HIST_WORKPLACE": "wbl_historical/2_workplace.csv",
    "WBL_HIST_PAY": "wbl_historical/3_pay.csv",
    "WBL_HIST_MARRIAGE": "wbl_historical/4_marriage.csv",
    "WBL_HIST_PARENTHOOD": "wbl_historical/5_parenthood.csv",
    "WBL_HIST_ENTREPRENEURSHIP": "wbl_historical/6_entrepreneurship.csv",
    "WBL_HIST_ASSETS": "wbl_historical/7_assets.csv",
    "WBL_HIST_PENSION": "wbl_historical/8_pension.csv",
}

mapping_rows = []

for table_name, relative_path in POSITIONAL_TABLES.items():

    csv_path = STAGING_DIR / relative_path

    if not csv_path.is_file():
        raise FileNotFoundError(f"Missing CSV: {csv_path}")

    # Read only the original column headers
    with csv_path.open(
        "r", encoding="utf-8-sig", newline=""
    ) as file:
        reader = csv.reader(file)
        headers = next(reader)

    # Map each column position to its original header
    for position, original_header in enumerate(headers, start=1):
        mapping_rows.append({
            "table_name": table_name,
            "source_file": relative_path,
            "column_position": position,
            "snowflake_column": f"C{position}",
            "original_header": original_header,
        })

    print(f"{table_name}: {len(headers)} columns mapped")

# Save mapping as a separate metadata file
output_path = METADATA_DIR / "wbl_column_mapping.csv"

with output_path.open(
    "w", encoding="utf-8-sig", newline=""
) as file:

    writer = csv.DictWriter(
        file,
        fieldnames=[
            "table_name",
            "source_file",
            "column_position",
            "snowflake_column",
            "original_header",
        ],
    )

    writer.writeheader()
    writer.writerows(mapping_rows)

print("\nColumn mapping completed!")
print(f"Tables mapped: {len(POSITIONAL_TABLES)}")
print(f"Total columns mapped: {len(mapping_rows)}")
print(f"Mapping file: {output_path}")
