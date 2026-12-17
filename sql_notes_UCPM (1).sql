--SQL Examples

--Good Reference: https://www.w3schools.com/sql/sql_ref_sqlserver.asp

--Search Functions:##########################################################################################################################################################

--Ex 1:----------------------------------------------------------------------------------------------------------------------------------------------------------------------

select * from INFORMATION_SCHEMA.COLUMNS 
	where COLUMN_NAME like '%summary%' 
	order by TABLE_NAME

--Ex 2:----------------------------------------------------------------------------------------------------------------------------------------------------------------------

SELECT * FROM sysobjects 
	WHERE xtype = 'D' 
	AND name like 'DF_Table01_Copy%' --> Find Defaults

go

select top 1 * from dbo.Table02

--Basic Query Stuff:#########################################################################################################################################################

--Ex 1:----------------------------------------------------------------------------------------------------------------------------------------------------------------------

select * from dbo.Table03 --> Where clause
where Zip = '06828'

Update dbo.Table03 --> Update
Set Latitude = 1, Longitude = 1
Where Zip = '06828'

Select * from dbo.Table04

Insert into dbo.Table04 (YesNoID, Display) --> Insert
Values(3, 'Per')

delete from dbo.Table04
where YesNoID = 3

go

--Ex 2:----------------------------------------------------------------------------------------------------------------------------------------------------------------------

select *
	from dbo.Table05
	inner join dbo.Table06 --> Inner Join
		on Table06.SurveyDefinitionVersionGuid = Table05.SurveyDefinitionVersionGuid
	where Table05.City like '%Phoenix%'
	and Table06.GroupMethodId = 1

order by Table05.RecordCreatedZoned desc
go

select Table08.MailingState, Table07.CompanyName ,*
	from dbo.Table07
	join dbo.Table08
		on Table07.CompanyGuid = Table08.CompanyGuid
	where 
	(Table07.CompanyGuid = 'C7E9A7C5-BB30-4A9E-86D6-0004920C7E4C')
	and (Phone is not null)
	and Table08.IsDeleted = 0 --Important to not foul your data


	--And -> has to be both ( 1 and 2) -> Filtering by both statements
	--Or -> can be any (1 or 2 ) -> Filtering by either statement

--Intermediate Query Ideas:###################################################################################################################################################

--Ex 1:----------------------------------------------------------------------------------------------------------------------------------------------------------------------
declare @startDate as datetime; --> Declaring Variables
set @startDate = Dateadd(Month, Datediff(Month, 0, DATEADD(m, -60,
current_timestamp)), 0);
declare @endDate as datetime;
set @endDate = GETDATE();

with PolicyTotaled (PolicyProspectGuid, PolicyTotalInRange) as ( --> WITH Statement (Like a View)
    select PolicyProspectGuid, sum(Table11.PremiumTotal)
	from dbo.Table09
		inner join Table10
			on Table10.InvoiceGuid = Table09.InvoiceGuid
		inner join Table11
			on Table11.InvoiceGuid = Table09.InvoiceGuid
    where 
	Table09.IsInvoiced = 1
	and Table09.IsDeleted = 0
    group by PolicyProspectGuid
)
select DatePart(MONTH, Table02.EffectiveDateZoned) as 'Month', DatePart(YEAR, Table02.EffectiveDateZoned) as 'Year', --> Alias, Format, DateParts, Sum (Aggregation)
	format(Sum(PolicyTotaled.PolicyTotalInRange), 'C', 'en-us') as Total, '1' as QueryNum
	from PolicyTotaled --> Using Declared With
		inner join dbo.Table02
			on Table02.PolicyProspectGuid = PolicyTotaled.PolicyProspectGuid
		inner join dbo.Table12 
			on Table12.PackageGuid = Table02.PackageGuid
		inner join dbo.Table13
			on Table13.ProgramGuid = Table12.ProgramGuid
	where Table13.ProgramGuid = '10C86BC2-4768-4B0B-BFFD-3C15F34894B3' 
	and EffectiveDateZoned between @startDate and @endDate --> Using the declared variables
	and Table02.IsDeleted = 0
	and Table12.IsDeleted = 0
	group by DatePart(YEAR, Table02.EffectiveDateZoned), DatePart(MONTH, Table02.EffectiveDateZoned) --> Grouping by Year then Month
	order by DatePart(YEAR, Table02.EffectiveDateZoned), DatePart(MONTH, Table02.EffectiveDateZoned) --> Ordering them the same

go

--Ex 2:----------------------------------------------------------------------------------------------------------------------------------------------------------------------

