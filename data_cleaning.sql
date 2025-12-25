-- LAYOFFS DATA CLEANING PROJECT

-- 1. Creating a Staging table to keep raw data safe
CREATE TABLE layoffs_staging AS
SELECT * FROM layoffs;

-- verifying the data is copied properly
SELECT COUNT(*) FROM layoffs;
SELECT COUNT(*) FROM layoffs_staging;




-- 2. Removing duplicates

-- create a 2nd staging table with no of rows
CREATE TABLE layoffs_staging2 AS
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY company, location, industry,
                        total_laid_off, percentage_laid_off,
                        `date`, stage, country, funds_raised_millions
       ) AS row_num
FROM layoffs_staging;


-- check for duplicates
SELECT *
FROM layoffs_staging2
WHERE row_num > 1;


-- delete duplicates
SET SQL_SAFE_UPDATES = 0;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;


-- Drop the row_num column
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;



-- 3. Standardize the Data

-- Trim the extra spaces from company names
UPDATE layoffs_staging2
SET company = TRIM(company);

-- Standardize industry names (since there are multiple crypto types)
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'crypto%';


-- Standardize country names (since there is a trailing period after united states)
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';



-- 4. Convert Date Column to Proper DATE Format
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;



-- 5.Handle NULL and Blank Values

-- Convert blank industries to NULL
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- Fill missing industries using company name
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
  ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
  AND t2.industry IS NOT NULL;
  
  
-- Remove rows where both "total_laid_off" and "percentage_laid_off" are missing
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;
  
  
 -- 6. Final Clean Dataset 
SELECT * FROM layoffs_staging2;


