USE DataWarehouse;
SELECT DISTINCT
ci.cst_gndr,
ca.gen,
CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr   -- CRM is the Master for gender Info
     ELSE COALESCE(ca.gen,'n/a')
END AS new_gen
FROM silver.cust_info as ci
LEFT JOIN silver.cust_az12 ca
ON ci.cst_key = ca.cid
LEFT JOIN silver.loc_a101 la
ON ci.cst_key = la.cid
ORDER BY 1,2;

SELECT * FROM gold.dim_products;

