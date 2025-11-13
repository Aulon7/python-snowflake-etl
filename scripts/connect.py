import os
from dotenv import load_dotenv
from snowflake import connector

# Load credentials from .env file
load_dotenv()

# Connect to Snowflake
print('starting connection')
snowflake_id = os.environ['SNOWFLAKE_ACCOUNT']
ctx = connector.connect(
    user=os.environ['SNOWFLAKE_USER'],
    password=os.environ['SNOWFLAKE_PASSWORD'],
    region=os.environ['SNOWFLAKE_REGION'],
    account=f'{snowflake_id}.snowflakecomputing.com',
    warehouse=os.environ['SNOWFLAKE_WAREHOUSE'],
    database=os.environ['SNOWFLAKE_DATABASE'],
    schema=os.environ['SNOWFLAKE_SCHEMA'],
    autocommit=True
)
print('ok')

# Run query to get top 10 customers by number of orders
db_cursor_eb = ctx.cursor()
res = db_cursor_eb.execute("""
SELECT CUSTOMERID, COUNT(DISTINCT INVOICENO) AS N_ORDERS
FROM INVOICES
GROUP BY COUNTRY, CUSTOMERID
ORDER BY N_ORDERS DESC
LIMIT 10;
""")

# Fetch results as pandas DataFrame and display
df = res.fetch_pandas_all()
print(df)
