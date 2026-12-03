-- Create a table called FRUIT_OPTIONS in the PUBLIC schema of your SMOOTHIES database.
-- - First column should be named FRUIT_ID and hold a number.
-- - Second column should be named FRUIT_NAME and hold text up to 25 characters long.
CREATE OR REPLACE TABLE SMOOTHIES.PUBLIC.FRUIT_OPTIONS
    (FRUIT_ID NUMBER, 
     FRUIT_NAME VARCHAR(25));


-- We need to build a FILE FORMAT with those two things in mind.
-- - t
create file format smoothies.public.two_headerrow_pct_delim
  type = CSV,
  skip_header = 2,
  field_delimiter = '%',
  trim_space = TRUE
;


-- query before loading
SELECT $1, $2
FROM @my_uploaded_files/fruits_available_for_smoothies.txt
(FILE_FORMAT => smoothies.public.two_headerrow_pct_delim);


-- loading into table, making sure to correct the order of columns with SELECT
COPY INTO smoothies.public.fruit_options
    FROM (SELECT $2 AS FRUIT_ID, $1 AS FRUIT_NAME
            FROM @smoothies.public.my_uploaded_files/fruits_available_for_smoothies.txt)
    FILE_FORMAT = (FORMAT_NAME = smoothies.public.two_headerrow_pct_delim)
    ON_ERROR = ABORT_STATEMENT
    PURGE = TRUE;


---------------------------------------

-- L3/4

CREATE TABLE SMOOTHIES.PUBLIC.ORDERS (INGREDIENTS VARCHAR(200));

insert into smoothies.public.orders(ingredients) values ('Blueberries Guava Apples ');

select * from smoothies.public.orders;

-- truncate table smoothies.public.orders; -- to create a clean slate


-------------------------------------------------------------

-- L5

ALTER TABLE SMOOTHIES.PUBLIC.ORDERS 
    ADD COLUMN NAME_ON_ORDER VARCHAR(100);
    
insert into smoothies.public.orders(ingredients, name_on_order) values ('Cantaloupe Figs Honeydew ', 'Ecia');

select * from smoothies.public.orders
    where name_on_order is not null;


ALTER TABLE SMOOTHIES.PUBLIC.ORDERS 
    ADD COLUMN ORDER_FILLED BOOLEAN DEFAULT FALSE;

UPDATE SMOOTHIES.PUBLIC.ORDERS
    SET ORDER_FILLED = TRUE
    WHERE NAME_ON_ORDER IS NULL;


SELECT * FROM SMOOTHIES.PUBLIC.ORDERS;

