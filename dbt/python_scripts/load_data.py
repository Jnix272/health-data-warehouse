#!/usr/bin/env python3
"""
Load GHED_cleaned_selected.csv into PostgreSQL
Usage: python python_scripts/load_data.py
"""

import os
import pandas as pd
import psycopg2
from psycopg2.extras import execute_values
from dotenv import load_dotenv

load_dotenv()

# Database connection
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "ghed_warehouse")
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "your_password")

CSV_PATH = r"C:\Users\jemon\OneDrive\Desktop\Project python_data\health\GHED_cleaned_selected.csv"


def create_table(conn):
    """Create raw schema and raw_ghed_expenditure table."""
    with conn.cursor() as cur:
        cur.execute("""
            CREATE SCHEMA IF NOT EXISTS rawdata;

            DROP TABLE IF EXISTS rawdata.raw_ghed_expenditure;

            CREATE TABLE rawdata.raw_ghed_expenditure (
                country_name VARCHAR(100),
                country_code VARCHAR(10),
                who_region VARCHAR(20),
                income_group VARCHAR(50),
                year INT,
                current_health_expenditure_pct_gdp DECIMAL(10,4),
                current_health_expenditure_per_capita_usd DECIMAL(12,2),
                current_health_expenditure_million_ncu DECIMAL(18,2),
                government_health_expenditure_million_ncu DECIMAL(18,2),
                private_health_expenditure_million_ncu DECIMAL(18,2),
                external_health_expenditure_million_ncu DECIMAL(18,2),
                domestic_health_expenditure_pct_che DECIMAL(10,4),
                government_health_expenditure_pct_che DECIMAL(10,4),
                private_health_expenditure_pct_che DECIMAL(10,4),
                out_of_pocket_spending_pct_che DECIMAL(10,4),
                voluntary_prepayment_pct_che DECIMAL(10,4),
                external_health_expenditure_pct_che DECIMAL(10,4),
                government_health_expenditure_pct_gdp DECIMAL(10,4),
                government_health_expenditure_pct_government_exp DECIMAL(10,4),
                government_health_expenditure_per_capita_usd DECIMAL(12,2),
                private_health_expenditure_per_capita_usd DECIMAL(12,2),
                out_of_pocket_spending_per_capita_usd DECIMAL(12,2),
                external_health_expenditure_per_capita_usd DECIMAL(12,2),
                government_expenditure_pct_gdp DECIMAL(10,4),
                gdp_per_capita_usd DECIMAL(12,2),
                loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        """)
    conn.commit()


def clean_column_names(df):
    """Make CSV column names match PostgreSQL table columns."""
    df.columns = (
        df.columns
        .str.strip()
        .str.lower()
        .str.replace(" ", "_")
        .str.replace("-", "_")
        .str.replace("/", "_")
        .str.replace("(", "", regex=False)
        .str.replace(")", "", regex=False)
        .str.replace("%", "pct", regex=False)
    )
    return df


def load_csv(conn, csv_path):
    """Load CSV data into PostgreSQL."""
    df = pd.read_csv(csv_path)
    df = clean_column_names(df)

    print(f"Loaded CSV rows: {len(df)}")
    print(f"Loaded CSV columns: {len(df.columns)}")
    print("Columns:")
    print(df.columns.tolist())

    # Replace NaN with None for PostgreSQL NULL
    df = df.where(pd.notna(df), None)

    columns = list(df.columns)

    # Make sure loaded_at is not inserted from CSV
    if "loaded_at" in columns:
        columns.remove("loaded_at")
        df = df[columns]

    column_list = ", ".join(columns)
    insert_sql = f"""
        INSERT INTO rawdata.raw_ghed_expenditure ({column_list})
        VALUES %s
    """

    rows = [tuple(row) for row in df.to_numpy()]

    with conn.cursor() as cur:
        execute_values(
            cur,
            insert_sql,
            rows,
            page_size=500
        )

    conn.commit()
    print(f"Inserted {len(df)} rows into rawdata.raw_ghed_expenditure")


def main():
    conn = None

    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            port=DB_PORT,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASSWORD
        )

        print(f"Connected to {DB_NAME} at {DB_HOST}:{DB_PORT}")

        create_table(conn)
        print("Table created successfully.")

        load_csv(conn, CSV_PATH)

        print("Done.")

    except Exception as e:
        print(f"Error: {e}")
        raise

    finally:
        if conn:
            conn.close()
            print("Connection closed.")


if __name__ == "__main__":
    main()