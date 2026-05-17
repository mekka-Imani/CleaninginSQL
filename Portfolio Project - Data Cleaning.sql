-- SQL Project - Data Cleaning

-- https://www.kaggle.com/datasets/swaptr/layoffs-2022


-- looking over the table
SELECT * 
FROM world_layoffs.layoffs;


-- Create a staging table. This is the one we will work in and clean the data.
CREATE TABLE world_layoffs.layoffs_staging 
LIKE world_layoffs.layoffs;

INSERT layoffs_staging 
SELECT * FROM world_layoffs.layoffs;


-- when data cleaning I follow a these steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary 



-- 1. Remove Duplicates

# checking for duplicates

SELECT *
FROM world_layoffs.layoffs_staging
;

SELECT company, industry, total_laid_off,`date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off,`date`) AS row_num
	FROM 
		world_layoffs.layoffs_staging;


SELECT *
FROM (
	SELECT company, industry, total_laid_off,`date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off,`date`
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1;
    
-- Found a few duplicates looking at at oda to confirm
SELECT *
FROM world_layoffs.layoffs_staging
WHERE company = 'Oda'
;
-- it looks like oda was not an actual duplicateand shouldn't be deleted. We need to really look at every single row to be accurate

-- these are our real duplicates 

WITH duplicate_cte AS
 ( 
 SELECT *,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`,
            stage, country, funds_raised) AS row_num
	FROM layoffs_staging
) 
SELECT *
FROM duplicate_cte
WHERE 
	row_num > 1;

SELECT * 
FROM world_layoffs.layoffs_staging
WHERE company = 'Cazoo'
;

-- these are the ones we want to delete where the row number is > 1 or 2or greater essentially
-- Creating a new staging table to add a row_num column so it would be eaiser to delete duplicates


SELECT *
FROM world_layoffs.layoffs_staging
;
 
 CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `total_laid_off` double DEFAULT NULL,
  `date` text,
  `percentage_laid_off` double DEFAULT NULL,
  `industry` text,
  `stage` text,
  `funds_raised` bigint DEFAULT NULL,
  `country` text,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

 SELECT *
 FROM world_layoffs.layoffs_staging2;

INSERT INTO  world_layoffs.layoffs_staging2
SELECT *,
ROW_NUMBER() OVER (
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`,
stage, country, funds_raised) AS row_num
FROM layoffs_staging
    ;

 SELECT *
 FROM world_layoffs.layoffs_staging2
 WHERE row_num > 1;

-- now that we have this we can delete rows were row_num is greater than 2

DELETE FROM world_layoffs.layoffs_staging2
WHERE row_num >= 2;

-- ---------------------------------------------------

-- 2. Standardize Data

SELECT * 
FROM world_layoffs.layoffs_staging2;

-- Noticed a few blanks at the begining of under the company column

SELECT company, trim(company)
FROM world_layoffs.layoffs_staging2;


UPDATE layoffs_staging2
SET company = TRIM(company)
;

-- everything looks good except apparently we have some "United States" and some "United States."
SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);

-- Double checking
SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;

SELECT *
FROM world_layoffs.layoffs_staging2;

-- ---------------------------------------------------

-- 3. Look at Null Values

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL ;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- if we look at industry it looks like we have some empty rows
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- let's take a look at these
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Appsmith%';


-- we should set the blanks to nulls since those are typically easier to work with
UPDATE world_layoffs.layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- now if we check those are all null

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- now we need to populate those nulls if possible

SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
WHERE(t1.industry IS NULL OR t1.industry = ' ')
AND t2.industry IS NOT NULL

;

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- If we check it looks like Appsmith was the only one without a populated row to populate this null values
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- ---------------------------------------------------

-- 4. remove any columns and rows t

-- Deleting Useless data we can't really use
DELETE FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

ALTER TABLE world_layoffs.layoffs_staging
DROP COLUMN date_added;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

SELECT * 
FROM world_layoffs.layoffs_staging2;

-- ---------------------------------------------------
































