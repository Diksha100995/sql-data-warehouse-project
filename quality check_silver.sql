-- check For Nulls or Duplicates in Primary Key
-- check the quality of silver
USE DataWarehouse;
GO

SELECT cst_id,COUNT(*) FROM silver.cust_info
GROUP BY cst_id 
HAVING COUNT(*)>1 OR cst_id IS NULL;

-- check the primary key ,and NULL OR Duplicates value, primary key must be unique or not null.

SELECT * FROM silver.cust_info;

SELECT cst_id,COUNT(*) FROM silver.cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;

-- DATA TRANSFORMATION OR DATA CLEANSING 

SELECT * FROM silver.cust_info 
WHERE cst_id = 29466;



SELECT * FROM 
(SELECT * ,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
FROM silver.cust_info)t WHERE flag_last = 1 AND cst_id=29466;

-- check for unwanted spaces

SELECT cst_firstname FROM silver.cust_info
WHERE cst_firstname ! = TRIM(cst_firstname);


SELECT cst_lastname FROM silver.cust_info
WHERE cst_lastname ! = TRIM(cst_lastname);

-- Data Standardization & Consistency

SELECT DISTINCT cst_gndr FROM silver.cust_info;

SELECT * FROM silver.cust_info;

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


-- check For Nulls or Duplicates in Primary Key
-- check the quality of silver

SELECT prd_id,COUNT(*) FROM silver.prd_info
GROUP BY prd_id 
HAVING COUNT(*)>1 OR prd_id IS NULL;

-- Check unwanted spaces 
SELECT * FROM silver.prd_info;
SELECT prd_nm
FROM silver.prd_info
WHERE prd_nm !=TRIM(prd_nm);

SELECT prd_line
FROM silver.prd_info
WHERE prd_line !=TRIM(prd_line);


-- CHECK FOR NULLS OR NEGATIVE NUMBERS

SELECT prd_cost
FROM silver.prd_info
WHERE prd_cost<0 OR prd_cost IS NULL;

-- DATA STANDARDIZATION & CONSISTENCY

SELECT DISTINCT prd_line
FROM silver.prd_info;

-- CHECK FOR INVALID DATE ORDERS

SELECT * FROM silver.prd_info
WHERE prd_end_dt < prd_start_dt;

SELECT * FROM silver.prd_info;

SELECT DISTINCT sls_sales,
sls_quantity, 
sls_price
FROM silver.sales_details
WHERE sls_sales != sls_quantity * sls_price 
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL 
OR sls_sales <=0 OR sls_quantity <=0 OR sls_price <=0
ORDER BY sls_sales,sls_quantity,sls_price;

SELECT * FROM silver.sales_details;


SELECT 
CASE WHEN UPPER(TRIM(GEN)) IN ('F','FEMALE') THEN 'Female'
     WHEN UPPER(TRIM(GEN)) IN ('M','MALE')THEN 'Male'
     ELSE 'n/a'

END AS GEN
FROM silver.CUST_AZ12;

-- DATA STANDARDIZATION & CONSISTENCY

SELECT DISTINCT CNTRY
FROM silver.LOC_A101;

SELECT * FROM silver.LOC_A101;

SELECT * FROM silver.PX_CAT_G1V2;