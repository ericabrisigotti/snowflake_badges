ALTER USER ERICABRISIGOTTI SET DEFAULT_ROLE = 'SYSADMIN';


create OR REPLACE table AGS_GAME_AUDIENCE.RAW.GAME_LOGS (
    RAW_LOG VARIANT
    );

list @uni_kishore/kickoff;


create or replace file format ff_json_logs
type = json
strip_outer_array = True;

select $1
from @uni_kishore/kickoff
(file_format => ff_json_logs);


-- we did not write out the file name in the FROM line because there is only one file in the kickoff folder.
-- A COPY INTO statement like the one shown above will load EVERY file in the folder if more than one file is there, and the file name is not specified
copy into GAME_LOGS
from @UNI_KISHORE/kickoff
file_format = (format_name = ff_json_logs);

select
RAW_LOG:agent::text as AGENT,
RAW_LOG:user_event::text as USER,
RAW_LOG:datetime_iso8601::timestamp_ntz as datetime_iso8601,
raw_log:user_login::text as USER_LOGIN,
RAW_LOG
from GAME_LOGS;

create or replace view LOGS as (
select
RAW_LOG:agent::text as AGENT,
RAW_LOG:user_event::text as USER,
RAW_LOG:datetime_iso8601::timestamp_ntz as datetime_iso8601,
raw_log:user_login::text as USER_LOGIN,
RAW_LOG
from GAME_LOGS
);

select * from logs;