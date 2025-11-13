-- Set context
USE WAREHOUSE FIRST_WAREHOUSE;
USE DATABASE E_DB;
USE SCHEMA ECOMMERCE;

-- AWS IAM policy template:
-- {
--     "Version": "2012-10-17",
--     "Statement": [
--         {
--             "Effect": "Allow",
--             "Action": [
--               "s3:GetObject",
--               "s3:GetObjectVersion"
--             ],
--             "Resource": "arn:aws:s3:::my-storage/staging/*"
--         },
--         {
--             "Effect": "Allow",
--             "Action": [
--                 "s3:ListBucket"
--             ],
--             "Resource": "arn:aws:s3:::my-storage"
--         }
--     ]
-- }

-- AWS IAM role trust relationship policy template:
-- {
--   "Version": "2012-10-17",
--   "Statement": [
--     {
--       "Effect": "Allow",
--       "Principal": {
--         "AWS": "<STORAGE_AWS_IAM_USER_ARN>"
--       },
--       "Action": "sts:AssumeRole",
--       "Condition": {
--         "StringEquals": {
--           "sts:ExternalId": "<STORAGE_AWS_EXTERNAL_ID>"
--         }
--       }
--     }
--   ]
-- }

-- Create storage integration for S3 access
CREATE OR REPLACE STORAGE INTEGRATION S3_STORAGE_INTEGRATION
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::123456789012:role/snowflake_role'
  STORAGE_ALLOWED_LOCATIONS = ('s3://my-snowflake-store/staging/');

-- Get IAM user ARN and external ID for AWS trust policy
DESC INTEGRATION S3_STORAGE_INTEGRATION;

-- Create external stage pointing to S3 bucket
CREATE OR REPLACE STAGE S3STAGE
  URL = 's3://my-snowflake-store/staging/'
  FILE_FORMAT = ECOMMERCECSVFORMAT
  STORAGE_INTEGRATION = S3_STORAGE_INTEGRATION;

-- Create target table for S3 data
CREATE OR REPLACE TABLE S3TABLE (
    INVOICENO VARCHAR(38),
    STOCKCODE VARCHAR(38),
    DESCRIPTION VARCHAR(60),
    QUANTITY NUMBER(38, 0),
    INVOICEDATE TIMESTAMP,
    UNITPRICE NUMBER(38, 2),
    CUSTOMERID VARCHAR(10),
    COUNTRY VARCHAR(20)
);

-- List files in S3 stage
LIST @S3STAGE;

-- Preview data from S3 stage
SELECT
    t.$1 AS INVOICENO,
    t.$2 AS STOCKCODE,
    t.$3 AS DESCRIPTION
FROM @S3STAGE (FILE_FORMAT => ECOMMERCECSVFORMAT) t
LIMIT 10;

-- Load data from S3 into table
COPY INTO S3TABLE
  FROM @S3STAGE;

-- Clean up staged files
REMOVE @S3STAGE;

-- Verify table was created
SHOW TABLES LIKE 'S3TABLE';
