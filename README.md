🏥 Healthcare Data Cleaning and SQL Analysis

## Overview

This project demonstrates an end-to-end SQL workflow using a healthcare dataset, covering both data cleaning and exploratory business analysis.

The objective was to transform raw healthcare records into a structured and reliable dataset suitable for analysis, then use SQL to answer business-oriented questions related to healthcare costs, treatment duration, and revenue generation.

All cleaning operations were performed on staging tables to preserve the original dataset.

---

## Tools Used

* MySQL
* SQL
* MySQL Workbench

---

## Dataset Description

The dataset contains healthcare-related records including:

* Patient demographics
* Medical conditions
* Hospital information
* Insurance providers
* Billing amounts
* Admission and discharge dates
* Medications
* Test results

The dataset was used for educational and portfolio purposes.

---

## Data Cleaning Process

The following data quality issues were identified and addressed:

### Data Quality Issues

* Duplicate records
* Inconsistent text formatting
* Date columns stored as text
* Invalid billing values
* Conflicting patient age information
* Non-standard doctor name formatting

### Cleaning Steps

* Created staging tables to preserve raw data
* Renamed columns using SQL-friendly naming conventions
* Identified and removed duplicate records using `ROW_NUMBER()`
* Standardized text values using `TRIM()`, `LOWER()`, and `UPPER()`
* Removed prefixes from doctor names
* Converted date columns to SQL `DATE` format
* Validated categorical and numeric values
* Removed invalid negative billing amounts
* Identified conflicting age values
* Replaced unreliable age values with `NULL`
* Performed final validation checks

### Special Handling of Age Inconsistencies

The dataset did not contain a unique patient identifier.

When otherwise identical patient visits contained conflicting age values, the age information was considered unreliable and replaced with `NULL` rather than selecting an arbitrary value. This approach helped preserve data integrity and prevent inaccurate assumptions.

---

## SQL Concepts Used

* Window Functions (`ROW_NUMBER()`, `DENSE_RANK()`)
* Common Table Expressions (CTEs)
* `ALTER TABLE`
* `UPDATE`
* `DELETE`
* `GROUP BY`
* `HAVING`
* Aggregate Functions
* Window Aggregations
* `STR_TO_DATE()`
* Data Validation Techniques
* Data Standardization Techniques

---

## Business Analysis

After cleaning the dataset, several business-oriented analyses were performed.

### 1. Top Hospitals by Revenue Contribution

**Business Question:**

Which hospitals generate the highest share of total healthcare revenue?

### 2. Ranking Medical Conditions by Average Billing Within Each Admission Type

**Business Question:**

Which diseases generate the highest average treatment cost within each admission type?

### 3. Disease Groups With Above-Average Treatment Duration

**Business Question:**

Which disease-admission groups stay longer than the average treatment duration of their disease?

### 4. Top Revenue-Generating Disease Groups Per Year

**Business Question:**

Which disease-admission groups generate the highest healthcare spending each year?

### 5. Disease Complexity Ranking

**Business Question:**

Which disease-admission groups consume the most healthcare resources based on treatment cost and treatment duration?

---

## Results

The project successfully:

* Removed duplicate records
* Standardized inconsistent values
* Converted date fields into proper SQL formats
* Removed invalid billing values
* Resolved age inconsistencies
* Produced a cleaned dataset ready for analysis
* Generated business-focused insights using SQL

The final cleaned dataset is stored in:

```text
healthcare_dataset_staging4
```

---

## Limitations

The dataset appears to be synthetic and was used primarily for educational and portfolio-building purposes.

Therefore, the analytical results should be interpreted as demonstrations of SQL cleaning and analytical techniques rather than real-world healthcare conclusions.

---

## Repository Structure

```text
├── healthcare_dataset.csv
├── 01_data_cleaning.sql
├── 02_exploratory_analysis.sql
└── README.md
```

---

## Key Learning Outcomes

Through this project, I practiced:

* Data Cleaning with SQL
* Data Quality Assessment
* Window Functions
* Data Validation Workflows
* Business-Oriented SQL Analysis
* KPI Design
* Reproducible Data Processing Pipelines

---

## Author

Created as a portfolio project to strengthen SQL data cleaning, preprocessing, and analytical skills for data analytics roles.
