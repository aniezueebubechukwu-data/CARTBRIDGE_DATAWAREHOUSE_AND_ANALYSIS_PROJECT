
/************************************************************************************
SCRIPT NAME:	SILVER LAYER - FULL DDL AND TRANSFORMATION LOAD

DESCRIPTION:	CREATE SILVER TABLE AND STORE PROCEDURE TO CLEAN AND 
				LOAD BRONZE WEBSITE ORDERS AND MOBILE APP ORDERS
SOURCE TABLE:	bronze.website_orders, bronze.mobile_app_transactions

TARGET TABLE:	silver.website_orders, silver.mobile_app_transactions
*************************************************************************************/

---------------------------------------------------------------------------------------
--silver.website_orders DDL
---------------------------------------------------------------------------------------

USE CartBridgeDW
GO


IF OBJECT_ID('silver.website_orders', 'U') IS NOT NULL
	DROP TABLE silver.website_orders
GO

CREATE TABLE silver.website_orders(
    silver_id             INT IDENTITY(1,1)   NOT NULL,
    order_id              NVARCHAR(20)        NOT NULL,
    order_date            DATE                NULL,
    order_date_raw        NVARCHAR(50)        NULL,
    customer_email        NVARCHAR(255)       NULL,
    customer_name         NVARCHAR(255)       NULL,
    product_id            NVARCHAR(20)        NULL,
    product_name          NVARCHAR(255)       NULL,
    category              NVARCHAR(100)       NULL,
    quantity              INT                 NULL,
    unit_price            DECIMAL(10,2)       NULL,
    discount              DECIMAL(10,2)       NULL,
    shipping_cost         DECIMAL(10,2)       NULL,
    total_amount          DECIMAL(10,2)       NULL,
    is_negative_price     BIT                 NOT NULL DEFAULT 0,
    is_total_mismatch     BIT                 NOT NULL DEFAULT 0,
    order_status          NVARCHAR(50)        NULL,
    payment_method        NVARCHAR(100)       NULL,
    shipping_address      NVARCHAR(500)       NULL,
    country               NVARCHAR(100)       NULL,
    currency              NVARCHAR(10)        NULL,
    dwh_load_timestamp    DATETIME            NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_silver_website_orders PRIMARY KEY (silver_id)
);
GO


---------------------------------------------------------------------------------------
--silver.mobile_app_transactions DDL
---------------------------------------------------------------------------------------

IF OBJECT_ID('silver.mobile_app_transactions', 'U') IS NOT NULL
	DROP TABLE silver.mobile_app_transactions

CREATE TABLE silver.mobile_app_transactions (
    silver_id                  INT IDENTITY(1,1)   NOT NULL,
    transaction_id             NVARCHAR(50)        NOT NULL,
    transaction_timestamp      DATETIME            NULL,
    transaction_timestamp_raw  NVARCHAR(50)        NULL,
    user_id                    NVARCHAR(50)        NULL,
    user_email                 NVARCHAR(255)       NULL,
    item_code                  NVARCHAR(20)        NULL,
    item_description           NVARCHAR(255)       NULL,
    item_category              NVARCHAR(100)       NULL,
    qty                        INT                 NULL,
    price                      DECIMAL(10,2)       NULL,
    delivery_fee               DECIMAL(10,2)       NULL,
    gross_total                DECIMAL(10,2)       NULL,
    is_negative_price          BIT                 NOT NULL DEFAULT 0,
    is_total_mismatch          BIT                 NOT NULL DEFAULT 0,
    promo_code                 NVARCHAR(50)        NULL,
    delivery_status            NVARCHAR(50)        NULL,
    payment_type               NVARCHAR(100)       NULL,
    device_type                NVARCHAR(20)        NULL,
    app_version                NVARCHAR(20)        NULL,
    region                     NVARCHAR(100)       NULL,
    currency_code              NVARCHAR(10)        NULL,
    dwh_load_timestamp         DATETIME            NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_silver_mobile_app_transactions PRIMARY KEY (silver_id)
);
GO

----------------------------------------------------------
-- PROCEDURE 1: silver.load_silver_website_orders
-------------------------------------------------------------


