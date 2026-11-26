--Cleaning Data in SQL Queries

SELECT *
FROM NashvilleHousing;

-- Standardise Date Format

-- Preview the date conversion

SELECT saledate,
    CAST(saledate AS DATE) AS StandardisedSaleDate
FROM NashvilleHousing;

-- Convert the SaleDate column to the DATE data type

ALTER TABLE NashvilleHousing
ALTER COLUMN saledate TYPE DATE
USING saledate::DATE;

-- Verify the standardised date values

SELECT saledate
FROM NashvilleHousing;

-- Populate Property Address data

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

-- Check remaining missing property addresses

SELECT *
FROM NashvilleHousing
WHERE propertyaddress IS NULL;

-- Create separate address columns

ALTER TABLE NashvilleHousing
ADD COLUMN IF NOT EXISTS PropertySplitAddress VARCHAR(255);

ALTER TABLE NashvilleHousing
ADD COLUMN IF NOT EXISTS PropertySplitCity VARCHAR(255);

-- Populate the new address columns

UPDATE NashvilleHousing
SET PropertySplitAddress =
    TRIM(SPLIT_PART(propertyaddress, ',', 1)),
    PropertySplitCity =
    NULLIF(TRIM(SPLIT_PART(propertyaddress, ',', 2)), '');

-- Review the updated dataset

SELECT *
FROM NashvilleHousing;

-- Change Y and N to Yes and No in "Sold as Vacant" field

SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM NashvilleHousing
GROUP BY SoldAsVacant
ORDER BY COUNT(SoldAsVacant);

SELECT SoldAsVacant,
CASE 
WHEN SoldAsVacant = 'Y' THEN 'Yes'
WHEN SoldAsVacant = 'N' THEN 'No'
ELSE SoldAsVacant
END
FROM NashvilleHousing;

UPDATE NashvilleHousing
SET SoldAsVacant = CASE 
WHEN SoldAsVacant = 'Y' THEN 'Yes'
WHEN SoldAsVacant = 'N' THEN 'No'
ELSE SoldAsVacant
END;

-- Remove Duplicates

WITH RowNumCTE AS (
    SELECT *,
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

SELECT *
FROM RowNumCTE
WHERE row_num > 1
ORDER BY PropertyAddress;

-- Remove duplicate records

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

-- Remove columns not required for the intended analysis
-- Retain SaleDate for future time-series analysis

ALTER TABLE NashvilleHousing
DROP COLUMN IF EXISTS OwnerAddress,
DROP COLUMN IF EXISTS TaxDistrict,
DROP COLUMN IF EXISTS PropertyAddress;

-- Review the final cleaned dataset

SELECT *
FROM NashvilleHousing;
