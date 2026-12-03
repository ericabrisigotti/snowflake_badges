-- SET UP A NEW DATABASE
use role SYSADMIN;
create or replace database INTL_DB;
use schema INTL_DB.PUBLIC;

-- CREATE A WAREHOUSE
use role SYSADMIN;

create warehouse INTL_WH 
with 
warehouse_size = 'XSMALL' 
warehouse_type = 'STANDARD' 
auto_suspend = 600 --600 seconds/10 mins
auto_resume = TRUE;

use warehouse INTL_WH;


-- CREATING TABLE TO INSER INTO
create or replace table intl_db.public.INT_STDS_ORG_3166 
(iso_country_name varchar(100), 
 country_name_official varchar(200), 
 sovreignty varchar(40), 
 alpha_code_2digit varchar(2), 
 alpha_code_3digit varchar(3), 
 numeric_country_code integer,
 iso_subdivision varchar(15), 
 internet_domain_code varchar(10)
);


-- CREATING FILE FORMAT
create or replace file format util_db.public.PIPE_DBLQUOTE_HEADER_CR 
  type = 'CSV' --use CSV for any flat file
  compression = 'AUTO' 
  field_delimiter = '|' --pipe or vertical bar
  record_delimiter = '\r' --carriage return
  skip_header = 1  --1 header row
  field_optionally_enclosed_by = '\042'  --double quotes
  trim_space = FALSE;


show stages in account;
-- I SEE ONE STAGE BUT CANNOT ACCESS IT
-- SHOW STAGES IN SCHEMA util_db.public;

-- SO I JUST CREATE ONE
-- USE ROLE accountadmin;
-- USE DATABASE util_db;
-- USE SCHEMA public;
SHOW STAGES;

-- REATE OR REPLACE STAGE aws_s3_bucket
--     URL = 's3://uni-cmcw/';

-- YEP! IT WORKS
LIST @util_db.public.aws_s3_bucket;

-- LOOKING AT DATA TO DOUBLE CHECK IF IT MATCHES THE TABLE STRUCTURE INITIALIZED ABOVE
SELECT $1 from @util_db.public.aws_s3_bucket/ISO_Countries_UTF8_pipe.csv;


-- FILLING TABLE
copy into INT_STDS_ORG_3166
from @util_db.public.aws_s3_bucket
files = ( 'ISO_Countries_UTF8_pipe.csv')
file_format = ( format_name='util_db.public.PIPE_DBLQUOTE_HEADER_CR' );


-- CHECKING
select count(*) as found, '249' as expected 
from INTL_DB.PUBLIC.INT_STDS_ORG_3166; 


-- CHECKING FOR RIGHT NAME AND RIGHT PLACE
select count(*) as OBJECTS_FOUND
from INTL_DB.INFORMATION_SCHEMA.TABLES 
where table_schema='PUBLIC'
and table_name= 'INT_STDS_ORG_3166';

-- NUMBER OF ROWS
select row_count
from INTL_DB.INFORMATION_SCHEMA.TABLES 
where table_schema='PUBLIC'
and table_name= 'INT_STDS_ORG_3166';




-- TURNING THIS SELECT STATEMENT
select  
     iso_country_name
    ,country_name_official,alpha_code_2digit
    ,r_name as region
from INTL_DB.PUBLIC.INT_STDS_ORG_3166 i
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION n
on upper(i.iso_country_name)= n.n_name
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.REGION r
on n_regionkey = r_regionkey;

-- INTO A VIEW
create view intl_db.public.NATIONS_SAMPLE_PLUS_ISO 
( iso_country_name
  ,country_name_official
  ,alpha_code_2digit
  ,region) AS
          select  
             iso_country_name
            ,country_name_official,alpha_code_2digit
            ,r_name as region
        from INTL_DB.PUBLIC.INT_STDS_ORG_3166 i
        left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION n
        on upper(i.iso_country_name)= n.n_name
        left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.REGION r
        on n_regionkey = r_regionkey
;

-- AND DISPLAYING THE VIEW
select *
from intl_db.public.NATIONS_SAMPLE_PLUS_ISO;



---------------------------------------------------------------------------
-- CHALLENGE!!

-- CREATING CURRENCIES TABLE
create table intl_db.public.CURRENCIES 
(
  currency_ID integer, 
  currency_char_code varchar(3), 
  currency_symbol varchar(4), 
  currency_digital_code varchar(3), 
  currency_digital_name varchar(30)
)
  comment = 'Information about currencies including character codes, symbols, digital codes, etc.';


-- CREATING COUNTRY-TO-CURRENCY TABLE
create table intl_db.public.COUNTRY_CODE_TO_CURRENCY_CODE 
  (
    country_char_code varchar(3), 
    country_numeric_code integer, 
    country_name varchar(100), 
    currency_name varchar(100), 
    currency_char_code varchar(3), 
    currency_numeric_code integer
  ) 
  comment = 'Mapping table currencies to countries';


  -- CREATING A FILE FORMAT
UTIL_DB.PUBLIC.CSV_COMMA_LF_HEADERUTIL_DB.PUBLIC.CSV_COMMA_LF_HEADER   create file format util_db.public.CSV_COMMA_LF_HEADER
  type = 'CSV' 
  field_delimiter = ',' 
  record_delimiter = '\n' -- the n represents a Line Feed character
  skip_header = 1 
;

-- LOADING THE DATA BY FILLING THE TABLE
-- THEY SHOULD BE IN THE SAME PATH AS EARLIER
LIST @util_db.public.aws_s3_bucket;


copy into intl_db.public.CURRENCIES
from @util_db.public.aws_s3_bucket
files = ( 'currencies.csv')
file_format = ( format_name='util_db.public.CSV_COMMA_LF_HEADER' );


copy into intl_db.public.COUNTRY_CODE_TO_CURRENCY_CODE
from @util_db.public.aws_s3_bucket
files = ( 'country_code_to_currency_code.csv')
file_format = ( format_name='util_db.public.CSV_COMMA_LF_HEADER' );


SELECT COUNTRY_CHAR_CODE,
    CURRENCY_CHAR_CODE,
    FROM COUNTRY_CODE_TO_CURRENCY_CODE;


create view intl_db.public.SIMPLE_CURRENCY
    ( CTY_CODE,
    CUR_CODE) AS 
    SELECT COUNTRY_CHAR_CODE,
        CURRENCY_CHAR_CODE,
        FROM COUNTRY_CODE_TO_CURRENCY_CODE;


SELECT * FROM intl_db.public.SIMPLE_CURRENCY;