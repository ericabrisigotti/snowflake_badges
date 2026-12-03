
-- CHANGE THE TIME ZONE FOR YOUR CURRENT SESSION

--what time zone is your account(and/or session) currently set to? Is it -0700?
select current_timestamp();

--worksheets are sometimes called sessions -- we'll be changing the worksheet time zone
alter session set timezone = 'UTC';
select current_timestamp();

--how did the time differ after changing the time zone for the worksheet?
alter session set timezone = 'Africa/Nairobi';
select current_timestamp();

alter session set timezone = 'Pacific/Funafuti';
select current_timestamp();

alter session set timezone = 'Asia/Shanghai';
select current_timestamp();

--show the account parameter called timezone
show parameters like 'timezone';



create or replace file format ff_json_logs
type = json
strip_outer_array = True;

copy into GAME_LOGS
from @UNI_KISHORE/updated_feed
file_format = (format_name = ff_json_logs);

select 
raw_log:ip_address::text as IP_ADDRESS,
RAW_LOG:agent::text as AGENT,
RAW_LOG:user_event::text as USER_EVENT,
RAW_LOG:datetime_iso8601::timestamp_ntz as datetime_iso8601,
raw_log:user_login::text as USER_LOGIN,
RAW_LOG
from GAME_LOGS;


select * from logs
where agent is null; -- this statement won't work when we DON'T select this column, so we need an alternative approach


-- looking for empty AGENT column as an equivalent condition to above
select * 
from ags_game_audience.raw.LOGS
where agent is null;

--looking for non-empty IP_ADDRESS column
select 
RAW_LOG:ip_address::text as IP_ADDRESS
,*
from ags_game_audience.raw.LOGS
where RAW_LOG:ip_address::text is not null;

create or replace view LOGS as (
select 
raw_log:ip_address::text as IP_ADDRESS,
RAW_LOG:user_event::text as USER_EVENT,
RAW_LOG:datetime_iso8601::timestamp_ntz as datetime_iso8601,
raw_log:user_login::text as USER_LOGIN,
RAW_LOG
from GAME_LOGS where RAW_LOG:ip_address::text is not null
);

select * from logs;

SELECT DATETIME_ISO8601
FROM LOGS
WHERE USER_LOGIN ilike '%prajina%';


-- the Log-in time recorded is 2022-10-16 01:22:15.000
-- whereas the picture time was 2022-10-15 19:22:00.000 LZT
-- so the recorded time is in UTC time

