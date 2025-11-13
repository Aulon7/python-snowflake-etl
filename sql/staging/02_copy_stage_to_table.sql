-- Login using SnowSQL CLI
snowsql -a CYFNVER-QR96607 -u AULONMORINA -r ACCOUNTADMIN -w FIRST_WAREHOUSE -d E_DB -s ECOMMERCE

-- Set context
USE WAREHOUSE FIRST_WAREHOUSE;
USE DATABASE E_DB;
USE SCHEMA ECOMMERCE;

-- Create internal stage with CSV file format
CREATE STAGE my_upload 
    file_format = ECOMMERCECSVFORMAT;

-- Upload local CSV file to stage
PUT file://C:/dataeng/DataEng/Snowflake/upload.csv @my_upload;

-- Check stage details
DESCRIBE STAGE my_upload;

-- Test data with 2 rows before full load
COPY INTO DATA FROM @my_upload VALIDATION_MODE = 'RETURN_2_ROWS';

-- Load data from stage into table
COPY INTO ECOMMERCE.DATA FROM @my_upload ON_ERROR = CONTINUE;

-- Clean up staged files
REMOVE @my_upload;

-- Verify table exists
SHOW TABLES;
