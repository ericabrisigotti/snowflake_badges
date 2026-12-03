-----

use role accountadmin;
alter pipe PIPE_GET_NEW_FILES set pipe_execution_paused = true;

select SYSTEM$PIPE_STATUS('PIPE_GET_NEW_FILES');



---


-- Create a CURATED Layer

--You can run this code in a Workspace .sql file

--the ListAgg function can put both login and logout into a single column in a single row
-- if we don't have a logout, just one timestamp will appear
select GAMER_NAME
      , listagg(GAME_EVENT_LTZ,' / ') as login_and_logout
from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED 
group by gamer_name;


-----


-- Windowed Data for Calculating Time in Game Per Player

--You can run this code in a WORKSHEET

select GAMER_NAME
       ,game_event_ltz as login 
       ,lead(game_event_ltz) 
                OVER (
                    partition by GAMER_NAME 
                    order by GAME_EVENT_LTZ
                ) as logout
       ,coalesce(datediff('mi', login, logout),0) as game_session_length
from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED
order by game_session_length desc;