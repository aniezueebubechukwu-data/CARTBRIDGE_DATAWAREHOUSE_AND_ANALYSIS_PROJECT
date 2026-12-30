/**********************************************************************************
Script Name : Create Database and Schemas
 Author      : EBUBECHUKWU ANIEZUE
 Created On  : 2026-09-26
 Description :
     Creates a new database named 'CartBridgeDW' after checking if it already exists.
     If the database exists, it is dropped and recreated. The script also initializes
     three schemas within the database to support a Medallion Architecture:
         - bronze  : Raw ingestion layer — data loaded as-is from source CSV files
         - silver  : Cleaned and standardised layer — quality issues resolved
         - gold    : Analytical data mart — star schema ready for reporting
 Source Data :
     - website_orders.csv          (50,000 rows — Web channel)
     - mobile_app_transactions.csv (27,000 rows — Mobile channel)
 WARNING :
     Executing this script will DROP the entire 'CartBridgeDW' database if it exists.
     All existing data will be permanently deleted.
     Proceed with caution and ensure proper backups are taken before execution.

 ************************************************************************************/

 USE master;--Switches your working context to the master database.Because you are about to delete CartBridgeDW. You should not be working inside the database you intend to delete
 GO

 -- DROP AND RECREATE THE CartBridgeDW DATABASE
 IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'CartBridgeDW')

BEGIN
    ALTER DATABASE CartBridgeDW
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE; --Restricts access to one connection and terminates existing connections.
    DROP DATABASE CartBridgeDW;              /* B/C SQL Server may prevent you from deleting a database while other connections are using it*/
 END;
GO                                               


CREATE DATABASE CartBridgeDW

USE CartBridgeDW
GO

--CREATE MEDALLION ARCHITECTURE SCHEMAS
CREATE SCHEMA bronze; --Raw ingestion: no transformation is permitted
GO

CREATE SCHEMA silver; -- Cleaned data: standardized, deduplication and validated
GO

CREATE SCHEMA gold; -- Analytical mart: star schema for reporting and insight
GO    
 


