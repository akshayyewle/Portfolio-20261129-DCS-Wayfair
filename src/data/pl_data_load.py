import pandas as pd
import os
from datetime import date, datetime
import logging
from dotenv import load_dotenv
load_dotenv(override=True)

# Data folders
Folder_Path_01 = 'data/raw'

# Target DB Schema
DB_SCHEMA_NAME = 'dcs_wayfair'

# DB Table Name Mapping
DB_TABLE_NAME_MAPPING = {'customers.csv': 'customers', 'products.csv': 'products'
                        , 'orders.csv': 'orders', 'order_items.csv': 'order_items'
                        , 'product_reviews.csv': 'product_reviews'
                    }

# CSV File List & Load Sequence
CSV_FILES = ['customers.csv', 'product_reviews.csv','products.csv', 'orders.csv', 'order_items.csv']

# CSV File Data Types
CSV_CONFIG = {
    'customers.csv': {'dtype': {'customer_id': int}},
    'products.csv':  {'dtype': {'product_id': int}},
    'orders.csv':    {'dtype': {'order_id': 'Int64'},          # optional
                      'parse_dates': ['order_date']},
    'order_items.csv': {'dtype': {'order_item_id': 'Int64'}}
}

# Setup DB Engine
from sqlalchemy import create_engine, text, types
db_engine = create_engine(os.getenv('NEON_DB_URL'))

# Generate a Pipeline ID (UUID7)
import uuid
pipeline_id = uuid.uuid7()

# Pipeline Run timestamp
pipeline_run_time = pd.Timestamp.now(tz="UTC")

# Data Loading
# for file in os.listdir(Folder_Path_01):
for file in CSV_FILES:
    # Check if file is CSV
    print('Processing file:', file)
    if file.endswith('.csv'):
        if file in DB_TABLE_NAME_MAPPING.keys():
            print('\t', 'Valid CSV')
    
            df = pd.read_csv(f'{Folder_Path_01}/{file}', 
                                dtype=CSV_CONFIG.get(file, {}).get('dtype'), 
                                parse_dates=CSV_CONFIG.get(file, {}).get('parse_dates'), 
                                encoding='utf-8')
            print('\t','Record Count After Load: ',df.shape)
            print('\t', df.columns, '\n')
            # print(df.head())
            
            # Deduplicate data
            df = df.drop_duplicates()
            print('\t','Record Count After De-Duplication: ', df.shape)
            
            # Normalize column names
            df.columns = df.columns.str.lower().replace(' ', '_').str.strip().replace('-', '_')
            
            # Add ingestion timestamp
            df['ingested_at'] = pipeline_run_time
            df['uuid'] = pipeline_id
            
            with db_engine.begin() as conn:
                # Truncate table records (For Demo Purpose Only)
                conn.execute(text(f"TRUNCATE TABLE {DB_SCHEMA_NAME}.{DB_TABLE_NAME_MAPPING[file]} CASCADE"))
                
                # Load to DB
                df.to_sql(name=DB_TABLE_NAME_MAPPING[file], schema=DB_SCHEMA_NAME, con=conn, index=False
                          , if_exists='append', chunksize=1000, method='multi'
                          , dtype={"order_date": types.TIMESTAMP()
                                   ,"uuid": types.UUID(as_uuid=True)})
                print('\t', f'Data Loaded to {DB_SCHEMA_NAME}.{DB_TABLE_NAME_MAPPING[file]}', '\n')
                
            with db_engine.begin() as conn:
                db_table_record_count = conn.execute(text(
                    f"SELECT COUNT(*) FROM {DB_SCHEMA_NAME}.{DB_TABLE_NAME_MAPPING[file]}")
                    ).scalar_one()
            
            if db_table_record_count != df.shape[0]:
                raise ValueError(f"{DB_TABLE_NAME_MAPPING[file]}: loaded {db_table_record_count}, expected {df.shape[0]}")
        else:
            print('\t', 'Skipped','\n')
    