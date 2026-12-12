# Olist Data Pipeline

### End-to-End E-commerce Data Engineering Project

An end-to-end ELT pipeline built using Snowflake, Airbyte, dbt, Python, Docker, and Power BI to transform raw Olist e-commerce data into structured, analytics-ready datasets.

## Project Overview

This project focuses on building an end-to-end data engineering workflow, covering data ingestion, cloud data warehousing, data transformation, and business intelligence.

The pipeline extracts data from MySQL, loads it into Snowflake using Airbyte, transforms the raw data using dbt, and connects the final datasets to Power BI for reporting and analysis.

## Architecture

```text
MySQL → Airbyte → Snowflake → dbt → Power BI
```

## Technology Stack

- **MySQL:** Source database
- **Airbyte:** Data ingestion and incremental loading
- **Snowflake:** Cloud data warehouse
- **dbt Core:** SQL transformations and data quality testing
- **Python:** API integration and automation
- **Docker:** Containerisation
- **Power BI:** Data visualisation and reporting

## Key Features

- Integrated MySQL with Snowflake using Airbyte across 9 incremental source streams.
- Developed dbt models across staging, intermediate, and marts layers.
- Built fact and dimension models for orders, order items, customers, products, sellers, dates, and reviews.
- Implemented dbt data quality tests to validate data reliability.
- Used dbt to organise transformations into separate layers and create analytics-ready datasets.
- Connected Snowflake analytical models to Power BI for interactive business reporting.

## Data Warehouse Models

The project consists of 20 dbt models across three transformation layers:

1. **Staging Layer**
   - 8 models
   - Materialisation: Views

2. **Intermediate Layer**
   - 5 models
   - Materialisation: Views

3. **Marts Layer**
   - 7 models
   - Materialisation: Tables and Views

**Total Models: 20**

## Business Insights

The transformed data supports analysis of:

- Sales and revenue performance.
- Customer purchasing behaviour.
- Product and seller performance.
- Order and delivery trends.
- Customer reviews and satisfaction.

## Future Enhancements

- Automated pipeline execution and monitoring.
- Automated failure alerts.
- CI/CD integration for dbt.
- Enhanced data quality monitoring.

## Skills Demonstrated

Data Engineering · ELT Pipelines · Snowflake · SQL · dbt · Airbyte · Python · Docker · Power BI

---

**Project Domain:** E-commerce Analytics

**Dataset:** Brazilian Olist E-commerce Dataset
