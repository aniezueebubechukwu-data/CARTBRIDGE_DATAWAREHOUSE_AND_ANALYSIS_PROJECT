
------------------------------------------------------------------
/*----------------------------------------------------------------
SCRIPT NAME: BRONZE LAYER DDL AND LOAD
DESCRIPTION: CREATE AND LOAD BRONZE LAYER TABLE FOR WEBSITE_ORDERS 
			& MOBILE_APP_TRANSACTIONS SOURCE USING BULK INSERT
-----------------------------------------------------------------*/

-------------------------------------------------
-- create website_orders table
-------------------------------------------------
IF OBJECT_ID('bronze.website_orders', 'U') IS NOT NULL --Check whether the website_orders table exists in the bronze schema.
	DROP TABLE bronze.website_orders

CREATE TABLE bronze.website_orders(

	order_id          NVARCHAR(50),
    order_date        NVARCHAR(50),
    customer_email    NVARCHAR(100),
    customer_name     NVARCHAR(100),
    product_id        NVARCHAR(50),
    product_name      NVARCHAR(100),
    category          NVARCHAR(50),
    quantity          NVARCHAR(50),
    unit_price        NVARCHAR(50),
    total_amount      NVARCHAR(50),
    discount          NVARCHAR(50),
    shipping_cost     NVARCHAR(50),
    order_status      NVARCHAR(50),
    payment_method    NVARCHAR(50),
    shipping_address  NVARCHAR(255),
    country           NVARCHAR(50),
    currency          NVARCHAR(10)	

);

-------------------------------------------------
-- create mobile_app_transactions table
-------------------------------------------------
IF OBJECT_ID('bronze.mobile_app_transactions', 'U') IS NOT NULL
	DROP TABLE bronze.mobile_app_transactions

CREATE TABLE bronze.mobile_app_transactions(
    transaction_id        NVARCHAR(50),
    transaction_timestamp NVARCHAR(50),
    user_id               NVARCHAR(50),
    user_email            NVARCHAR(100),
    item_code             NVARCHAR(50),
    item_description      NVARCHAR(100),
    item_category         NVARCHAR(50),
    qty                   NVARCHAR(50),
    price                 NVARCHAR(50),
    gross_total           NVARCHAR(50),
    promo_code            NVARCHAR(50),
    delivery_fee          NVARCHAR(50),
    delivery_status       NVARCHAR(50),
    payment_type          NVARCHAR(50),
    device_type           NVARCHAR(50),
    app_version           NVARCHAR(20),
    region                NVARCHAR(50),
    currency_code         NVARCHAR(10)


);


/***********************************************
--STORED PROCEDURE: bronze.load_bronze
************************************************/

CREATE OR ALTER PROCEDURE bronze.load_bronze --Create a new procedure or update an existing one.
  AS
    BEGIN
            DECLARE
            @start_time DATETIME,
            @end_time DATETIME,
            @batch_start_time DATETIME,
            @batch_end_time DATETIME;

            BEGIN TRY
               SET NOCOUNT ON;

                --Batch start
                
               SET @batch_start_time = GETDATE();

               --Loading Bronze Layer
               PRINT'batch start time :'+ CONVERT(NVARCHAR,@batch_start_time, 120)

               --website orders
               --Time when bronze.website_orders starts loading
               SET @start_time = GETDATE();

               PRINT'Loading website orders'
               PRINT'------------------------------------------------'

               --Truncate source table : bronze.website_orders
               ----------------------------------------------
               PRINT'Truncating source table: bronze.website_orders'
               -----------------------------------------------
               TRUNCATE TABLE bronze.website_orders

               --Insert into target table:

               PRINT'Loading source table: bronze.website_orders'

               BULK INSERT bronze.website_orders
               FROM 'C:\Users\HP\Desktop\MY SQL PROJECTS\DATAWAREHOUSE PROJECTS\website_orders.csv'
               WITH (
                   FIRSTROW =2, --Starts importing from the second row.
                   FIELDTERMINATOR = ',',
                   ROWTERMINATOR = '\n',
                   TABLOCK --Requests a lock on the entire table during loading
                   );

                --Time when bronze.website_orders finished loading
                   SET @end_time = GETDATE();

                PRINT'Load Duration: ' + CAST(DATEDIFF(SECOND,@start_time, @end_time) AS NVARCHAR) +' seconds'

                PRINT' '

                PRINT'website orders loaded successfully'
                
     
                
                --mobile app transactions
               --Time when bronze.mobile_app_transactions starts loading
               SET @start_time = GETDATE();

               PRINT'Loading mobile_app_transactions'
               PRINT'------------------------------------------------'

               --Truncate source table : bronze.mobile_app_transactions
               ----------------------------------------------
               PRINT'Truncating source table: bronze.mobile_app_transactions'
               -----------------------------------------------
               TRUNCATE TABLE bronze.mobile_app_transactions

               --Insert into target table:

               PRINT'Loading source table: bronze.mobile_app_transactions'

               BULK INSERT bronze.mobile_app_transactions
               FROM 'C:\Users\HP\Desktop\MY SQL PROJECTS\DATAWAREHOUSE PROJECTS\mobile_app_transactions.csv'
               WITH (
                   FIRSTROW =2,
                   FIELDTERMINATOR = ',',
                   ROWTERMINATOR = '\n',
                   TABLOCK
                   )
                --Time when bronze.mobile_app_transactions finished loading
                SET @end_time = GETDATE()


                PRINT'Load Duration: ' + CAST(DATEDIFF(SECOND,@start_time, @end_time) AS NVARCHAR) +' seconds'

                PRINT' '

                PRINT'mobile_app_transactions loaded successfully'

                -------------------------------------------
                --VALIDATION: ROW COUNT CHECK
                DECLARE
                @app_rows_count INT,
                @web_rows_count INT

                SELECT 
                    @app_rows_count = COUNT(*)
                FROM bronze.mobile_app_transactions


                SELECT 
                    @web_rows_count = COUNT(*)
                FROM bronze.website_orders

                -------------------------------------------
                PRINT'Website rows loaded: ' + CAST(@web_rows_count AS NVARCHAR)
                PRINT'App rows loaded: ' + CAST(@app_rows_count AS NVARCHAR)

                -------------------------------------
                --BATCH END
                -------------------------------------
                SET @batch_end_time = GETDATE();

                PRINT'============================================='
                PRINT'Batch end time: ' + CONVERT(NVARCHAR, @batch_end_time,120) 
                PRINT'Total Duration '+ CAST(DATEDIFF(SECOND, @batch_start_time,@batch_end_time ) AS NVARCHAR)+'seconds'
                PRINT'============================================='

            END TRY

            BEGIN CATCH
                PRINT '======================================================================';
                PRINT 'ERROR OCCURRED DURING LOADING BRONZE LAYER';
                PRINT 'ERROR MESSAGE : ' + ERROR_MESSAGE();
                PRINT 'ERROR NUMBER  : ' + CAST(ERROR_NUMBER() AS NVARCHAR);
                PRINT 'ERROR LINE    : ' + CAST(ERROR_LINE() AS NVARCHAR);
                PRINT '======================================================================';

            THROW;
            END CATCH

  END;

EXEC bronze.load_bronze;




