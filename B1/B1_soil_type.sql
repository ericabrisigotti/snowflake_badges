
/*
copy into vegetable_details_soil_type
from @util_db.public.my_internal_stage
files = ( 'VEG_NAME_TO_SOIL_TYPE_PIPE.txt')
file_format = ( format_name=GARDEN_PLANTS.VEGGIES.PIPECOLSEP_ONEHEADROW );
*/

-- CREATING TSV FORMAT
create or replace file format garden_plants.veggies.L9_CHALLENGE_FF 
    TYPE = 'CSV'--TSV is a variation of CSV
    FIELD_DELIMITER = '\t' --with tab as column separators
    SKIP_HEADER = 1 --one header row  
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
--this means that some values will be wrapped in double-quotes bc they have commas in them
    ;

-- query before committing 
select $1, $2, $3
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
(file_format => GARDEN_PLANTS.VEGGIES.L9_CHALLENGE_FF );


create or replace table GARDEN_PLANTS.VEGGIES.LU_SOIL_TYPE
( soil_type_id number
 ,soil_type varchar(15),
 soil_description varchar(75)
);

--loading
COPY INTO GARDEN_PLANTS.VEGGIES.LU_SOIL_TYPE
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
file_format = ( format_name=GARDEN_PLANTS.VEGGIES.L9_CHALLENGE_FF );

select * from LU_SOIL_TYPE