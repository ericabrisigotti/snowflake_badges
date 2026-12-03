USE ROLE SYSADMIN;
USE DATABASE WEATHERSOURCE;

-- What Postal Codes Are Available from the Denver Area?
-- The postal codes nearest ACME begin with 8020.

SELECT POSTAL_CODE FROM WEATHERSOURCE.ONPOINT_ID.POSTAL_CODES
    WHERE COUNTRY = 'US' AND POSTAL_CODE LIKE '8020%';


-- Create a new database so that you can create views that join the shared data from Weather Source, with local data. Call the new database MARKETING.
CREATE OR REPLACE DATABASE MARKETING;

-- Add a schema called MAILERS.
CREATE OR REPLACE SCHEMA MARKETING.MAILERS;

-- Create a  view called DENVER_ZIPS and put it in the MAILERS schema. The view should return 9 rows.
CREATE VIEW MAILERS.DENVER_ZIPS (POSTAL_CODE) AS
    SELECT POSTAL_CODE FROM WEATHERSOURCE.ONPOINT_ID.POSTAL_CODES
    WHERE COUNTRY = 'US' AND POSTAL_CODE LIKE '8020%';

SELECT * FROM MARKETING.MAILERS.DENVER_ZIPS;

-- The view we have just created can be used to filter any table by joining the view with it.



-- How many rows are in the HISTORY_DAY view?
-- DID NOT ACTUALLY FINISH RUNNING BECAUSE IT WAS TAKING 10+ MINUTES
-- SELECT COUNT(*) FROM WEATHERSOURCE.ONPOINT_ID.HISTORY_DAY; -- OVER 500K

-- How many rows in the HISTORY_DAY view are for Detroit Zips (as defined in our view)?
SELECT COUNT(*) 
    FROM WEATHERSOURCE.ONPOINT_ID.HISTORY_DAY hd
    INNER JOIN MARKETING.MAILERS.DENVER_ZIPS dz ON hd.POSTAL_CODE = dz.POSTAL_CODE;

-- What's the Data Range on this Data Set?
SELECT MAX(DATE_VALID_STD), MIN(DATE_VALID_STD), 
    FROM WEATHERSOURCE.ONPOINT_ID.HISTORY_DAY hd
    INNER JOIN MARKETING.MAILERS.DENVER_ZIPS dz on hd.POSTAL_CODE = dz.POSTAL_CODE;

-- Which view has the widest date range? HISTORY_DAY or FORECAST_DAY?
SELECT MAX(DATE_VALID_STD), MIN(DATE_VALID_STD)
    FROM WEATHERSOURCE.ONPOINT_ID.FORECAST_DAY fd
    INNER JOIN MARKETING.MAILERS.DENVER_ZIPS dz on fd.POSTAL_CODE = dz.POSTAL_CODE;


-- Can the Data Tell Me Which Day in the Next 2 Weeks Would Be Best for a Sale?
-- use the field with Average Cloud Cover Percentage since sunny days will generally be the best days in Detroit, regardless of whether it's winter or summer.
-- remember that we have 9 zip code rows per day! so use GROUP BY to get just one AVG
SELECT fd.DATE_VALID_STD, AVG(fd.AVG_CLOUD_COVER_TOT_PCT)
    FROM WEATHERSOURCE.ONPOINT_ID.FORECAST_DAY fd
    INNER JOIN MARKETING.MAILERS.DENVER_ZIPS dz on fd.POSTAL_CODE = dz.POSTAL_CODE
    GROUP BY fd.DATE_VALID_STD
    ORDER BY AVG(fd.AVG_CLOUD_COVER_TOT_PCT) ASC;