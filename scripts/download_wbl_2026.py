
from pathlib import Path
import requests
import zipfile
import pandas as pd

# 1. Find the project folder automatically
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# 2. Create the data folder if it doesn't exist
DATA_DIR = PROJECT_ROOT / "data"
DATA_DIR.mkdir(parents=True, exist_ok=True)

# 3. Define the official World Bank dataset URL
URL = (
    "https://wbl.worldbank.org/content/dam/sites/wbl/"
    "documents/2026/WBL26_FINAL_ALL.xlsx"
)

# 4. Choose where to save the Excel file
FILE_PATH = DATA_DIR / "WBL_2026.xlsx"

# 5. Download the dataset
print("Downloading WBL 2026 dataset...")

response = requests.get(URL, timeout=120)
response.raise_for_status()

# 6. Save the downloaded file
FILE_PATH.write_bytes(response.content)

# 7. Check the downloaded Excel file
if not zipfile.is_zipfile(FILE_PATH):
    FILE_PATH.unlink()
    raise ValueError("The downloaded file is not a valid Excel workbook.")

print("Download completed successfully!")
print(f"File saved to: {FILE_PATH}")
print(f"File size: {FILE_PATH.stat().st_size / 1024 / 1024:.2f} MB")

# Open the downloaded workbook
excel_file = pd.ExcelFile(FILE_PATH)

# Display its worksheet names
print("\nWorksheets found:")
for sheet in excel_file.sheet_names:
    print(f"- {sheet}")

