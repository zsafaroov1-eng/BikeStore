#  BikeStore: SQL-Powered Retail Performance System
**An End-to-End Business Intelligence & Data Engineering Pipeline**

##  Project Overview
The **BikeStore Performance System** is a sophisticated Business Intelligence (BI) solution designed to transform raw retail data into actionable strategic insights. Leveraging **SQL Server**, this project implements a complete ETL (Extract, Transform, Load) lifecycle, a normalized relational schema, and a suite of analytical tools to automate KPI tracking and optimize retail operations.

##  Technical Architecture

### 1. Data Engineering & Schema Design
* **Relational Modeling:** Engineered a 3rd Normal Form (3NF) schema across 9 core entities including Products, Orders, Customers, and Stores.
* **Integrity Constraints:** Implemented Primary Keys, Foreign Keys, and CHECK constraints to ensure strict data validation and referential integrity.
* **ETL Pipeline:** Developed a multi-stage ingestion process using `BULK INSERT` and `STAGING` tables to sanitize and migrate data from external `.csv` files.

### 2. Analytical Engine (Database Objects)
The system is built on high-performance SQL objects designed for real-time reporting:
* **Production-Grade Views:** * `vw_StoreSalesSummary`: Aggregates Revenue, Order Volume, and Average Order Value (AOV).
    * `vw_InventoryStatus`: Real-time monitoring of stock thresholds to prevent stockouts.
    * `vw_StaffPerformance`: Correlates employee activity with revenue generation.
* **Stored Procedures:** * `sp_CalculateStoreKPI`: Parameterized logic for branch-specific health checks.
    * `sp_CompareSalesYearOverYear`: Temporal trend analysis for growth evaluation.
    * `sp_GenerateRestockList`: Algorithmic supply chain optimization.

### 3. Business Intelligence KPIs
I have defined and implemented the following critical business metrics:
* **Average Order Value (AOV):** To analyze customer spending elasticity.
* **Inventory Turnover:** To measure supply chain efficiency and capital liquidity.
* **Gross Profit by Category:** To identify high-margin product segments.
* **Revenue by Brand:** To evaluate vendor effectiveness and market demand.

##  Automation & DevOps
To ensure a production-ready environment, the project includes:
* **SQL Server Agent Jobs:** Configured automated workflows to monitor directories for daily data updates and execute the ETL pipeline.
* **Audit Logging:** Integrated logging mechanisms within procedures to track data ingestion success and system health.

---

##  Repository Structure
```text
├── SQL_Scripts/
│   ├── 01_Database_Schema.sql    # Table definitions & Relationships
│   ├── 02_ETL_Processes.sql      # Bulk Load & Data Transformation
│   ├── 03_Analytical_Views.sql    # BI Reporting Layer
│   └── 04_Stored_Procedures.sql   # Business Logic & Automation
├── Documentation/
│   ├── ERD_Diagram.png           # Visual Database Schema
│   └── SQL_Agent_Steps.pdf       # Automation configuration details
└── README.md
