-- Nashville Housing Data Cleaning | PostgreSQL
-- Run in a new, empty database. Do not run against production data.
-- Source CSV: Dataset(1).csv (56,477 records; 19 columns).
-- The CSV header 'UniqueID ' contains a trailing space; import by column order.

SET datestyle = 'ISO, MDY';

CREATE TABLE NashvilleHousing (
    UniqueID INTEGER PRIMARY KEY,
    ParcelID TEXT,
    LandUse TEXT,
    PropertyAddress TEXT,
    SaleDate TEXT,
    SalePrice TEXT,
    LegalReference TEXT,
    SoldAsVacant TEXT,
    OwnerName TEXT,
    OwnerAddress TEXT,
    Acreage NUMERIC,
    TaxDistrict TEXT,
    LandValue NUMERIC,
    BuildingValue NUMERIC,
    TotalValue NUMERIC,
    YearBuilt NUMERIC,
    Bedrooms NUMERIC,
    FullBath NUMERIC,
    HalfBath NUMERIC
);

-- STOP HERE until the CSV has been imported.
-- In pgAdmin, right-click NashvilleHousing > Import/Export Data.
-- Select Import, choose the CSV, set format CSV, header Yes,
-- encoding UTF8, delimiter comma, quote and escape double quote.
-- Leave unquoted empty fields as NULL. Preserve the original column order.
-- For public sharing, use a permitted, privacy-reviewed copy of the data.

-- After importing, run the statements below separately.
-- Some sale prices contain currency symbols or thousands separators.
-- Standardise them before converting to NUMERIC so duplicate detection
-- compares numeric values rather than differently formatted text.
UPDATE NashvilleHousing
SET SalePrice = NULLIF(REPLACE(REPLACE(TRIM(SalePrice), '$', ''), ',', ''), '');

ALTER TABLE NashvilleHousing
ALTER COLUMN SalePrice TYPE NUMERIC
USING SalePrice::NUMERIC;

-- Validate the import. Expected row count for the original CSV: 56477.
SELECT COUNT(*) AS imported_rows FROM NashvilleHousing;

-- Next, run Nashville_Housing_Data_Cleaning.sql once on this table.
-- Review duplicate candidates before running DELETE. Keep the raw CSV intact.
