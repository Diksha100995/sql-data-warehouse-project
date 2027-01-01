
USE DataWarehouse;
GO
-- check For Nulls or Duplicates in Primary Key

SELECT cst_id,COUNT(*) FROM bronze.cust_info
GROUP BY cst_id 
HAVING COUNT(*)>1

-- check the primary key ,and NULL OR Duplicates value, primary key must be unique or not null.

SELECT * FROM bronze.cust_info;

SELECT cst_id,COUNT(*) FROM bronze.cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;

-- DATA TRANSFORMATION OR DATA CLEANSING 

SELECT * FROM bronze.cust_info 
WHERE cst_id = 29466;

-- Assign a unique number to each row in a result set,based on a defined order

SELECT * FROM 
(SELECT * ,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
FROM bronze.cust_info)t WHERE flag_last = 1 AND cst_id=29466;

-- check for unwanted spaces

SELECT cst_firstname FROM bronze.cust_info
WHERE cst_firstname ! = TRIM(cst_firstname);


SELECT cst_lastname FROM bronze.cust_info
WHERE cst_firstname ! = TRIM(cst_lastname);

SELECT cst_id,cst_key,
TRIM(cst_firstname) AS cst_firstname ,
TRIM(cst_lastname) AS cst_lastname ,
cst_marital_status ,cst_create_date,cst_gndr
FROM 
(SELECT * ,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
FROM bronze.cust_info WHERE cst_id IS NOT NULL)t WHERE flag_last = 1;


-- Data Standardization & Consistency

SELECT DISTINCT cst_gndr FROM bronze.cust_info;


-- full name in gender like f - Female ,M - Male and for null put N/A

SELECT cst_id,cst_key,
TRIM(cst_firstname) AS cst_firstname ,
TRIM(cst_lastname) AS cst_lastname ,
CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
     WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
     ELSE 'n/a'
END AS cst_marital_status,
CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
     WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
     ELSE 'n/a'
END cst_gndr,
cst_create_date
FROM 
(SELECT * ,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
FROM bronze.cust_info WHERE cst_id IS NOT NULL)t WHERE flag_last = 1;



-- insert the data in silver table 
INSERT INTO silver.cust_info(cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,cst_create_date)
SELECT cst_id,cst_key,
TRIM(cst_firstname) AS cst_firstname ,
TRIM(cst_lastname) AS cst_lastname ,
CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
     WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
     ELSE 'n/a'
END AS cst_marital_status,
CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
     WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
     ELSE 'n/a'
END cst_gndr,
cst_create_date
FROM 
(SELECT * ,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
FROM bronze.cust_info WHERE cst_id IS NOT NULL)t WHERE flag_last = 1;


-- clean data for second table 
SELECT * FROM bronze.prd_info;

SELECT prd_id,prd_key,prd_nm,prd_cost,prd_line,prd_start_dt,prd_end_dt FROM bronze.prd_info;

-- Check Duplicates

Select prd_id ,COUNT(*) FROM bronze.prd_info
GROUP BY prd_id 
HAVING COUNT(*) > 1 OR prd_id IS  NULL;

-- FILTERS OUT UNMATCHED DATA AFTER APPLYING TRANSFORMATION 

SELECT prd_id,prd_key,REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS Cat_id,prd_nm,prd_cost,prd_line,prd_start_dt,prd_end_dt
FROM bronze.prd_info
WHERE REPLACE(SUBSTRING(prd_key,1,5),'-','_') NOT IN 
(SELECT DISTINCT ID FROM bronze.PX_CAT_G1V2);

SELECT DISTINCT ID FROM bronze.PX_CAT_G1V2;


SELECT prd_id,prd_key,REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS Cat_id,
SUBSTRING(prd_key ,7,LEN(prd_key)) AS prd_key,prd_nm,COALESCE(prd_cost,0) AS prd_cost,prd_line,prd_start_dt,prd_end_dt
FROM bronze.prd_info;

-- OR 


SELECT prd_id,prd_key,REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS Cat_id,
SUBSTRING(prd_key ,7,LEN(prd_key)) AS prd_key,prd_nm,ISNULL(prd_cost,0)AS prd_cost,prd_line,prd_start_dt,prd_end_dt
FROM bronze.prd_info;


SELECT * FROM bronze.sales_details;


