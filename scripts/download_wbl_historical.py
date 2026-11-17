
from pathlib import Path
import requests
import pandas as pd
import zipfile

# Identify the project folder
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data"
DATA_DIR.mkdir(parents=True, exist_ok=True)

# World Bank historical dataset URL
URL = (
    "https://wbl.worldbank.org/content/dam/sites/wbl/"
    "documents/2024/WBL2024-1-0-Historical-Panel-Data.xlsx"
)

FILE_PATH = DATA_DIR / "WBL_Historical_1971_2024.xlsx"

# Download dataset
print("Downloading historical WBL dataset...")
response = requests.get(URL, timeout=120)
response.raise_for_status()

FILE_PATH.write_bytes(response.content)

# Validate Excel format
if not zipfile.is_zipfile(FILE_PATH):
    FILE_PATH.unlink()
    raise ValueError("The downloaded file is not a valid Excel workbook.")

# Inspect worksheets
excel_file = pd.ExcelFile(FILE_PATH)

print("Download completed successfully!")
print(f"File size: {FILE_PATH.stat().st_size / 1024 / 1024:.2f} MB")
print("Worksheets found:")

for sheet in excel_file.sheet_names:
    print(f"- {sheet}")
