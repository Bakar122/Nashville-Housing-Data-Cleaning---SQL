# Nashville Housing Data Cleaning | PostgreSQL

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-SQL-336791)
![Data Cleaning](https://img.shields.io/badge/Data-Cleaning-green)
![Data Quality](https://img.shields.io/badge/Data-Quality-blue)
![Domain](https://img.shields.io/badge/Domain-Real%20Estate-orange)
![Data Privacy](https://img.shields.io/badge/Data-Privacy-purple)

## Project Overview

This project demonstrates an end-to-end data cleaning and transformation process using PostgreSQL, based on the structure of the Nashville Housing dataset.

The objective was to transform inconsistent and unstructured housing transaction records into a more reliable, standardised and analysis-ready dataset.

The project applies SQL-based data quality techniques to address missing values, inconsistent date formats, duplicate records, unstructured addresses and inconsistent categorical values.

A synthetic practice dataset is provided in this repository to reduce privacy risks associated with publishing personal information contained in the original dataset.

## Data Quality Findings at a Glance

| Metric | Result |
|---|---:|
| Initial records | 56,477 |
| Initial columns | 19 |
| Missing property addresses identified | 29 |
| Missing addresses recoverable | 28 |
| Missing addresses remaining | 1 |
| Address recovery rate | 96.55% |
| Inconsistent SoldAsVacant values | 451 |
| Potential duplicate records | 104 |
| Expected records after duplicate removal | 56,373 |

These figures were independently calculated from the supplied synthetic CSV to assess the expected results of the cleaning logic.

## Business Problem

Organisations frequently collect data from multiple systems, operational processes and external sources. Consequently, datasets may contain inconsistent formatting, missing information, duplicate transactions and unreliable data values.

These issues can negatively affect reporting accuracy, business intelligence dashboards, financial analysis and operational decision-making.

This project demonstrates how SQL can be used to identify and resolve common data quality issues before information is used for downstream analysis.

## Project Objectives

- Profile the original dataset and identify data quality issues.
- Standardise inconsistent date formats.
- Convert columns to appropriate SQL data types.
- Populate missing property addresses using related records.
- Prevent ambiguous address matching.
- Separate combined addresses into structured analytical fields.
- Standardise inconsistent categorical values.
- Identify and remove potential duplicate records.
- Remove unnecessary columns while retaining relevant analytical information.
- Preserve the original dataset for recovery and reference.
- Produce a reproducible and documented data cleaning workflow.
- Demonstrate responsible handling of personal information.

## Tools and Technologies

| Tool / Technique | Application |
|---|---|
| PostgreSQL | Relational database management and data transformation |
| SQL | Data cleaning, querying and validation |
| pgAdmin | Database management and SQL development |
| CAST | Data type conversion |
| ALTER TABLE | Database schema modification |
| UPDATE | Modification of existing records |
| DELETE | Removal of identified duplicate records |
| Common Table Expressions | Structured data cleaning operations |
| ROW_NUMBER | Identification of duplicate records |
| PARTITION BY | Grouping records for duplicate detection |
| SPLIT_PART | Separation of combined address fields |
| TRIM | Removal of unnecessary whitespace |
| CASE WHEN | Standardisation of categorical values |
| NULLIF | Conversion of empty values to NULL |
| GROUP BY and HAVING | Identification of consistent address mappings |
| CSV | Source data storage and import |

## Dataset Overview

| Attribute | Description |
|---|---|
| Industry | Real Estate / Property Transactions |
| Initial records | 56,477 |
| Initial columns | 19 |
| Data format | CSV |
| Database platform | PostgreSQL |
| Data granularity | Property transaction records |
| Published dataset | Synthetic practice dataset |

### Key Data Fields

| Field | Description |
|---|---|
| UniqueID | Unique record identifier |
| ParcelID | Property parcel identifier |
| LandUse | Property usage classification |
| PropertyAddress | Combined property address |
| SaleDate | Property transaction date |
| SalePrice | Property transaction value |
| LegalReference | Transaction reference |
| SoldAsVacant | Indicates whether a property was sold as vacant |
| OwnerName | Property owner name; removed from published data |
| OwnerAddress | Property owner address; removed from published data |

Additional property attributes include acreage, tax district, land value, building value, total value, year built and property characteristics.

Several of these attributes are intentionally blank in the published synthetic dataset.

## Data Privacy and Responsible Data Handling

The original housing dataset contains property owners' names, addresses and other potentially identifying information.

To reduce privacy risks associated with public portfolio publication, a synthetic practice version was prepared.

The following measures were applied:

- Property owner names and owner addresses were removed.
- Property addresses and identifying references were replaced with synthetic values.
- Sale dates and prices were modified.
- Several detailed property attributes were intentionally blanked.
- Missing address patterns were retained to demonstrate missing value handling.
- Duplicate detection patterns were preserved.
- Categorical inconsistencies were retained for cleaning demonstrations.

The synthetic dataset is designed to demonstrate technical data cleaning skills rather than provide accurate information about the Nashville property market.

Consequently, the findings in this project relate to data quality and transformation, not real-world property valuations or housing market trends.

## Database Setup

A separate database setup script is included to support reproducibility.

The script creates the `NashvilleHousing` table with appropriate column names, constraints and data types.

It also includes:

- CSV import instructions.
- Primary key creation.
- Date format configuration.
- Sale price standardisation.
- Numeric data type conversion.
- Record count validation.

Separating database setup from the cleaning workflow improves maintainability and allows the analysis to be recreated from the supplied dataset.

## Data Cleaning Methodology

### 1. Initial Data Profiling

The dataset was examined to understand its structure, available fields and potential data quality issues.

```sql
SELECT *
FROM NashvilleHousing;
```

Initial profiling identified opportunities to improve data consistency, completeness and suitability for subsequent analysis.

### 2. Standardising Date Formats

The SaleDate column was converted to the PostgreSQL DATE data type.

```sql
ALTER TABLE NashvilleHousing
ALTER COLUMN saledate TYPE DATE
USING saledate::DATE;
```

This transformation supports consistent date-based filtering, chronological sorting and future time-series analysis.

**Business value:** Standardised dates improve the reliability of monthly reporting, historical comparisons and transaction trend analysis.

### 3. Populating Missing Property Addresses

Missing property addresses were identified and populated using existing records associated with the same ParcelID.

A common table expression was used to identify parcel identifiers with one consistent known property address.

```sql
WITH AddressLookup AS (
    SELECT parcelid,
        MAX(propertyaddress) AS propertyaddress
    FROM NashvilleHousing
    WHERE propertyaddress IS NOT NULL
        AND TRIM(propertyaddress) <> ''
    GROUP BY parcelid
    HAVING COUNT(DISTINCT propertyaddress) = 1
)

UPDATE NashvilleHousing AS A
SET propertyaddress = B.propertyaddress
FROM AddressLookup AS B
WHERE A.parcelid = B.parcelid
    AND A.propertyaddress IS NULL;
```

The consistency condition prevents missing addresses from being populated using conflicting source values.

| Data Quality Metric | Result |
|---|---:|
| Initial missing property addresses | 29 |
| Recoverable property addresses | 28 |
| Remaining missing property addresses | 1 |
| Recovery rate | 96.55% |

The remaining missing address is retained as NULL rather than assigning an unsupported value.

**Business value:** Improves data completeness while reducing the risk of introducing inaccurate information.

### 4. Separating Property Addresses

Combined property addresses were separated into two structured columns:

- PropertySplitAddress
- PropertySplitCity

The transformation uses PostgreSQL string functions.

```sql
UPDATE NashvilleHousing
SET PropertySplitAddress =
    TRIM(SPLIT_PART(propertyaddress, ',', 1)),
    PropertySplitCity =
    NULLIF(TRIM(SPLIT_PART(propertyaddress, ',', 2)), '');
```

This approach separates street addresses and cities while handling missing city components.

**Business value:** Structured geographical fields support location-based filtering, geographical reporting and regional analysis.

### 5. Standardising Categorical Values

The SoldAsVacant column contained inconsistent representations of equivalent values:

| Original Value | Record Count | Standardised Value |
|---|---:|---|
| No | 51,403 | No |
| Yes | 4,623 | Yes |
| N | 399 | No |
| Y | 52 | Yes |

A CASE expression was used to standardise these values.

```sql
UPDATE NashvilleHousing
SET SoldAsVacant = CASE
    WHEN SoldAsVacant = 'Y' THEN 'Yes'
    WHEN SoldAsVacant = 'N' THEN 'No'
    ELSE SoldAsVacant
END;
```

A total of 451 inconsistent categorical values were identified for standardisation.

The expected distribution before duplicate removal is:

| Standardised Category | Record Count |
|---|---:|
| No | 51,802 |
| Yes | 4,675 |

**Business value:** Consistent categorical values prevent fragmented reporting, inaccurate groupings and misleading dashboard results.

### 6. Identifying and Removing Duplicate Records

Potential duplicate transactions were identified using a combination of:

- ParcelID
- PropertyAddress
- SalePrice
- SaleDate
- LegalReference

The ROW_NUMBER window function assigns a sequential number to records within each matching group.

```sql
WITH RowNumCTE AS (
    SELECT UniqueID,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID,
                         PropertyAddress,
                         SalePrice,
                         SaleDate,
                         LegalReference
            ORDER BY UniqueID
        ) AS row_num
    FROM NashvilleHousing
)

DELETE FROM NashvilleHousing
WHERE UniqueID IN (
    SELECT UniqueID
    FROM RowNumCTE
    WHERE row_num > 1
);
```

The cleaning script includes a separate query for reviewing potential duplicates before executing the DELETE statement.

| Duplicate Analysis | Result |
|---|---:|
| Initial records | 56,477 |
| Potential duplicate records | 104 |
| Expected remaining records | 56,373 |

The duplicate detection approach retains the record with the lowest UniqueID within each matching group.

**Business value:** Duplicate removal reduces the risk of overstated transaction counts, inaccurate revenue calculations and unreliable performance indicators.

### 7. Removing Unnecessary Columns

Selected columns were removed to simplify the cleaned table.

```sql
ALTER TABLE NashvilleHousing
DROP COLUMN IF EXISTS OwnerAddress,
DROP COLUMN IF EXISTS TaxDistrict,
DROP COLUMN IF EXISTS PropertyAddress;
```

The original combined property address is removed after the structured address fields have been created.

The SaleDate column is retained to support future historical and time-series analysis.

**Business value:** A simplified dataset improves usability and reduces unnecessary information within downstream analytical workflows.

## Data Quality Improvements

| Data Quality Dimension | Identified Issue | Cleaning Approach |
|---|---|---|
| Completeness | Missing property addresses | Consistent ParcelID-based address matching |
| Consistency | Mixed vacancy category values | CASE WHEN standardisation |
| Validity | Dates stored as text | DATE data type conversion |
| Uniqueness | Potential duplicate transactions | ROW_NUMBER and PARTITION BY |
| Structure | Combined address information | SPLIT_PART and TRIM |
| Usability | Unnecessary source columns | ALTER TABLE and DROP COLUMN |
| Privacy | Personal and identifying information | Synthetic practice dataset |

## Expected Cleaning Outcomes

| Metric | Before Cleaning | Expected After Cleaning |
|---|---:|---:|
| Total records | 56,477 | 56,373 |
| Missing property addresses | 29 | 1 before column removal |
| Inconsistent vacancy labels | 451 | 0 |
| Distinct vacancy labels | 4 | 2 |
| Potential duplicate records | 104 | 0 |
| Total columns | 19 | 18 |
| SaleDate data type | TEXT | DATE |
| SalePrice data type | TEXT | NUMERIC |

The record counts and quality metrics represent expected results derived from independent inspection of the synthetic CSV and equivalent cleaning logic.

Final PostgreSQL execution results should be validated after importing the dataset and running the complete workflow.

## Business Impact and Recommendations

| Data Quality Finding | Recommended Business Control | Potential Benefit |
|---|---|---|
| Missing property information | Introduce completeness checks during data ingestion | Improved reporting reliability |
| Duplicate transactions | Implement duplicate detection before reporting | More accurate transaction counts |
| Inconsistent categories | Apply standardised permitted values | Reliable aggregation and segmentation |
| Unstructured address fields | Store address components separately | Improved geographical reporting |
| Inconsistent data types | Define appropriate database schemas | Fewer calculation and reporting errors |
| Personal information in source data | Apply data minimisation and privacy reviews | Reduced disclosure risks |
| Repeated cleaning requirements | Develop documented and reusable SQL workflows | Improved operational efficiency |

These recommendations demonstrate how data quality controls can support reliable reporting across real estate, financial services, retail and other data-intensive industries.

## Data Validation and Quality Controls

The project incorporates several controls to improve the reliability of the cleaning workflow:

- Primary key constraints for unique record identifiers.
- Validation of imported record counts.
- Appropriate data type conversion.
- Consistency checks before populating missing addresses.
- Review of potential duplicates before deletion.
- Explicit handling of missing address components.
- Verification queries following transformations.
- Preservation of the original source dataset.
- Separate database setup and transformation scripts.

These controls demonstrate the importance of validating data before using it in business intelligence or analytical reporting.

## Analytical Limitations

- The published dataset is synthetic and should not be used for genuine property market analysis.
- Several property attributes are intentionally blank.
- Missing addresses cannot always be recovered from existing records.
- Duplicate detection depends on the selected combination of business fields.
- Matching records may require additional business validation before deletion.
- The cleaning script modifies the database table directly and should be executed on a fresh practice copy.
- The revised SQL scripts have been reviewed but have not yet been execution-tested together in PostgreSQL.

## Opportunities for Further Development

Potential extensions of this project include:

- Automated data quality reporting.
- Before-and-after validation queries.
- Data quality scoring by completeness, consistency and uniqueness.
- Database CHECK constraints for categorical fields.
- Address format validation.
- Automated duplicate exception reporting.
- Separate raw and cleaned database tables.
- Reusable data cleaning procedures.
- Transaction-based rollback controls.
- Integration with Power BI for data quality monitoring.
- Scheduled data validation and reporting.

## Repository Structure

| File | Description |
|---|---|
| [Nashville_Housing_Data_Cleaning.sql](Nashville_Housing_Data_Cleaning.sql) | Complete SQL data cleaning and transformation workflow |
| [Nashville_Database_Setup.sql](Nashville_Database_Setup.sql) | PostgreSQL table creation, data import instructions and sale price standardisation |
| [Nashville_Housing_Dataset_Synthetic.csv](Nashville_Housing_Dataset_Synthetic.csv) | Synthetic practice dataset containing 56,477 records |
| README.md | Project documentation, methodology, findings and recommendations |

## How to Reproduce the Project

1. Download the SQL scripts and synthetic CSV dataset.
2. Create a new PostgreSQL database.
3. Open Nashville_Database_Setup.sql.
4. Execute the initial table creation statements.
5. Import Nashville_Housing_Dataset_Synthetic.csv into the NashvilleHousing table using pgAdmin.
6. Enable CSV headers and preserve the supplied column order.
7. Execute the remaining database setup statements to standardise sale prices and validate the imported record count.
8. Open Nashville_Housing_Data_Cleaning.sql.
9. Execute each cleaning section in its original order.
10. Review the potential duplicate records before executing the DELETE statement.
11. Inspect the final cleaned table and validate the results.

Always use a fresh practice database and retain an unchanged copy of the source CSV.

## Validation Status

- Source dataset structure inspected.
- Synthetic dataset record counts verified.
- Missing address counts independently calculated.
- Address recovery logic independently evaluated.
- Categorical inconsistencies quantified.
- Potential duplicate records independently identified.
- Revised SQL cleaning logic reviewed.
- Full PostgreSQL execution testing remains outstanding.

The independently calculated figures are not presented as completed PostgreSQL execution results.

## Skills Demonstrated

### Technical Skills

- PostgreSQL database management
- SQL data cleaning and transformation
- Data type conversion
- Common table expressions
- Window functions
- String manipulation
- Missing value handling
- Duplicate detection
- Conditional logic
- Database schema modification
- Data validation
- Structured SQL documentation

### Analytical and Business Skills

- Data quality assessment
- Root-cause investigation
- Data profiling
- Analytical problem-solving
- Data governance awareness
- Responsible data handling
- Operational process improvement
- Reporting accuracy
- Reproducible analytical workflows
- Critical evaluation of data limitations

## Conclusion

This project demonstrates the importance of data cleaning as a foundational stage of the analytical process.

Using PostgreSQL, common data quality issues were addressed through structured transformations designed to improve completeness, consistency, validity and uniqueness.

The project also demonstrates awareness of privacy, reproducibility and analytical reliability, which are essential considerations when working with business and financial data.

The techniques demonstrated are transferable to data analysis, management information, financial reporting, operational analysis and business intelligence roles.

## Data Source and Acknowledgements

This project is based on the Nashville Housing data cleaning practice dataset.

The published CSV is a synthetic practice version prepared for technical demonstration and professional portfolio development.

The SQL workflow was developed as part of a learning project and subsequently refined to improve reliability, documentation, data quality controls and reproducibility.
