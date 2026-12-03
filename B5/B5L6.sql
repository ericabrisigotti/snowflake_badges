-- Automating Step 1: Agnie's Files Moved Into the Bucket


-- Create a table called PL_GAME_LOGS (put it in the RAW schema).  It should have the same structure as the GAME_LOGS table. Same column(s) and column data type(s).

create or replace TABLE AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS (
	RAW_LOG VARIANT
);


desc table AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS;

select $1
from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
(file_format =>ff_json_logs);

-- Write a COPY INTO statement that will load NOT just a specific named file into your table, but ANY file that lands in that folder.

copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
file_format = (format_name = ff_json_logs);

-- Test your COPY INTO statement and when you see the results, make a note of how many files were loaded.

-- Look at your PL_GAME_LOGS table. How many rows does it have? Each file you load should have 10 records. Does the number of records seem correct?

select * from AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS;

-- Run your COPY INTO again. Each time you run it,  if a new file has been added, it will be loaded, if no new files are present, nothing will be loaded.

copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
file_format = (format_name = ff_json_logs);


-- if, for some crazy reason, you wanted to double-load your files, You could add a FORCE=TRUE as the last line of your COPY INTO statement and then you would double the number of rows in your table.
-- Then, if you wanted to start over and load just one copy of each file: RUNCATE TABLE PL_GAME_LOGS; , set FORCE=FALSE and run your COPY INTO again.


---


create task GET_NEW_FILE
    warehouse=COMPUTE_WH
    schedule='10 minute'
    as
    copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
    from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
    file_format = (format_name = ff_json_logs);


execute task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILE;

SELECT * FROM AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS;


--


-- Create a New JSON-Parsing View
-- Using your LOGS view as a template, create a new view called PL_LOGS. The new view should pull from the new table.
create or replace view PL_LOGS as (
select 
raw_log:ip_address::text as IP_ADDRESS,
RAW_LOG:user_event::text as USER_EVENT,
RAW_LOG:datetime_iso8601::timestamp_ntz as datetime_iso8601,
raw_log:user_login::text as USER_LOGIN,
RAW_LOG
from AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS 
where RAW_LOG:ip_address::text is not null
);

-- Check the new view to make sure all your rows appear in your new view as you expect them to.
SELECT * FROM AGS_GAME_AUDIENCE.RAW.PL_LOGS;


-----


-- MOFIDY THE MERGE TASK to be LOAD_LOGS_ENHANCED
-- The source stage is now UNI_KISHORE_PIPELINE instead of UNI_KISHORE. (unused)
-- The raw table being loaded is now PL_GAME_LOGS instead of GAME_LOGS. (unused)
-- The original JSON-parsing view of LOGS has been replaced by PL_LOGS. 
-- The destination table has not changed. It should still be LOGS_ENHANCED

create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	warehouse=COMPUTE_WH
	schedule='5 minute'
    as
    MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
	USING (SELECT logs.ip_address 
, logs.user_login as GAMER_NAME
, logs.user_event as GAME_EVENT_NAME
, logs.datetime_iso8601 as GAME_EVENT_UTC
, city
, region
, country
, timezone as GAMER_LTZ_NAME
, CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601) as game_event_ltz
, DAYNAME(game_event_ltz) as DOW_NAME
, TOD_NAME
from ags_game_audience.raw.PL_LOGS logs
JOIN ipinfo_geoloc.demo.location loc 
ON ipinfo_geoloc.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND ipinfo_geoloc.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int
JOIN ags_game_audience.raw.TIME_OF_DAY_LU tod
ON HOUR(game_event_ltz) = tod.hour ) r
ON r.GAMER_NAME = e.GAMER_NAME
and r.GAME_EVENT_UTC = e.game_event_utc
and r.GAME_EVENT_NAME = e.game_event_name
WHEN NOT MATCHED THEN
insert (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME, GAME_EVENT_UTC, CITY, REGION, COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ, DOW_NAME, TOD_NAME)
values (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME, GAME_EVENT_UTC, CITY, REGION, COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ, DOW_NAME, TOD_NAME)
;

MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
	USING (SELECT logs.ip_address 
, logs.user_login as GAMER_NAME
, logs.user_event as GAME_EVENT_NAME
, logs.datetime_iso8601 as GAME_EVENT_UTC
, city
, region
, country
, timezone as GAMER_LTZ_NAME
, CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601) as game_event_ltz
, DAYNAME(game_event_ltz) as DOW_NAME
, TOD_NAME
from ags_game_audience.raw.PL_LOGS logs
JOIN ipinfo_geoloc.demo.location loc 
ON ipinfo_geoloc.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND ipinfo_geoloc.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int
JOIN ags_game_audience.raw.TIME_OF_DAY_LU tod
ON HOUR(game_event_ltz) = tod.hour ) r
ON r.GAMER_NAME = e.GAMER_NAME
and r.GAME_EVENT_UTC = e.game_event_utc
and r.GAME_EVENT_NAME = e.game_event_name
WHEN NOT MATCHED THEN
insert (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME, GAME_EVENT_UTC, CITY, REGION, COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ, DOW_NAME, TOD_NAME)
values (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME, GAME_EVENT_UTC, CITY, REGION, COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ, DOW_NAME, TOD_NAME);




---

-- make server-less


use role accountadmin;
grant execute managed task on account to role SYSADMIN;

create or replace task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES
    schedule='10 minute'
    USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    as copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
    from @ags_game_audience.raw.uni_kishore_pipeline
    file_format = (format_name = ags_game_audience.raw.ff_json_logs);


create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    after AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES
    as
    MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
	USING (SELECT logs.ip_address 
, logs.user_login as GAMER_NAME
, logs.user_event as GAME_EVENT_NAME
, logs.datetime_iso8601 as GAME_EVENT_UTC
, city
, region
, country
, timezone as GAMER_LTZ_NAME
, CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601) as game_event_ltz
, DAYNAME(game_event_ltz) as DOW_NAME
, TOD_NAME
from ags_game_audience.raw.LOGS logs
JOIN ipinfo_geoloc.demo.location loc 
ON ipinfo_geoloc.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND ipinfo_geoloc.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int
JOIN ags_game_audience.raw.TIME_OF_DAY_LU tod
ON HOUR(game_event_ltz) = tod.hour ) r
ON r.GAMER_NAME = e.GAMER_NAME
and r.GAME_EVENT_UTC = e.game_event_utc
and r.GAME_EVENT_NAME = e.game_event_name
WHEN NOT MATCHED THEN
insert (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME, GAME_EVENT_UTC, CITY, REGION, COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ, DOW_NAME, TOD_NAME)
values (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME, GAME_EVENT_UTC, CITY, REGION, COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ, DOW_NAME, TOD_NAME)
;
