USE ROLE SYSADMIN;
USE WAREHOUSE COMPUTE_WH;
USE DATABASE SMOOTHIES;
USE SCHEMA PUBLIC;


-- create sequence order_seq
--     start = 1
--     increment = 2
--     ORDER 
--     comment = 'Provide a unique id for each smoothie order';


-- Truncate the Orders Table (We can't add a column with a UNIQUE ID if the table has rows in it already)
-- truncate table smoothies.public.orders; -- to create a clean slate


-- Add the Unique ID Column
alter table SMOOTHIES.PUBLIC.ORDERS 
    add column order_uid integer --adds the column
    default smoothies.public.order_seq.nextval  --sets the value of the column to sequence
    constraint order_uid unique enforced; --makes sure there is always a unique value in the column


select * from smoothies.public.orders;


-- perfecting the orders table definition
create or replace table smoothies.public.orders (
       order_uid integer default smoothies.public.order_seq.nextval,
       order_filled boolean default false,
       name_on_order varchar(100),
       ingredients varchar(200),
       constraint order_uid unique (order_uid),
       order_ts timestamp_ltz default current_timestamp()
);

select * from smoothies.public.orders;

