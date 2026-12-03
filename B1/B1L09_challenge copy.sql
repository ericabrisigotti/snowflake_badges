-- i observe the file i need to upload has 4 columns, separated by commas, and sometimes there are some ""
-- PLANT_NAME is words
-- UOM is a single letter
-- LOW_END_OF_RANGE is integer
-- HIGH_END_OF_RANGE is integer



-- so, I create the table
create or replace table GARDEN_PLANTS.VEGGIES.VEGETABLE_DETAILS_PLANT_HEIGHT
( PLANT_NAME VARCHAR(30),
  UOM varchar(1),
  LOW_END_OF_RANGE NUMBER,
  HIGH_END_OF_RANGE NUMBER
);



-- outside of this template, I upload the .csv file in UTIL_DB.PUBLIC.MY_INTERNAL_STAGE



-- simple CSV file format
create or replace file format garden_plants.veggies.COMMASEP_DBLQUOT_ONEHEADROW 
    TYPE = 'CSV'--csv for comma separated files
    FIELD_DELIMITER = ',' --commas as column separators
    SKIP_HEADER = 1 --one header row  
    FIELD_OPTIONALLY_ENCLOSED_BY = '"' -- values with , are wrapped in ""
    ;


-- query before committing 
select $1, $2, $3, $4
from @util_db.public.my_internal_stage/veg_plant_height.csv
(file_format => GARDEN_PLANTS.VEGGIES.COMMASEP_DBLQUOT_ONEHEADROW );


--loading
COPY INTO GARDEN_PLANTS.VEGGIES.VEGETABLE_DETAILS_PLANT_HEIGHT
from @util_db.public.my_internal_stage/veg_plant_height.csv
file_format = ( format_name=GARDEN_PLANTS.VEGGIES.COMMASEP_DBLQUOT_ONEHEADROW );


-- checking
select * from GARDEN_PLANTS.VEGGIES.VEGETABLE_DETAILS_PLANT_HEIGHT

-- last, running DORA IN OTHER FILE FOR DORA CHECKS