CREATE OR ALTER PROCEDURE silver.load_silver_website_orders
AS
BEGIN
        DECLARE
        @start_time DATETIME,
        @end_time DATETIME,
        @batch_start_time DATETIME,
        @batch_end_time DATETIME

        BEGIN TRY
            PRINT'LOADING SILVER LAYER'
            SET NOCOUNT ON
            SET @batch_start_time = GETDATE();
            PRINT'batch_start_time' + CONVERT(NVARCHAR,@batch_start_time, 120 )

            SET @start_time = GETDATE();
            PRINT'Loading silver.website_orders table'

            --TRUNCATING silver.website_orders table
            TRUNCATE TABLE silver.website_orders; 

            --INSERTING CLEANED DATA INTO: silver.website_orders table
            WITH normalized AS 
                (SELECT
                bw.order_id,
       
                --DATE NORMALIZATION
                TRY_CAST(
                CASE
                    WHEN bw.order_date LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]%' 
                    THEN bw.order_date
                    WHEN bw.order_date LIKE '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]%' 
                    THEN REPLACE(bw.order_date, '/','-')
                    WHEN bw.order_date LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' 
                    THEN SUBSTRING(bw.order_date,7,4)+'-' --SUBSTRING( the start position of extraction, len of extraction)
                         +SUBSTRING(bw.order_date,1,2)+'-'
                         +SUBSTRING(bw.order_date,4,2)    
                    WHEN bw.order_date LIKE '[0-9][0-9]-[A-Z][a-z][a-z]-[0-9][0-9][0-9][0-9]%' 
                    THEN TRY_CONVERT(NVARCHAR, TRY_CONVERT(DATE,bw.order_date,106),23)
                    WHEN bw.order_date LIKE '[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]%' 
                    THEN SUBSTRING(bw.order_date,7,4)+'-'
                         +SUBSTRING(bw.order_date,4,2)+'-'
                         +SUBSTRING(bw.order_date,1,2)
                    ELSE NULL
                END AS DATE )                                                                  AS order_date,
                
                bw.order_date                                                                  AS order_date_raw,

         
                --STANDARDIZING CUSTOMER & CUSTOMER EMAIL FIELD
                LOWER(TRIM(bw.customer_email))                                                 AS customer_email,
                ISNULL(NULLIF(TRIM(customer_name),''),'unknown')                               AS customer_name, --NULLIF(WHEN CUSTOMER_NAME IS EMPTY) THE RESULT IS NULL AND WHEN IS NULL IT SHLD BE UNKOWN 
                
       
                --STANDARDIZING PRODUCT_ID, PRODUCT_NAME, CATEGORY 
                'PROD-'+ RIGHT('000'+
                               CASE 
                                    WHEN bw.product_id LIKE '%-%' -- identify any product id with the symbol  -
                                    THEN SUBSTRING(bw.product_id,CHARINDEX('-',bw.product_id)+1,LEN(bw.product_id))     --extract all numbers after the -
                                    WHEN UPPER(bw.product_id) LIKE 'PROD[0-9]%'
                                    THEN SUBSTRING(bw.product_id,5,LEN(bw.product_id))
                                    WHEN UPPER(bw.product_id) LIKE 'P[0-9]%'
                                    THEN SUBSTRING(bw.product_id,2,LEN(bw.product_id))
                                    ELSE bw.product_id
                               END   ,3)                                                       AS product_id_normalized,  --the RIGHT(THE TEXT, LAST 3 TEXT VALUE) 
                                       
                  TRIM(bw.product_name)                                                        AS product_name,
                  TRIM(bw.category)                                                            AS category,
                        

                --NUMERICS
                    TRY_CAST(bw.quantity  AS INT)                                                 AS quantity,                           
                    TRY_CAST(bw.unit_price AS DECIMAL(10,2))                                      AS unit_price,
                    ISNULL(TRY_CAST(bw.discount   AS DECIMAL(10,2)),0.00)                         AS discount,
                    ISNULL(TRY_CAST(bw.shipping_cost  AS DECIMAL(10,2)),0.00)                     AS shipping_cost,
                    TRY_CAST(bw.total_amount   AS DECIMAL(10,2))                                  AS total_amount,

                 --FLAGS
                    CASE 
                        WHEN TRY_CAST(bw.unit_price AS DECIMAL(10,2)) <0
                        THEN 1 ELSE 0
                        END                                                                    AS is_negative_price,

                    CASE 
                        WHEN ABS(ISNULL(TRY_CAST(bw.total_amount AS decimal(10,2)),0.00)
                             - ABS(ISNULL(TRY_CAST(bw.unit_price AS decimal(10,2)),0.00)
                             * ISNULL(TRY_CAST(bw.quantity AS INT),0)
                             + ISNULL(TRY_CAST(bw.shipping_cost AS decimal(10,2)),0.00)
                             - ISNULL(TRY_CAST(bw.discount AS decimal(10,2)),0.00))) >0.01
                        THEN 1
                        ELSE 0
                    END                                                                         AS is_total_mismatch,

                    --ORDER_STATUS NORMALIZATION
                    CASE UPPER(TRIM(bw.order_status))
                        WHEN 'COMPLETED'    THEN 'Completed'
                        WHEN 'COMPLETE'     THEN 'Completed'
                        WHEN 'SUCCESS'      THEN 'Completed'
                        WHEN 'SHIPPED'      THEN 'Shipped'
                        WHEN 'DISPATCHED'   THEN 'Shipped'
                        WHEN 'IN PROGRESS'  THEN 'Shipped'
                        WHEN 'RETURNED'     THEN 'Returned'
                        WHEN 'DELIVERED'    THEN 'Delivered'
                        WHEN 'CANCELLED'    THEN 'Cancelled'
                        WHEN 'CANCELED'     THEN 'Cancelled'
                        WHEN 'PENDING'     THEN 'Pending'
                        ELSE 'Unknown'
                    END                                                                            AS  order_status,

                    --PAYMENT_METHOD
                    TRIM(bw.payment_method)                                                        AS  payment_method,
                    ISNULL(NULLIF(TRIM(bw.shipping_address), ''),'Not provided')                   AS  shipping_address,
                    TRIM(bw.country)                                                               AS  country,

                    CASE 
                        WHEN UPPER(TRIM(bw.currency)) IN ('$', 'USD')  THEN 'USD'
                        WHEN UPPER(TRIM(bw.currency)) LIKE '%P%'
                             OR UPPER(TRIM(bw.currency)) LIKE '%£%'
                             OR UPPER(TRIM(bw.currency)) LIKE '%GB%'
                             THEN 'GBP'
                        WHEN UPPER(TRIM(bw.currency)) LIKE '%€%'
                             OR UPPER(TRIM(bw.currency)) LIKE '%EUR%'
                             OR UPPER(TRIM(bw.currency)) LIKE '%Ô%'
                             THEN 'EUR'
                        WHEN UPPER(TRIM(bw.currency)) IS NULL
                             OR UPPER(TRIM(bw.currency)) = ''
                             THEN 'Unknown'
                       ELSE 'Unknown'

                    END                                                                             AS currency               
                    
                FROM bronze.website_orders bw
                WHERE bw.order_id IS NOT NULL
                ),
        --CTE2: DEDUPLICATE AFTER NORMALIZATION 

            deduped AS(
                SELECT *,
                ROW_NUMBER() OVER (PARTITION BY order_id, product_id_normalized,order_date  ORDER BY order_id) AS rn
                FROM normalized
            )

            INSERT INTO silver.website_orders(
            
            order_id,
            order_date,
            order_date_raw,
            customer_email,
            customer_name,
            product_id,
            product_name,
            category,
            quantity,
            unit_price,
            discount,
            shipping_cost,
            total_amount,
            is_negative_price,
            is_total_mismatch,
            order_status,
            payment_method,
            shipping_address,
            country,
            currency
            )

            SELECT 
                 order_id,
                 order_date,
                 order_date_raw,
                 customer_email,
                 customer_name,
                 product_id_normalized,
                 product_name,
                 category,
                 quantity,
                 unit_price,
                 discount,
                 shipping_cost,
                 total_amount,
                 is_negative_price,
                 is_total_mismatch,
                 order_status,
                 payment_method,
                 shipping_address,
                 country,
                 currency
            FROM deduped
            WHERE rn=1
            
            SET NOCOUNT ON;
            SET @end_time = GETDATE();

            PRINT ' >> Load Duration: '
              + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR)
              + ' seconds';
            PRINT ' >> -------------------------------------------------';
            PRINT '';

            SET @batch_end_time = GETDATE();

            PRINT '======================================================================';
            PRINT 'SILVER LAYER LOADED SUCCESSFULLY';
            PRINT 'Batch End Time  : ' + CONVERT(NVARCHAR, @batch_end_time, 120);
            PRINT 'Total Duration  : '
              + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR)
              + ' seconds';
            PRINT '======================================================================';

      END TRY        
            
      BEGIN CATCH
        PRINT '======================================================================';
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';
        PRINT 'ERROR MESSAGE : ' + ERROR_MESSAGE();
        PRINT 'ERROR NUMBER  : ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'ERROR LINE    : ' + CAST(ERROR_LINE() AS NVARCHAR);
        PRINT '======================================================================';
        THROW;
    END CATCH
