

EXEC bronze.load_bronze;

USE DataWarehouse;
GO

CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO

IF OBJECT_ID('bronze.cust_info','U')IS NOT NULL
    DROP TABLE bronze.cust_info
GO

CREATE TABLE bronze.cust_info(
cst_id INT,
cst_key NVARCHAR(50),
cst_firstname NVARCHAR(50),
cst_lastname NVARCHAR(50),
cst_marital_status NVARCHAR(50),
cst_gndr NVARCHAR(50),
cst_create_date DATE);


IF OBJECT_ID('bronze.prd_info','U')IS NOT NULL
    DROP TABLE bronze.prd_info
GO
CREATE TABLE bronze.prd_info(
prd_id INT,
prd_key NVARCHAR(50),
prd_nm NVARCHAR(50),
prd_cost INT,
prd_line NVARCHAR(50),
prd_start_dt DATETIME,
prd_end_dt DATETIME);

IF OBJECT_ID('bronze.sales_details','U')IS NOT NULL
    DROP TABLE bronze.sales_details
GO
CREATE TABLE bronze.sales_details(
sls_ord_num NVARCHAR(50),
sls_prd_key NVARCHAR(50),
sls_cust_id INT,
sls_order_dt INT,
sls_ship_dt INT,
sls_due_dt INT,
sls_sales INT,
sls_quantity INT,
sls_price INT);


IF OBJECT_ID('bronze.CUST_AZ12','U')IS NOT NULL
    DROP TABLE bronze.CUST_AZ12
GO
CREATE TABLE bronze.CUST_AZ12(
CID NVARCHAR(50),
BDATE DATE,
GEN NVARCHAR(50));


IF OBJECT_ID('bronze.LOC_A101','U')IS NOT NULL
    DROP TABLE bronze.LOC_A101
GO
CREATE TABLE bronze.LOC_A101(
CID NVARCHAR(50),
CNTRY NVARCHAR(50));


IF OBJECT_ID('bronze.PX_CAT_G1V2','U')IS NOT NULL
    DROP TABLE bronze.PX_CAT_G1V2
GO
CREATE TABLE bronze.PX_CAT_G1V2(
ID NVARCHAR(50),
CAT NVARCHAR(50),
SUBCAT NVARCHAR(50),
MAINTENANCE NVARCHAR(50));



CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
DECLARE @start_time DATETIME, @end_time DATETIME,@batch_start_time DATETIME, @batch_end_time DATETIME;
BEGIN TRY
      SET @batch_start_time = GETDATE();
     PRINT '================================================================';
     PRINT 'Loading Bronze Layer';
     PRINT '================================================================';

SET @start_time = GETDATE();

PRINT '>> Truncating Table:bronze.cust_info';
TRUNCATE TABLE bronze.cust_info;

PRINT '>> Inserting Data Into Table:bronze.cust_info';
BULK INSERT bronze.cust_info
FROM 'C:\Users\Lenovo\OneDrive\Documents\SQL DATA WAREHOUSE PROJECT\datasets\cust_info.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
  
 );

 SET @end_time = GETDATE();
 PRINT '>> Load Duration :' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR)+'seconds';
 PRINT '--------------------------------------------'




 SET @start_time = GETDATE(); 
 PRINT '>> Truncating Table:bronze.prd_info';
 TRUNCATE TABLE bronze.prd_info;

SET DATEFORMAT DMY;

PRINT '>> Inserting Data Into Table:bronze.prd_info';
BULK INSERT bronze.prd_info
FROM 'C:\Users\Lenovo\OneDrive\Documents\SQL DATA WAREHOUSE PROJECT\datasets\prd_info.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
   
 );
  SET @end_time = GETDATE();
 PRINT '>> Load Duration :' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR)+'seconds';
 PRINT '--------------------------------------------'
  


 SET @start_time = GETDATE();
 PRINT '>> Truncating Table:bronze.sales_details';
 TRUNCATE TABLE bronze.sales_details;
 PRINT '>> Inserting Data Into Table:bronze.sales_details';
 BULK INSERT bronze.sales_details
FROM 'C:\Users\Lenovo\OneDrive\Documents\SQL DATA WAREHOUSE PROJECT\datasets\sales_details.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
    
 );


  SET @end_time = GETDATE();
 PRINT '>> Load Duration :' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR)+'seconds';
 PRINT '--------------------------------------------'


 
 SET @start_time = GETDATE();
 PRINT '>> Truncating Table:bronze.CUST_AZ12';
 TRUNCATE TABLE bronze.CUST_AZ12;
 PRINT '>> Inserting Data Into Table:bronze.CUST_AZ12';
 BULK INSERT bronze.CUST_AZ12
FROM 'C:\Users\Lenovo\OneDrive\Documents\SQL DATA WAREHOUSE PROJECT\datasets\CUST_AZ12.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
    
 );

 SET @end_time = GETDATE();
 PRINT '>> Load Duration :' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR)+'seconds';
 PRINT '--------------------------------------------'


 
 SET @start_time = GETDATE(); 
 PRINT '>> Truncating Table:bronze.LOC_A101';
 TRUNCATE TABLE bronze.LOC_A101;
 PRINT '>> Inserting Data Into Table:bronze.LOC_A101';
 BULK INSERT bronze.LOC_A101
FROM 'C:\Users\Lenovo\OneDrive\Documents\SQL DATA WAREHOUSE PROJECT\datasets\LOC_A101.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
    
 );


  SET @end_time = GETDATE();
 PRINT '>> Load Duration :' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR)+'seconds';
 PRINT '--------------------------------------------'

 
 SET @start_time = GETDATE(); 
 PRINT '>> Truncating Table:bronze.PX_CAT_G1V2';
 TRUNCATE TABLE bronze.PX_CAT_G1V2;
 PRINT '>> Inserting Data Into Table:bronze.PX_CAT_G1V2';
 BULK INSERT bronze.PX_CAT_G1V2
FROM 'C:\Users\Lenovo\OneDrive\Documents\SQL DATA WAREHOUSE PROJECT\datasets\PX_CAT_G1V2.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
    
 );

 SET @end_time = GETDATE();
 PRINT '>> Load Duration :' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR)+'seconds';
 PRINT '--------------------------------------------'

 SET @batch_end_time = GETDATE();
 PRINT '================================'
 PRINT 'Loading Bronze Layer is Completed';
 PRINT ' - Total Load Duration : ' + CAST(DATEDIFF( SECOND,@batch_start_time,@batch_end_time) AS NVARCHAR)+ 'seconds';
 PRINT '=================================';

 END TRY 
 BEGIN CATCH
      PRINT '======================================================'
      PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
      PRINT 'ERROR MESSAGE' + ERROR_MESSAGE();
 END CATCH
 END