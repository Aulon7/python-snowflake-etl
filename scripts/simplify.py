"""
Clean CSV data for Snowflake upload.

This script reads a ZIP file containing a CSV, removes rows with issues, 
and saves a clean CSV ready for Snowflake.

Usage:
    python scripts/simplify.py

The script removes rows where the Description column contains commas
(which can cause CSV parsing issues).
"""

from pathlib import Path
import pandas as pd
import numpy as np
from zipfile import ZipFile

# File paths
PROJECT_ROOT = Path(__file__).resolve().parent.parent
INPUT_ZIP = PROJECT_ROOT / "data" / "raw" / "archive.zip"
OUTPUT_CSV = PROJECT_ROOT / "data" / "processed" / "upload.csv"
CSV_IN_ZIP = "data.csv"

# Define column data types to prevent type inference issues
dtypes = {
    "InvoiceNo": str,
    "StockCode": str,
    "Description": str,
    "Quantity": np.int32,
    "InvoiceDate": str,
    "UnitPrice": np.float64,
    "CustomerID": str,
    "Country": str
}

print(f"Looking for: {INPUT_ZIP}")

if not INPUT_ZIP.exists():
    print(f"ERROR: Archive not found: {INPUT_ZIP}")
    exit(1)

# Extract and read CSV from ZIP
print("Extracting CSV from ZIP...")
with ZipFile(INPUT_ZIP) as archive:
    with archive.open(CSV_IN_ZIP, "r") as stream:
        df = pd.read_csv(stream, encoding_errors='replace', dtype=dtypes)

print(f"Original rows: {len(df):,}")

# Remove rows with commas in Description (causes CSV parsing issues in Snowflake)
drop_rows = df["Description"].astype(str).str.contains(",", na=False)
print(f"Rows to drop: {drop_rows.sum()}")

df = df[~drop_rows]

print(f"Rows after cleaning: {len(df):,}")

# Save cleaned CSV
OUTPUT_CSV.parent.mkdir(parents=True, exist_ok=True)
df.to_csv(OUTPUT_CSV, index=False)

print(f"✓ Saved to: {OUTPUT_CSV}")