END;
GO      
            
  

----------------------------------------------------------
-- PROCEDURE 2: silver.mobile_app_transactions
-------------------------------------------------------------

CREATE OR ALTER PROCEDURE silver.load_silver_mobile_app_transactions
AS
BEGIN
        DECLARE
        @start_time DATETIME,
        @end_time DATETIME,
        @batch_start_time DATETIME,
        @batch_end_time DATETIME

        BEGIN TRY
            PRINT'LOADING SILVER LAYER'
            SET NOCOUNT ON
            SET @batch_start_time = GETDATE();
            PRINT'batch_start_time' + CONVERT(NVARCHAR,@batch_start_time, 120 )

            SET @start_time = GETDATE();
            PRINT'Loading silver.mobile_app_transactions'

            --TRUNCATING silver.website_orders table
            TRUNCATE TABLE silver.mobile_app_transactions; 

            --INSERTING CLEANED DATA INTO: silver.website_orders table
            WITH normalized AS 
                (SELECT
                bw.transaction_id,
                
       
                --DATE NORMALIZATION
                /*
                Unix timestamp
                MM/DD/YYYY HH:MM:SS
                MM/D/YYYY HH:MM             
                M/D/YYYY HH:MM
                M/DD/YYYY HH:MM
                YYYY-MM-DD HH:MM:SS*/

                CASE 
                   WHEN bw.transaction_timestamp LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T%' 
                   THEN TRY_CAST(REPLACE(bw.transaction_timestamp, 'T', ' ') AS DATETIME)
                   WHEN bw.transaction_timestamp LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%'
                   THEN TRY_CAST(
                                SUBSTRING(bw.transaction_timestamp, 7, 4)+'-'
                                +SUBSTRING(bw.transaction_timestamp, 1, 2)+'-'
                                +SUBSTRING(bw.transaction_timestamp, 4, 2)
                              AS DATETIME)
                   WHEN bw.transaction_timestamp LIKE '[0-9][0-9]/[0-9]/[0-9][0-9][0-9][0-9]%'
                   THEN TRY_CAST(CONVERT(NVARCHAR,bw.transaction_timestamp,101 ) AS DATETIME)
                   WHEN bw.transaction_timestamp LIKE '[0-9]/[0-9]/[0-9][0-9][0-9][0-9]%'
                   THEN TRY_CAST(CONVERT(NVARCHAR,bw.transaction_timestamp,101 ) AS DATETIME)
                   WHEN bw.transaction_timestamp LIKE '[0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%'
                   THEN TRY_CAST(CONVERT(NVARCHAR,bw.transaction_timestamp,101 ) AS DATETIME)
                   WHEN TRY_CAST(bw.transaction_timestamp AS BIGINT) IS NOT NULL
                   THEN DATEADD(SECOND, TRY_CAST(bw.transaction_timestamp AS BIGINT),'1970-01-01 00:00:00')
                   ELSE NULL
                   END                                                                                    AS transaction_timestamp,
                    
                    
                   bw.transaction_timestamp                                                               AS transaction_timestamp_raw,

                   --USER INFORAMTION 
                   TRIM(bw.user_id)                                                                       AS user_id,

                   ISNULL(NULLIF(LOWER(TRIM(bw.user_email)), ''), 'Guest')                                AS user_email,

                   --item information 
                   /*
                   MOB-PROD-
                   APP_
                   APP-
                   M
                   */
                   --ITEM CODE
                   'PROD-' + RIGHT('000'+ 
                   
                             CASE 
                                WHEN UPPER(bw.item_code) LIKE'MOB-PROD-%'
                                THEN SUBSTRING(bw.item_code, LEN('MOB-PROD-')+1,LEN(bw.item_code))
                                WHEN UPPER(bw.item_code) LIKE'APP-[0-9]%'
                                THEN SUBSTRING(bw.item_code, CHARINDEX('-', bw.item_code)+1,LEN(bw.item_code))
                                WHEN UPPER(bw.item_code) LIKE'APP_[0-9]%'
                                THEN SUBSTRING(bw.item_code, CHARINDEX('_', bw.item_code)+1,LEN(bw.item_code))
                                WHEN UPPER(bw.item_code) LIKE'M[0-9]%'
                                THEN SUBSTRING(bw.item_code, 1,LEN(bw.item_code))
                                ELSE bw.item_code                                                             
                             END   ,3)                                                                     AS item_code_normalized,

                   --ITEM DESCRIPTION
                   ISNULL(NULLIF(TRIM(bw.item_description),''),'No description')                           AS item_description,

                   --ITEM CATEGORY
                    
                 CASE TRIM(bw.item_category)
                    WHEN 'TECH'          THEN 'Electronics'
                    WHEN 'TECHNOLOGY'    THEN 'Electronics'
                    WHEN 'ELECTR.'       THEN 'Electronics'
                    WHEN 'ELECTRONICS'   THEN 'Electronics'
                    WHEN 'APPAREL'       THEN 'Fashion'
                    WHEN 'CLOTHING'      THEN 'Fashion'
                    WHEN 'FASHION'       THEN 'Fashion'
                    WHEN 'HOME'          THEN 'Home & Kitchen'
                    WHEN 'H&K'           THEN 'Home & Kitchen'
                    WHEN 'KITCHEN'       THEN 'Home & Kitchen'
                    WHEN 'HOME & KITCHEN'THEN 'Home & Kitchen'
                    WHEN 'SPORTS'        THEN 'Sports'
                    WHEN 'SPORT'         THEN 'Sports'
                    WHEN 'FITNESS'       THEN 'Sports'
                    WHEN 'OUTDOORS'      THEN 'Sports'
                    WHEN 'BOOKS'         THEN 'Books'
                    WHEN 'MEDIA'         THEN 'Books'
                    WHEN 'LIT'           THEN 'Books'
                    WHEN 'READING'       THEN 'Books'
                    WHEN 'BEAUTY'        THEN 'Beauty'
                    WHEN 'PERSONAL_CARE' THEN 'Beauty'
                    WHEN 'PERSONAL CARE' THEN 'Beauty'
                    WHEN 'COSMETICS'     THEN 'Beauty'
                    ELSE 'Unknown'
                END                                                                             AS item_category,
                

                --METRICS
                ISNULL(TRY_CAST(bw.qty AS INT),0)                                                AS qty,
                ISNULL(TRY_CAST(bw.price AS DECIMAL(10,2)),0.00)                                 AS price,
                ISNULL(TRY_CAST(bw.delivery_fee AS DECIMAL(10,2)),0.00)                          AS delivery_fee,
                ISNULL(TRY_CAST(bw.gross_total AS DECIMAL(10,2)),0.00)                           AS gross_total,

                --FLAG TOTAL MISMATCH
                CASE 
                   WHEN ABS(ISNULL(TRY_CAST(bw.gross_total AS decimal(10,2)),0.00)
                             - ABS(ISNULL(TRY_CAST(bw.price AS decimal(10,2)),0.00)
                             * ISNULL(TRY_CAST(bw.qty AS INT),0)
                             + ISNULL(TRY_CAST(bw.delivery_fee AS decimal(10,2)),0.00)
                             )) >0.01
                   THEN 1
                   ELSE 0
                END                                                                             AS is_total_mismatch,

               CASE 
                   WHEN TRY_CAST(bw.price AS DECIMAL(10,2)) <0
                   THEN 1 ELSE 0
               END                                                                             AS is_negative_price,
               
               REPLACE(REPLACE(REPLACE(UPPER(TRIM(promo_code)),'_',''),'-',''),'%',''))        AS promo_code,

     


                /* DELIVERY STATUS: 6 encoded ? 5 canonical */
                CASE UPPER(TRIM(bw.delivery_status))
                    WHEN 'DLV'  THEN 'Delivered'
                    WHEN 'SHIP' THEN 'Shipped'
                    WHEN 'PEND' THEN 'Pending'
                    WHEN 'PROC' THEN 'Pending'
                    WHEN 'CANC' THEN 'Cancelled'
                    WHEN 'RET'  THEN 'Returned'
                    ELSE 'Unknown'
                END                                                     AS delivery_status,

                TRIM(bw.payment_type)                                    AS payment_type,

                /* DEVICE TYPE: 4 variants ? 2 canonical */
                CASE UPPER(TRIM(bw.device_type))
                    WHEN 'ANDROID' THEN 'Android'
                    WHEN 'IOS'     THEN 'iOS'
                    WHEN 'IPHONE'  THEN 'iOS'
                    WHEN 'IPAD'    THEN 'iOS'
                    ELSE 'Unknown'
                END                                                     AS device_type,

                TRIM(bw.app_version)                                     AS app_version,
                TRIM(bw.region)                                          AS region,

                /* currency_code */
                CASE
                    WHEN UPPER(TRIM(bw.currency_code)) IN ('USD', '$') OR region IN ('United States') THEN 'USD'

                    WHEN UPPER(TRIM(bw.currency_code)) LIKE '%P%'
                         OR UPPER(TRIM(bw.currency_code)) LIKE '%£%'
                         OR UPPER(TRIM(bw.currency_code)) LIKE '%GB%'
                         OR region IN ('United Kingdom')
                    THEN 'GBP'

                    WHEN UPPER(TRIM(bw.currency_code)) LIKE '%EUR%'
                         OR UPPER(TRIM(bw.currency_code)) LIKE '%€%'
                         OR UPPER(TRIM(bw.currency_code)) LIKE '%Ô%'
                         OR region IN ('France','Germany')
                    THEN 'EUR'

                    WHEN bw.currency_code IS NULL
                         OR TRIM(bw.currency_code) = ''
                    THEN 'Unknown'

                    ELSE 'Unknown'
                END                                                   AS currency_code

           FROM bronze.mobile_app_transactions bw
           WHERE bw.transaction_id IS NOT NULL ),

           --CTE 2: DEDUPLICATING bronze.mobile_app_transactions bw
           deduped AS (
                SELECT *,
                ROW_NUMBER() OVER (PARTITION BY transaction_id, item_code_normalized ORDER BY transaction_id ) AS rn
                FROM normalized
           
                )

           INSERT INTO silver.mobile_app_transactions(
                  transaction_id,             
                  transaction_timestamp,     
                  transaction_timestamp_raw, 
                  user_id,                    
                  user_email,                
                  item_code,                  
                  item_description,          
                  item_category,              
                  qty,                        
                  price,                      
                  delivery_fee,               
                  gross_total,
                  is_negative_price,
                  is_total_mismatch,          
                  promo_code,                 
                  delivery_status,            
                  payment_type,               
                  device_type,                
                  app_version,                
                  region,                     
                  currency_code              
                  )


           SELECT      
                transaction_id,             
                  transaction_timestamp,     
                  transaction_timestamp_raw, 
                  user_id,                    
                  user_email,                
                  item_code_normalized,                  
                  item_description,          
                  item_category,              
                  qty,                        
                  price,                      
                  delivery_fee,               
                  gross_total,
                  is_negative_price,
                  is_total_mismatch,          
                  promo_code,                 
                  delivery_status,            
                  payment_type,               
                  device_type,                
                  app_version,                
                  region,                     
                  currency_code 
           FROM deduped
           WHERE rn = 1
            
            SET NOCOUNT ON;
            SET @end_time = GETDATE();

            PRINT ' >> Load Duration: '
              + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR)
              + ' seconds';
            PRINT ' >> -------------------------------------------------';
            PRINT '';

            SET @batch_end_time = GETDATE();

            PRINT '======================================================================';
            PRINT 'SILVER LAYER LOADED SUCCESSFULLY';
            PRINT 'Batch End Time  : ' + CONVERT(NVARCHAR, @batch_end_time, 120);
            PRINT 'Total Duration  : '
              + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR)
              + ' seconds';
            PRINT '======================================================================';

      END TRY        
            
      BEGIN CATCH
        PRINT '======================================================================';
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';
        PRINT 'ERROR MESSAGE : ' + ERROR_MESSAGE();
        PRINT 'ERROR NUMBER  : ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'ERROR LINE    : ' + CAST(ERROR_LINE() AS NVARCHAR);
        PRINT '======================================================================';
        THROW;
    END CATCH
END;
GO      

  
--EXECUTE BOTH
EXEC silver.load_silver_website_orders
EXEC silver.load_silver_mobile_app_transactions
 
            
SELECT 
COUNT(*) as count_value,
order_id,
product_id
FROM silver.website_orders
GROUP BY  order_id, product_id
HAVING COUNT(*) >2


SELECT *
FROM silver.mobile_app_transactions


SELECT *
FROM silver.website_orders