declare @startDate as datetime; --> Declaring Variables
set @startDate = Dateadd(Month, Datediff(Month, 0, DATEADD(m, -60, --> Date Diff to Get A Certain amount of Months in future/past
current_timestamp)), 0);
declare @endDate as datetime;
set @endDate = GETDATE(); --> Gets current date

with PolicyTotaled (PolicyProspectGuid, PolicyTotalInRange) as (
    select PolicyProspectGuid, sum(Table11.RetainedIncome)
    from dbo.Table09
    inner join Table10
        on Table10.InvoiceGuid = Table09.InvoiceGuid
    inner join Table11
        on Table11.InvoiceGuid = Table09.InvoiceGuid
    where Table09.InvoicedAtZoned between @startDate and @endDate
    and Table09.IsInvoiced = 1
    group by PolicyProspectGuid
), PolicyTotaledWithFlags (PolicyProspectGuid, PolicyTotalInRange, IsOnlineFlag) as ( --> Stacked With Statements
    select PolicyProspectGuid, PolicyTotalInRange,
    case when exists ( --> Case When Statement
        select 1
        from dbo.Table14
        where Table14.BoundMethodId = 2
        and Table14.PolicyProspectGuid = PolicyTotaled.PolicyProspectGuid
    ) then 1 else 0 end as IsOnlineFlag
    from PolicyTotaled
)

(select 'Tanks Offline' as UCPM_Product, 'Renewal' as Renewal,
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange < 1000) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [$1,000 or less], 
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange >= 1000 and PolicyTotaledWithFlags.PolicyTotalInRange < 2500) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [$1,001-$2,500],
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange >= 2500 and PolicyTotaledWithFlags.PolicyTotalInRange < 10000) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [$2,500-$10,000],
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange >= 10000) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [Over $10,000]
	from PolicyTotaledWithFlags
		inner join dbo.Table02
			on Table02.PolicyProspectGuid = PolicyTotaledWithFlags.PolicyProspectGuid
		inner join dbo.Table12 
			on Table12.PackageGuid = Table02.PackageGuid
		inner join dbo.Table13
			on Table13.ProgramGuid = Table12.ProgramGuid
	where(PolicyTotaledWithFlags.IsOnlineFlag = 0 
		and ProgramName like '%Tank%' --> 'Like' Where Clause
		and Table02.UcpmRenewalStatusId = 1)
	group by ProgramName)

union --> Union Statement --> Joins Like Rows

(select 'Tanks Offline' as UCPM_Product, 'New Business' as Renewal,
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange < 1000) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [$1,000 or less], 
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange >= 1000 and PolicyTotaledWithFlags.PolicyTotalInRange < 2500) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [$1,001-$2,500],
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange >= 2500 and PolicyTotaledWithFlags.PolicyTotalInRange < 10000) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [$2,500-$10,000],
		format(Sum(case when (PolicyTotaledWithFlags.PolicyTotalInRange >= 10000) then PolicyTotaledWithFlags.PolicyTotalInRange else 0 end), 'C', 'en-us') as [Over $10,000]
	from PolicyTotaledWithFlags
		inner join dbo.Table02
			on Table02.PolicyProspectGuid = PolicyTotaledWithFlags.PolicyProspectGuid
		inner join dbo.Table12 
			on Table12.PackageGuid = Table02.PackageGuid
		inner join dbo.Table13
			on Table13.ProgramGuid = Table12.ProgramGuid
	where(PolicyTotaledWithFlags.IsOnlineFlag = 0 
		and ProgramName like '%Tank%'
		and Table02.UcpmRenewalStatusId = 2)
	group by ProgramName)

go


--Advanced Query Ideas:######################################################################################################################################################

--Ex 1:----------------------------------------------------------------------------------------------------------------------------------------------------------------------
With LastTouch (PolicyProspectGuid, DaysSinceLastTouch, TouchDate, RowNumber) as (
	select Table02.PolicyProspectGuid, DateDiff(Day, Table15.TouchDateZoned, GETDATE()), Table15.TouchDateZoned,
	ROW_NUMBER() OVER (PARTITION BY Table02.PolicyProspectGuid order by TouchDateZoned desc) as RowNum
	from dbo.Table15
		inner join dbo.Table02
			on Table02.PolicyProspectGuid = Table15.PolicyProspectGuid
	where Table02.IsDeleted = 0
)
select * from LastTouch
	where RowNumber = 1
	and TouchDate > '2021-08-01'

 go
