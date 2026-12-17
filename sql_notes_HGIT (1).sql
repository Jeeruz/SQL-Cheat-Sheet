--------------------------------------------------------------------------------------------------------------
-- the substring() function extracts the substring 
-- from the specified string based on the specified location.
select substring('hi, you are on sqlshack.com', 16, 12)

--------------------------------------------------------------------------------------------------------------
-- the charindex() function returns the substring position inside the specified string. 
-- it works reverse to the substring function. 
-- the substring() returns the string from the starting position however the charindex returns the substring position.
select charindex('sqlshack.com', 'this is sqlshack.com' collate latin1_general_cs_as)

--------------------------------------------------------------------------------------------------------------
-- the patindex() function looks for the first occurrence of a pattern in the input string and
-- returns the starting position of it.
select patindex('%s%', 'this is sqlshack.com') 

--------------------------------------------------------------------------------------------------------------
-- divide strings per word 
declare @tags nvarchar(400) = 'mary had a little lamb'  
select value from string_split(@tags, ' ')    

--------------------------------------------------------------------------------------------------------------
-- while loop example
-- syntax:
-- while condition
-- begin
--    {...statements...}
-- end

declare @counter int 
set @counter=1
while ( @counter <= 10)
begin
    print 'the counter value is = ' + convert(varchar,@counter)
    set @counter  = @counter  + 1
end

--------------------------------------------------------------------------------------------------------------
-- create db cursor
-- create parameters
declare @name varchar(50) -- database name 
declare @id  uniqueidentifier           -- database name 

-- declare the cursor
declare db_cursor cursor for 
-- select should match the number of parameters and datatype that are going to be used
 select top 10 
        c.company,c.idcompany
   from company c

-- store cursor values from select into the parameters
   open db_cursor  
  fetch next from db_cursor into @name,@id

-- start process here
  while @@fetch_status = 0  
  begin    
        -- do actions here
        select @name,@id

        -- fetch the next record from theloop
        fetch next from db_cursor into @name,@id
    end

-- close the cursor
close db_cursor  
deallocate db_cursor 

-- while loop example
-- syntax:
-- while condition
-- begin
--    {...statements...}
-- end

declare @counter int 
set @counter=1
while ( @counter <= 10)
begin
    print 'the counter value is = ' + convert(varchar,@counter)
    set @counter  = @counter  + 1
end

-- check if string is numeric
declare @str varchar(50)='50'--'asdarew345'
select 1 where @str not like '%[^0-9]%'

if '1' not like '%[^0-9]%'
begin
     select 'works'
end

-- temporary tables
create table #test (

	product_name nvarchar(50),

)
insert into #test values('jeff')
select product_name from #test
drop table #test

-- replace string with some characters 
select replace('sql tutorial', 't', 'm');

-- How to extract details from a JSON output
-- Process variables  
declare @json_output nvarchar(max) = 
'
{
    "@odata.context": "https://histest.hartmann-ag.com/indicium/iam/iam/$metadata#usr",
    "value": [
        {
            "usr_id": "Jefferson",
            "email": "jefferson.dela.cruz@hartmann-global-it.com"
        }
    ]
}
'

     -- create a temporary table
     declare @iam_user table
     (
      iam_user                   nvarchar(250)
     ,email_address              nvarchar(250)      
     )
     ;
     
     -- create a cte and extract jason information 
     with rest_result
     (
      iam_user
     ,email_address
     )
     as 
     (
      select 
            jo.iam_user
           ,jo.email_address
     
      from openjson(@json_output, '$.value')
      with (
             iam_user            varchar(250) '$.usr_id'
            ,email_address       varchar(250) '$.email'
           ) jo
     )
     
     -- insert into variable table the values 
     insert into @iam_user
     (
      iam_user
     ,email_address
     )
     select rr.iam_user             -- iam_user
           ,rr.email_address        -- email_address
     from rest_result rr
     ;
     
     select * from @iam_user
     
-- Always add this to update or delete statements 
select @@trancount -- this will check if there is a transaction 
begin tran -- this will create a save point, creates a transaction

update product set cost = 250 where id = 1 -- sample update statement to watch out for 

rollback -- this will go back to the state of the savepoint 
commit   -- this will commit the statement made before the 'begin tran'

-- Dynamic SQL 
declare @sql_open_key nvarchar(max)
set @sql_open_key = 'select * from employees'                  
exec sp_executesql @sql_open_key

-- Select Table details in the db 
select *
from information_schema.columns
where table_name = 'student'

-- Change column data type 
ALTER TABLE activity
ALTER COLUMN timestamp DECIMAL(10,3);

-- Statement
WITH cte_name (column1, column2, ...)
AS (
    SELECT column1, column2, ...
    FROM table_name
    WHERE condition
)
SELECT *
FROM cte_name;