-- Check Unwanted Spaces 
SELECT prd_nm
FROM bronze.prd_info WHERE prd_nm =TRIM(prd_nm);

-- Check for NULLs or Negative Numbers

SELECT * FROM bronze.prd_info;
SELECT prd_cost FROM bronze.prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- insert the or load the data by using path 

TRUNCATE TABLE bronze.PX_CAT_G1V2;

BULK INSERT bronze.PX_CAT_G1V2
FROM 'C:\Users\Lenovo\OneDrive\Documents\SQL DATA WAREHOUSE PROJECT\datasets\PX_CAT_G1V2.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);

-- Data Standardization & Consistency 

SELECT DISTINCT prd_line FROM bronze.prd_info;

-- using abbrevations value

SELECT prd_id,prd_key,REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS Cat_id,
SUBSTRING(prd_key ,7,LEN(prd_key)) AS prd_key,prd_nm,
ISNULL(prd_cost,0)AS prd_cost,                                            -- Data Transformation Handling Missing Value
CASE WHEN UPPER(TRIM(prd_line)) ='M' THEN 'Mountain'                     -- Data normalization
     WHEN UPPER(TRIM(prd_line)) ='R' THEN 'Road'
     WHEN UPPER(TRIM(prd_line)) ='S' THEN 'Other Sales'
     WHEN UPPER(TRIM(prd_line)) ='T' THEN 'Touring'
     ELSE 'n/a'
END AS prd_line,
prd_start_dt,
prd_end_dt
FROM bronze.prd_info;

-- Check for invalid Date Orders

SELECT * FROM bronze.prd_info
WHERE prd_end_dt < prd_start_dt;

SELECT prd_id,prd_key,prd_nm,prd_start_dt,prd_end_dt,
LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt )-1 AS prd_end_dt_test
FROM bronze.prd_info
WHERE prd_key IN ('AC-HE-HL-U509-R','AC-HE-HL-U509');


INSERT INTO silver.prd_info(
prd_id,
cat_id,
prd_key,
prd_nm,
prd_cost,
prd_line,
prd_start_dt,
prd_end_dt
)

SELECT prd_id,REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS cat_id,
SUBSTRING(prd_key ,7,LEN(prd_key)) AS prd_key,prd_nm,ISNULL(prd_cost,0)AS prd_cost,
CASE WHEN UPPER(TRIM(prd_line)) ='M' THEN 'Mountain'
     WHEN UPPER(TRIM(prd_line)) ='R' THEN 'Road'
     WHEN UPPER(TRIM(prd_line)) ='S' THEN 'Other Sales'
     WHEN UPPER(TRIM(prd_line)) ='T' THEN 'Touring'
     ELSE 'n/a'
END AS prd_line,
CAST(prd_start_dt AS DATE) AS prd_start_dt,                                                     -- Data typecasting
CAST(LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt )-1 AS DATE) AS prd_end_dt   -- Calculate end date as one day before the next start date 
FROM bronze.prd_info;

-- to remove the 00:00:00:00 we use CAST


-- sales_details build silver table clean & Load

SELECT * FROM bronze.sales_details;

SELECT sls_ord_num,sls_prd_key,sls_cust_id,sls_order_dt,sls_ship_dt,sls_due_dt,sls_sales,sls_quantity,sls_price
FROM bronze.sales_details
;

-- Check For Invalid Dates

SELECT sls_order_dt FROM bronze.sales_details
WHERE sls_order_dt <= 0;

SELECT NULLIF(sls_order_dt,0)sls_order_dt 
FROM bronze.sales_details
WHERE sls_order_dt <= 0 OR LEN(sls_order_dt) != 8;

SELECT * FROM bronze.sales_details 
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt
;


INSERT INTO silver.sales_details(
sls_ord_num,
sls_prd_key,
sls_cust_id,
sls_order_dt,
sls_ship_dt,
sls_due_dt,
sls_sales,
sls_quantity,
sls_price 
)
SELECT sls_ord_num,sls_prd_key,sls_cust_id,
CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
     ELSE CAST(CAST(sls_order_dt AS VARCHAR)AS DATE)
END AS sls_order_dt,

CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
     ELSE CAST(CAST(sls_ship_dt AS VARCHAR)AS DATE)
