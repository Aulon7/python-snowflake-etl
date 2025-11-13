# Snowflake ETL Project

E-commerce data pipeline using Python and Snowflake.

## Setup

**1. Install dependencies**
```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

**2. Configure credentials**
```powershell
Copy-Item .env.example .env
notepad .env
```

**3. Test connection**
```powershell
python scripts/connect.py
```

## Usage

**1. Clean data**
```powershell
python scripts/simplify.py
```

**2. Run SQL files in order**
- `sql/staging/01_create_objects.sql` - Create warehouse, database, schema, tables
- `sql/staging/02_copy_stage_to_table.sql` - Load CSV data
- `sql/transforms/04_split_tables.sql` - Split into INVOICES and ITEMS tables
- `sql/utilities/07_analysis_queries.sql` - Run analytics

**Optional:**
- `sql/transforms/05_task_import.sql` - Automated import
- `sql/transforms/06_task_runner.sql` - Automated transforms
- `sql/staging/03_create_s3_stage.sql` - S3 integration
- `sql/utilities/08_s3_snowpipe.sql` - S3 auto-ingest

## ETL Flow

![ETL Flow Diagram](flow-chart-snowflake.png)

*Data pipeline: Raw CSV → Python cleaning → Snowflake staging → Normalized tables → Analytics*

## Setup

## Database

**E_DB.ECOMMERCE**
- `DATA` - Raw table
- `INVOICES` - Customer transactions
- `ITEMS` - Product line items
