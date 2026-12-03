-- Make sure everything you create is owned by the SYSADMIN role.
use role sysadmin;
-- Create a database called MELS_SMOOTHIE_CHALLENGE_DB.
-- Drop the PUBLIC schema
-- Add a schema named TRAILS
-- Add an internal named stage called TRAILS_GEOJSON
-- Add an internal named stage called TRAILS_PARQUET




--------------------------------------------------

-- create file format MELS_SMOOTHIE_CHALLENGE_DB.TRAILS.FF_JSON
--     type = JSON;


-- create file format MELS_SMOOTHIE_CHALLENGE_DB.TRAILS.FF_PARQUET
--     type = PARQUET;

USE DATABASE MELS_SMOOTHIE_CHALLENGE_DB;
USE SCHEMA TRAILS;

SELECT *
FROM @TRAILS_GEOJSON
(FILE_FORMAT => FF_JSON);

SELECT *
FROM @TRAILS_PARQUET
(FILE_FORMAT => FF_PARQUET);



--------------------------------------------------

-- L6 

--Nicely formatted trail data
create view CHERRY_CREEK_TRAIL as
select 
 $1:sequence_1 as point_id,
 $1:trail_name::varchar as trail_name,
 $1:latitude::number(11,8) as lng, --remember we did a gut check on this data
 $1:longitude::number(11,8) as lat
from @trails_parquet
(file_format => ff_parquet)
order by point_id;


select * from cherry_creek_trail;


--Using concatenate to prepare the data for plotting on a map
select top 100 
 lng||' '||lat as coord_pair
,'POINT('||coord_pair||')' as trail_point
from cherry_creek_trail;


--To add a column, we have to replace the entire view
--changes to the original are shown in red
create or replace view cherry_creek_trail as
select 
 $1:sequence_1 as point_id,
 $1:trail_name::varchar as trail_name,
 $1:latitude::number(11,8) as lng,
 $1:longitude::number(11,8) as lat,
 lng||' '||lat as coord_pair
from @trails_parquet
(file_format => ff_parquet)
order by point_id;


select * from cherry_creek_trail;


-- We can use Snowflakes LISTAGG function and the new COORD_PAIR column to make LINESTRINGS we can paste into WKT Playground!
select 
'LINESTRING('||
listagg(coord_pair, ',') 
within group (order by point_id)
||')' as my_linestring
from cherry_creek_trail
where point_id <= 10
group by trail_name;



--  Normalize the Data Without Loading It!
create view DENVER_AREA_TRAILS as
select
$1:features[0]:properties:Name::string as feature_name
,$1:features[0]:geometry:coordinates::string as feature_coordinates
,$1:features[0]:geometry::string as geometry
,$1:features[0]:properties::string as feature_properties
,$1:crs:properties:name::string as specs
,$1 as whole_object
from @trails_geojson (file_format => ff_json);

