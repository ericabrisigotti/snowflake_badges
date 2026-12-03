-- L09

use database smoothies;
use schema public;
show streamlits;

show stages in schema smoothies.public;


---------------------------------------------------

-- L11

select * from ORDERS;

-- add a column to the FRUIT_OPTIONS table:
-- Add the column SEARCH_ON, which will be what we use in the API call, instead of the fruit label seen in the GUI.
alter table fruit_options add column SEARCH_ON text;

select * from fruit_options;

-- To add values to the new column you can use an UPDATE statement. 
UPDATE fruit_options set SEARCH_ON = 'Apple' where FRUIT_NAME = 'Apples';
UPDATE fruit_options set SEARCH_ON = 'Blueberry' where FRUIT_NAME = 'Blueberries';
UPDATE fruit_options set SEARCH_ON = 'Jackfruit' where FRUIT_NAME = 'Jackfruit';
UPDATE fruit_options set SEARCH_ON = 'Raspberry' where FRUIT_NAME = 'Raspberries';
UPDATE fruit_options set SEARCH_ON = 'Strawberry' where FRUIT_NAME = 'Strawberries';

select * from fruit_options;


-- For any fruit already that already returns results, you can just copy the value 
-- into the new field. So for "Kiwi" the SEARCH_ON column will also say "Kiwi." 
-- An update statement could be written to set the SEARCH_ON = FRUIT_NAME for any row 
-- where SEARCH_ON is empty (or null). You could do this either before or after adding the custom values.




--------------------------

select * from orders;

select order_filled from orders where name_on_order='Divya';

UPDATE ORDERS SET ORDER_FILLED=TRUE WHERE name_on_order='Divya';
UPDATE ORDERS SET ORDER_FILLED=TRUE WHERE name_on_order='Xi';

select * from orders;