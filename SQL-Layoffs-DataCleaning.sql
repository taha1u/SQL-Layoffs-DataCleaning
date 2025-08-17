

        _  DATA CLEANING;_

select *
from layoffs;




create table layoffs_staging
like layoffs;

select *
from layoffs_staging;


INSERT layoffs_staging
select *
from layoffs;


select *,
ROW_number() over(partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layoffs_staging;

with duplicate_cte as (
select *,
row_number() over(partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num 
from layoffs_staging
)
select *
from duplicate_cte
where row_num > 1;

CREATE TABLE `layoffs_staging2` (
  `company` TEXT,
  `location` TEXT,
  `industry` TEXT,
  `total_laid_off` INT DEFAULT NULL,
  `percentage_laid_off` TEXT,
  `date` TEXT,
  `stage` TEXT,
  `country` TEXT,
  `funds_raised_millions` INT DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO layoffs_staging2
SELECT *, 
ROW_NUMBER() OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;

DELETE FROM layoffs_staging2
WHERE row_num > 1;

UPDATE layoffs_staging2
SET company = TRIM(company);

UPDATE layoffs_staging2 
SET industry = 'crypto'
WHERE industry LIKE 'crypto%';

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
   OR industry = '';

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'bally%';

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
  ON t1.company = t2.company
SET t1.industry = t2.indurstry
WHERE (t1.industry IS NULL OR t1.industry = '')
  AND t2.indurstry IS NOT NULL;

DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL 
  AND percentage_laid_off IS NULL;

ALTER TABLE layoffs_staging2
DROP column row_num;

exploratory data analysis

select max(total_laid_off), max(percentage_laid_off)
from  layoffs_staging2;


select *
from layoffs_staging2
where percentage_laid_off = 1
order by funds_raised_millions desc;


select company, sum(total_laid_off)
from layoffs_staging2
group by company
order by 2 desc;



select min(`date`), max(`date`)
from layoffs_staging2;


select industry, sum(total_laid_off)
from layoffs_staging2
group by industry
order by 2 desc;




select *
from layoffs_staging2;

select country, sum(total_laid_off)
from layoffs_staging2
group by country
order by 2 desc;


select *
from layoffs_staging2;

select year(`date`), sum(total_laid_off)
from layoffs_staging2
group by year(`date`)
order by 1 desc;


select stage, sum(total_laid_off)
from layoffs_staging2
group by stage
order by 2 desc;



select company, sum(percentage_laid_off)
from layoffs_staging2
group by company
order by 2 desc;




select substring(`date`,1, 7) as `MONTH`, sum(total_laid_off)
from layoffs_staging2
where substring(`date`,1, 7) is not null
group by `MONTH`
order by 1 asc;



with rolling_total as
(
select substring(`date`,1, 7) as `MONTH`, sum(total_laid_off) as total_off
from layoffs_staging2
where substring(`date`,1, 7) is not null
group by `MONTH`
order by 1 asc
)
select `MONTH`,total_off
 ,sum(total_off) over(order by `MONTH`)
from rolling_total;




select company, sum(total_laid_off)
from layoffs_staging2
group by company
order by 2 desc;



select company,year(`date`), sum(total_laid_off)
from layoffs_staging2
group by company, YEAR(`date`)
order by 3 desc;


with company_year (company, years, total_laid_off) as 
(
select company,year(`date`), sum(total_laid_off)
from layoffs_staging2
group by company, YEAR(`date`)
), company_year_rank as
(select *,
 dense_rank() over (partition by years order by total_laid_off desc) as ranking
from company_year
where years is not null
)
select *
from company_year_rank
where ranking <= 5
;



































