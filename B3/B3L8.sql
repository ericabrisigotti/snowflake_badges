set mystery_bag = 'Whats is in there?';

select $mystery_bag;

set var1 = 2;
set var2 = 5;
set var3 = 7;
select $var1+$var2+$var3;


create function sum_mystery_bag_vars (var1 number, var2 number, var3 number)
    returns number as 'select var1+var2+var3';

select sum_mystery_bag_vars (12, 36, 204);

set eeny = 4;
set meeny = 67.2;
set miney_mo = -39;
select sum_mystery_bag_vars($eeny, $meeny, $miney_mo);


set alternating_caps_phrase = 'aLtErNaTiNg CaPs!';

select $alternating_caps_phrase;

-- using a system function to fix a variable name
select initcap($alternating_caps_phrase);




-----------------------------------------------------
-- Write a UDF that Neutralizes Alternating Caps Phrases!

create function neutralize_whining (var text)
    returns text as 'select initcap(var)';

select neutralize_whining($alternating_caps_phrase);