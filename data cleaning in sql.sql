select * 
from layoffs;
-- 1.remove duplicates
-- 2.standardize data
-- 3.null values
-- 4.remove any col

create table layoffs_staging
like layoffs;

insert into layoffs_staging
select *
from layoffs;
select * 
from layoffs_staging;

-- 1.remove duplicates
with duplicate_cte as
(
select *,
ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)
as row_num from
layoffs_staging
)
select *
from duplicate_cte
where row_num > 1;

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * 
from layoffs_staging2;

insert into layoffs_staging2
select *,
ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)
as row_num from
layoffs_staging;

select *
from layoffs_staging2
where row_num > 1;

set SQL_SAFE_UPDATES=0;
delete 
from layoffs_staging2
where row_num > 1;

select *
from layoffs_staging2
where row_num > 1;

-- STANDARDIZE

SELECT company,TRIM(company)
from layoffs_staging2;

update layoffs_staging2
set company=TRIM(company);
select *
from layoffs_staging2
where industry like 'Crypto%';

UPDATE layoffs_staging2
set industry='crypto'
where industry like'Crypto%';

update layoffs_staging
set country=trim(trailing '.' from country)
where country like 'United States%';

update layoffs_staging
set `date`=STR_TO_DATE(`date`,'%m/%d/%Y');

select `date`
from layoffs_staging2;

alter table layoffs_staging2
modify column `date` DATE;

update layoffs_staging2
set industry=null
where industry='';
select *
from layoffs_staging2
where total_laid_off is null;


SELECT *
from layoffs_staging2 t1
join layoffs_staging2 t2
     on t1.company=t2.company
where (t1.industry is null )
and t2.industry is not null;

update layoffs_staging2 t1
join layoffs_staging2 t2
	 on t1.company=t2.company
set t1.industry=t2.industry
where t1.industry is null
and t2.industry is not null;


select *
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

delete
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

SELECT *
from layoffs_staging2;

ALTER TABLE layoffs_staging2
drop column row_num;