
from pathlib import Path
from azure.identity import InteractiveBrowserCredential
from azure.storage.blob import BlobServiceClient

# 1. Project folders
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data"
STAGING_DIR = DATA_DIR / "staging"

# 2. Azure configuration
STORAGE_ACCOUNT = "stwomensrightsgap"
CONTAINER_NAME = "wbl-data"

# 3. Original Excel files
RAW_FILES = {
    "WBL_2026.xlsx": "raw/wbl_2026/WBL_2026.xlsx",
    "WBL_Historical_1971_2024.xlsx":
        "raw/wbl_historical/WBL_Historical_1971_2024.xlsx",
}

# 4. Connect to Azure
credential = InteractiveBrowserCredential()

blob_service = BlobServiceClient(
    account_url=f"https://{STORAGE_ACCOUNT}.blob.core.windows.net",
    credential=credential,
)

# 5. Upload helper function
def upload_file(local_path, blob_name):
    if not local_path.is_file():
        raise FileNotFoundError(f"Missing file: {local_path}")

    blob_client = blob_service.get_blob_client(
        container=CONTAINER_NAME,
        blob=blob_name,
    )

    with local_path.open("rb") as file:
        blob_client.upload_blob(file, overwrite=True)

    print(f"Uploaded: {blob_name}")


# 6. Upload the original Excel files
for filename, blob_name in RAW_FILES.items():
    upload_file(DATA_DIR / filename, blob_name)

# 7. Upload the converted CSV files
csv_files = sorted(STAGING_DIR.rglob("*.csv"))

if len(csv_files) != 21:
    raise ValueError(
        f"Expected 21 CSV files, found {len(csv_files)}. "
        "Check your staging folder before uploading."
    )

for csv_path in csv_files:
    relative_path = csv_path.relative_to(STAGING_DIR)
    blob_name = f"staging/{relative_path.as_posix()}"

    upload_file(csv_path, blob_name)

print("\nUpload completed successfully!")
print(f"Original Excel files: {len(RAW_FILES)}")
print(f"Staging CSV files: {len(csv_files)}")
