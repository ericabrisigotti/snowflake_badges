-- LESSON 2

create or replace table util_db.public.my_data_types
(
  my_number number
, my_text varchar(10)
, my_bool boolean
, my_float float
, my_date date
, my_timestamp timestamp_tz
, my_variant variant
, my_array array
, my_object object
, my_geography geography
, my_geometry geometry
, my_vector vector(int,16)
);



------------------------------------------------------------------------------------

-- LESSON 3

use database zenas_athleisure_db;
use schema products;


list @product_metadata;


-- query data just one file at a time
select $1
from @product_metadata/product_coordination_suggestions.txt; 

select $1 
from @product_metadata/sweatsuit_sizes.txt;

select $1
from @product_metadata/swt_product_line.txt;


-- -- to load properly:
-- create file format zmd_file_format_1
-- RECORD_DELIMITER = '^'; -- is row separator

select $1
from @product_metadata/product_coordination_suggestions.txt
(FILE_FORMAT => zmd_file_format_1);


-- create file format zmd_file_format_2
-- FIELD_DELIMITER = '^';  -- is column separator

select $1, $2
from @product_metadata/product_coordination_suggestions.txt
(file_format => zmd_file_format_2);


create or replace file format zmd_file_format_3
FIELD_DELIMITER = '='  -- column separator
RECORD_DELIMITER = '^' -- row delimiter
TRIM_SPACE = True;

select $1, $2
from @product_metadata/product_coordination_suggestions.txt
(file_format => zmd_file_format_3);

-- to load properly:
create or replace file format zmd_file_format_1
RECORD_DELIMITER = ';' -- is row separator
TRIM_SPACE = True;

select $1 as sizes_available
from @product_metadata/sweatsuit_sizes.txt
(file_format => zmd_file_format_1 );

create or replace file format zmd_file_format_2
FIELD_DELIMITER = '|'  -- column separator
RECORD_DELIMITER = ';' -- row delimiter
TRIM_SPACE = True;

select $1, $2, $3
from @product_metadata/swt_product_line.txt
(file_format => zmd_file_format_2);


-- fixing spaces on the left in the first column that TRIM_SPACE could not fix

select REPLACE($1, chr(13)||chr(10)) as sizes_available
from @product_metadata/sweatsuit_sizes.txt
(file_format => zmd_file_format_1 )
where sizes_available <> '';

create view zenas_athleisure_db.products.sweatsuit_sizes as 
select REPLACE($1, chr(13)||chr(10)) as sizes_available
from @product_metadata/sweatsuit_sizes.txt
(file_format => zmd_file_format_1 )
where sizes_available <> '';


--- CHALLENGE
-- Make the Sweatband Product Line File Look Great!
-- Continue using ZMD_FILE_FORMAT_2 with the swt_product_line.txt file.
-- Make sure ZMD_FILE_FORMAT_2 removes leading spaces in the data with the TRIM_SPACE property.
create or replace file format zmd_file_format_2
FIELD_DELIMITER = '|'  -- column separator
RECORD_DELIMITER = ';' -- row delimiter
TRIM_SPACE = True;

-- Remove CRLFs from the data (via your select statement).
-- If there are any weird, empty rows, remove them (also via the select statement).
select REPLACE($1, chr(13)||chr(10)) as PRODUCT_CODE, 
       REPLACE($2, chr(13)||chr(10)) as HEADBAND_DESCRIPTION, 
       REPLACE($3, chr(13)||chr(10)) as WRISTBAND_DESCRIPTION
from @product_metadata/swt_product_line.txt
(file_format => zmd_file_format_2 );

-- Put a view on top of it to make it easy to query in the future! Name your view:  zenas_athleisure_db.products.SWEATBAND_PRODUCT_LINE
-- Don't forget to NAME the columns in your Create View statement as PRODUCT_CODE, HEADBAND_DESCRIPTION, WRISTBAND_DESCRIPTION
create view zenas_athleisure_db.products.SWEATBAND_PRODUCT_LINE as 
select REPLACE($1, chr(13)||chr(10)) as PRODUCT_CODE, 
       REPLACE($2, chr(13)||chr(10)) as HEADBAND_DESCRIPTION, 
       REPLACE($3, chr(13)||chr(10)) as WRISTBAND_DESCRIPTION
from @product_metadata/swt_product_line.txt
(file_format => zmd_file_format_2 );



-- Make the Product Coordination Data Look great!

create or replace file format zmd_file_format_3
FIELD_DELIMITER = '='  -- column separator
RECORD_DELIMITER = '^' -- row delimiter
TRIM_SPACE = True;

select $1, $2
from @product_metadata/product_coordination_suggestions.txt
(file_format => zmd_file_format_3);

select REPLACE($1, chr(13)||chr(10)) as PRODUCT_CODE, 
       REPLACE($2, chr(13)||chr(10)) as HAS_MATCHING_SWEATSUIT, 
from @product_metadata/product_coordination_suggestions.txt
(file_format => zmd_file_format_3 );


create view zenas_athleisure_db.products.SWEATBAND_COORDINATION as 
select REPLACE($1, chr(13)||chr(10)) as PRODUCT_CODE, 
       REPLACE($2, chr(13)||chr(10)) as HAS_MATCHING_SWEATSUIT, 
from @product_metadata/product_coordination_suggestions.txt
(file_format => zmd_file_format_3 );


select product_code, has_matching_sweatsuit
from zenas_athleisure_db.products.sweatband_coordination;

select product_code, headband_description, wristband_description
from zenas_athleisure_db.products.sweatband_product_line;

select sizes_available
from zenas_athleisure_db.products.sweatsuit_sizes;