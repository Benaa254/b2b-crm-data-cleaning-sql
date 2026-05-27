# Enterprise B2B Sales Funnel & Data Integrity Optimization

## Project Overview
This project showcases an enterprise-grade SQL framework designed to transform unformatted, denormalized CRM data dumps into structured, production-ready analytics tables. The dataset includes real-world database issues: structural anomalies, mixed location naming protocols, currency string values, and structural text-based date tracking records.

## Project Framework Structure
* `scripts/01_table_initialization.sql`: Staging structure setups and messy raw records.
* `scripts/02_cleaning_and_analytics_pipeline.sql`: Advanced data scrub logic using Common Table Expressions (CTEs), Subqueries, Pattern Checking, and Window Functions.

## Core Technical Solutions Implemented
1. **Relational Constraints Enforced:** Isolated corrupt information by filtering strings using structure criteria (`LIKE '%@%.%'`).
2. **Standardized Spatial Profiles:** Resolved regional duplicate definitions ('US', 'USA', 'United States') down to standardized corporate naming strings.
3. **Data Type Cast Manipulations:** Converted currency text layout types strings (`$12,500`) into machine-readable numeric formats (`DECIMAL(10,2)`).
4. **Window Function Execution:** Used `SUM() OVER()` calculations to measure regional financial value performance running progressions.