END AS sls_ship_dt,

CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
     ELSE CAST(CAST(sls_due_dt AS VARCHAR)AS DATE)
END AS sls_due_dt,

CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity* ABS(sls_price)
     THEN sls_quantity * ABS(sls_price)
     ELSE sls_sales
END AS sls_sales,
sls_quantity,

CASE WHEN sls_price IS NULL OR sls_price <=0 
     THEN sls_sales / NULLIF(sls_quantity,0)
    ELSE sls_price
END AS sls_price
FROM bronze.sales_details;



-- Business Rules
-- Sales = Quantity * Price
-- Negative ,Zeros,Nulls are Not Allowed

SELECT DISTINCT sls_sales AS Old_sls_sales,
sls_quantity, 
sls_price AS Old_sls_price,
CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity* ABS(sls_price)
     THEN sls_quantity * ABS(sls_price)
   ELSE sls_sales
END AS sls_sales,

CASE WHEN sls_price IS NULL OR sls_price <=0 
     THEN sls_sales / NULLIF(sls_quantity,0)
    ELSE sls_price
END AS sls_price
FROM bronze.sales_details;



SELECT* FROM bronze.sales_details
WHERE sls_sales != sls_quantity * sls_price 
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL 
OR sls_sales <=0 OR sls_quantity <=0 OR sls_price <=0
ORDER BY sls_sales,sls_quantity,sls_price;

SELECT *FROM bronze.CUST_AZ12;


INSERT INTO silver.CUST_AZ12(CID,BDATE,GEN)
SELECT 
CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
     ELSE CID
END AS CID,
CASE WHEN BDATE > GETDATE() THEN NULL  -- IF birthdate is greater then current date then null
     ELSE BDATE
END AS BDATE,

CASE WHEN UPPER(TRIM(GEN)) IN ('F','FEMALE') THEN 'Female'
     WHEN UPPER(TRIM(GEN)) IN ('M','MALE')THEN 'Male'
     ELSE 'n/a'

END AS GEN
FROM bronze.CUST_AZ12;


-- Data Standardization & Consistency

SELECT DISTINCT GEN ,
CASE WHEN UPPER(TRIM(GEN)) IN ('F','FEMALE') THEN 'Female'
     WHEN UPPER(TRIM(GEN)) IN ('M','MALE')THEN 'Male'
     ELSE 'n/a'

END AS BDATE
FROM bronze.CUST_AZ12;




INSERT INTO silver.LOC_A101
(CID,CNTRY)
SELECT REPLACE(CID,'-','')CID,
CASE WHEN TRIM(CNTRY) = 'DE' THEN 'Germany'
     WHEN TRIM(CNTRY) IN ('US','USA') THEN 'United States'
     WHEN TRIM(CNTRY) = '' OR CNTRY IS NULL THEN 'n/a'
     ELSE TRIM(CNTRY)
END AS CNTRY
FROM bronze.LOC_A101;


-- DATA STANDARDIZATION & CONSISTENCY


SELECT 
CASE WHEN TRIM(CNTRY) = 'DE' THEN 'Germany'
     WHEN TRIM(CNTRY) IN ('US','USA') THEN 'United States'
     WHEN TRIM(CNTRY) = '' OR CNTRY IS NULL THEN 'n/a'
     ELSE TRIM(CNTRY)
END AS CNTRY
FROM bronze.LOC_A101;


SELECT * FROM silver.LOC_A101;



SELECT * FROM bronze.PX_CAT_G1V2;
EXEC bronze.load_bronze;

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE '%PX%';

-- CHECK UNWANTED SPACES

INSERT INTO silver.PX_CAT_G1V2( 
ID,CAT,SUBCAT,MAINTENANCE)
SELECT
 ID,CAT,SUBCAT,MAINTENANCE FROM bronze.PX_CAT_G1V2;

SELECT * FROM bronze.PX_CAT_G1V2
WHERE CAT!= TRIM(CAT) OR SUBCAT !=TRIM(SUBCAT) OR MAINTENANCE != TRIM(MAINTENANCE);

-- DATA STANDARDIZATION & CONSISTENCY

SELECT DISTINCT
CAT FROM bronze.PX_CAT_G1V2;
SELECT DISTINCT
MAINTENANCE FROM bronze.PX_CAT_G1V2;





