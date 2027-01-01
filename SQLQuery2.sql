USE DataWarehouse ;
GO
EXEC bronze.load_bronze;

EXEC silver.load_silver;

SELECT name FROM sys.procedures WHERE SCHEMA_NAME(schema_id) = 'silver';
