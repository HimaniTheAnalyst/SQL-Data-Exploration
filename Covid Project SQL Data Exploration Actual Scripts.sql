-- 1) Collect Covid Data and make separate file one CovidDeaths and CovidVaccinations                        
-- 2) Import files CovidDeaths and CovidVaccinations from wizard.

Select *
FROM [SQL Data Exploration].dbo.CovidDeaths
Order By 3, 4

Select *
FROM [SQL Data Exploration].dbo.CovidVaccinations
Order By 3, 4

Select Location, date, total_cases, new_cases, total_deaths, population 
FROM [SQL Data Exploration].dbo.CovidDeaths
Order By 1, 2

-- Notes: to understand project query & logic to find percentage in details
-- Looking at cases total cases vs total deaths
Select Location, date, total_cases, total_deaths,
 CASE 
        WHEN total_cases = 0 THEN 0
        ELSE (total_deaths * 100 / total_cases) 
        END AS DeathPercentage
FROM [SQL Data Exploration].dbo.CovidDeaths
Order By 1, 2

-- in my case some 0 values are in total_cases and in total_deaths too 
-- so we handle this situation as : (total_deaths * 100.0 / total_cases)

-- 🔍 Difference:
-- If total_deaths and total_cases are integers,
-- (total_deaths / total_cases) performs integer division first (resulting in 0 for most cases), then multiplies by 100.
-- (total_deaths * 100.0 / total_cases) introduces 100.0 (a float), forcing floating-point division, so you get correct decimal percentages.

-- ✅ Example:
-- Assume total_deaths = 50, total_cases = 1000.
-- 1.(total_deaths / total_cases) * 100
--(50 / 1000) = 0 (integer division) → 0 * 100 = 0.
-- 2.(total_deaths * 100.0 / total_cases)
-- (50 * 100.0 / 1000) = 5000.0 / 1000 = 5.0.

-- So the second method is correct if you want actual percentages. 
-- if total_deaths is zero it work perfectly with 2nd method
-- example : 
-- total_deaths = 0  
-- total_cases = 1000

-- Then:
-- (total_deaths * 100.0 / total_cases)
-- (0 * 100.0 / 1000)
-- (0 / 1000)
-- 0.0

-- ✅ So it works fine when total_deaths = 0 → percentage = 0%.

-- why we need this to do in this way ( total_deaths * 100.0 / total_cases) we can do this (total_deaths / total_cases) * 100 as we have said WHEN total_cases = 0 THEN 0 ?
-- ans : then both formulas are mathematically equivalent because we’ve removed the risk of dividing by zero. With this:

-- CASE 
        -- WHEN total_cases = 0 THEN 0

-- Why do most people use (total_deaths * 100.0 / total_cases)
-- Two main reasons:
-- 1.	Prevent integer division by mistake:
-- If total_deaths and total_cases are integers,
-- (total_deaths / total_cases) would do integer division first (result = 0 if deaths < cases), then multiply by 100 → always 0 for small percentages.

--Multiplying by 100.0 first forces floating-point math early.

--2.Readability and consistency:
--It’s a common pattern in SQL to multiply first, divide later.
--If your columns are floats or decimals, both ways are fine. Both methods give same result because floating-point math is already in play.

-- If your columns are integers, then (total_deaths * 100.0 / total_cases) is safer.
--So yes, (total_deaths * 100.0 / total_cases) is the safe and precise approach across all cases.

--✅ Case 1: Columns are integers
--total_deaths = 50
--total_cases  = 1000

--Method A → (total_deaths / total_cases) * 100
--Step 1: total_deaths / total_cases = 50 / 1000 = 0  (because both are integers → integer division!)
--Step 2: 0 * 100 = 0
--❌ Result = 0% (completely wrong)

--Method B → (total_deaths * 100.0 / total_cases) Step 1: total_deaths * 100.0 = 50 * 100.0 = 5000.0 (notice 100.0 makes it float!)
--Step 2: 5000.0 / total_cases = 5000.0 / 1000 = 5.0
--✅ Result = 5.0% (correct)

--✅ 1. FLOAT
--    •  Approximate number using binary floating-point representation.
--        •  Can store extremely large or small numbers, but might introduce tiny rounding errors.
--        •  So  if we use Float in formula might actually be stored like
--             1000.7500000000001

--✅ What is DECIMAL (or NUMERIC)?
--      •  Fixed precision and scale → exact numbers
--      •  Example:  DECIMAL(10,2) so in this case
--           •  10 → total digits allowed
--            • 2 → digits after the decimal point
--         Result is exactly rounded to 2 decimal places,
--         ex - 1000.75

--Query 1 
--SELECT Location, date, total_cases, total_deaths, 
-- CASE 
--        WHEN total_cases = 0 THEN 0
--        ELSE (total_deaths * 100.0 / total_cases)  
-- END AS DeathPercentage
--FROM [SQL Data Exploration].dbo.CovidDeaths
--ORDER BY 1, 2

--FLOAT can have many decimal places and small rounding errors, e.g., 12.499999999999. Many decimals, can be messy

--Query 2 : 
--SELECT Location, date, total_cases, total_deaths, 
-- CASE 
--        WHEN total_cases = 0 THEN 0
--        ELSE (CAST(total_deaths AS FLOAT) * 100) / total_cases
--END AS DeathPercentage
--FROM [SQL Data Exploration].dbo.CovidDeaths
--ORDER BY 1, 2

--Query3 :
--SELECT Location, date, total_cases, total_deaths, 
-- CASE 
--        WHEN total_cases = 0 THEN 0
--        ELSE (CAST(total_deaths AS FLOAT) * 100.0) / total_cases
-- END AS DeathPercentage
--FROM [SQL Data Exploration].dbo.CovidDeaths
--ORDER BY 1, 2

--Both query 2 and Query 3 is correct, 
--🔍 Internal execution order: 
--SQL applies operator precedence:
--query 3 If you want maximum clarity and safety, use Query 3 because CAST(total_deaths AS FLOAT) converts total_deaths to a float. 100.0 ensures floating-point math (even if you forgot to cast). / total_cases applies division.

--Qquery4: SELECT Location, date, total_cases, total_deaths,
-- CASE
--        WHEN total_cases = 0 THEN 0 
--        ELSE CAST((total_deaths * 100.0 / total_cases) AS DECIMAL(10,2))
-- END AS DeathPercentage
--FROM [SQL Data Exploration].dbo.CovidDeaths
--ORDER BY 1, 2

--✅ This query4  is  Cleanest & most professional and gives exact 2 decimals. Giving clean, readable percentages like 0.35, 12.50.

--Query5 – ( just to understand )
--CASE
--    WHEN total_cases = 0 THEN 0 
--    ELSE CAST((CAST(total_deaths AS FLOAT) * 100.0 / total_cases) AS DECIMAL(10,2))
--END AS DeathPercentage

--✔ Why this works:
--1. Inner CAST: CAST(total_deaths AS FLOAT) ensures floating-point math, even if total_deaths is an integer.
--2. Multiply and divide normally: (FLOAT value * 100.0 / total_cases)
--3. Outer CAST: AS DECIMAL(10,2) to format the result to two decimal places.

--🔥 Shortcut: You don’t need the inner CAST if you use 100.0 because that already forces FLOAT:
--CAST((total_deaths * 100.0 / total_cases) AS DECIMAL(10,2))
--That’s simpler and does the same thing. That’s Query 4.


----------------------------------------------- Project work query ------------------------------------------

SELECT MIN(date) AS EarliestDate, MAX(date) AS LatestDate
FROM [SQL Data Exploration].dbo.CovidDeaths;

-----------------------------------------------------------------------------------
SELECT Location, date, total_cases, total_deaths, 
 CASE 
        WHEN total_cases = 0 THEN 0
        ELSE CAST(total_deaths AS FLOAT) * 100.0 / total_cases
 END AS DeathPercentage
FROM [SQL Data Exploration].dbo.CovidDeaths
ORDER BY 1, 2
--------------------------------------------------------------------------------------------------------------

-- shows likelihood of dying if you contract covid in your country
SELECT Location, date, total_cases, total_deaths,
 CASE
        WHEN total_cases = 0 THEN 0 
        ELSE CAST((total_deaths * 100.0 / total_cases) AS DECIMAL(10,2))
 END AS DeathPercentage
FROM [SQL Data Exploration].dbo.CovidDeaths
WHERE location like '%states'
ORDER BY 1, 2

----------------------------------------------------------------------------

-- looking at total cases vs population
 -- shows what percent of population got covid --
SELECT Location, date, Population, total_cases, 
 CASE
        WHEN total_cases = 0 THEN 0 
        ELSE CAST((total_cases * 100.0 / population ) AS DECIMAL(10,2))
 END AS PercentagePopulationInfected
FROM [SQL Data Exploration].dbo.CovidDeaths
WHERE location like '%states'
ORDER BY 1, 2
---------------------------------------------------------------------------------------------------------

-- looking at countries with Highest Infection Rate compared to Population
SELECT Location, Population, MAX(total_cases) AS HighestInfectionCount, 
 CASE
        WHEN MAX( total_cases) = 0 THEN 0 
        ELSE CAST(MAX ((total_cases * 100.0 / population )) AS DECIMAL(10,2))
 END AS PercentagePopulationInfected
FROM [SQL Data Exploration].dbo.CovidDeaths
-- WHERE Location IN ('United States', 'India', 'Brazil', 'Russia')
Group By Location, population
-- ORDER BY 1, 2
ORDER by PercentagePopulationInfected desc

--“This query effectively shows the portion of people living in this country at that time who were infected when the country saw its worst outbreak.”

-------------------------------------------------------------------------------------------------------------
-- Now to check data is in int, float, varchar go to file dbo.CovidDeaths -> then columns. 
--Eg it can be seen as total_deaths (nvchar(255), null) OR
--total_deaths (float, null) in my case its float but sometime can be varchar.

-- showing the countries with Highest Death count Per Population
 SELECT location, MAX(cast(total_deaths As int)) AS TotalDeathCount
 FROM [SQL Data Exploration].dbo.CovidDeaths
 Where continent is not null
 Group By location
 Order by TotalDeathCount desc


 Select *
 FROM [SQL Data Exploration].dbo.CovidDeaths
 ORDER BY 3, 4 

  --in coloumns of locations we can see Asia and in Continent again Asia.
  --where continent is null is not useful may be later but not now, we don’t want that data. & can use this in above all query.

  -- Let’s breaks things down by continent 

 SELECT continent, MAX(cast(total_deaths As int)) AS TotalDeathCount
 FROM [SQL Data Exploration].dbo.CovidDeaths
 Where continent  is not null
 Group By continent
 Order by TotalDeathCount desc

 --To CHECK ALL CONTINEnT WITH NULL AND NOT NULL
 Select continent
 FROM [SQL Data Exploration].dbo.CovidDeaths
 GROUP BY continent

 --Above query answering, For each continent, which country within that continent had the highest cumulative number of deaths, and what was that number. Use the locations in select and group by to see more.
 SELECT Location, continent, MAX(cast(total_deaths As int)) AS TotalDeathCount
 FROM [SQL Data Exploration].dbo.CovidDeaths
 Where continent is not null
 Group By Location, continent
 Order by TotalDeathCount desc

--To understand Max(): 
-- Here’s the detailed reasoning:
--•	MAX(total_deaths) within each group (continent) checks all rows for that continent.
--•	Since total_deaths is cumulative for each date, the maximum value will always come from the last reported day (or the day with the highest cumulative count).
--•	Therefore, it effectively gives you:
--“What is the highest single-country cumulative death count in that continent?”
--Example for Europe:
--Germany (Day 1): 10
--Germany (Day 2): 200
--Italy (Day 3): 150
--UK (Day 4): 500
--UK (Day 5): 700
--•	MAX(total_deaths) = 700 (UK on its peak day).
--Not the sum, just the biggest number in the set.

-----------------------------------------------------------------------------------------------------
 -- Global numbers

SELECT date, SUM(new_cases) 
FROM [SQL Data Exploration].dbo.CovidDeaths
Where continent is not null
Group By Date
ORDER BY 1, 2

-- To understand how this query works
--✅ Example Data:
--Imagine the table has these rows:
-- date	Location 	new_cases	continent
--2020-01-01	USA	10	North America
--2020-01-01	India	5	Asia
--2020-01-02	USA	20	North America
--2020-01-02	India	15	Asia
--2020-01-02	Brazil	5	South America
--•  Step 1: GROUP BY date
--It creates groups like:
--2020-01-01 → {USA, India}
--2020-01-02 → {USA, India, Brazil}
--•  Step 2: SUM(new_cases) for each group
--For 2020-01-01: 10 (USA) + 5 (India) = 15
--For 2020-01-02: 20 (USA) + 15 (India) + 5 (Brazil) = 40


--✅ Final Output:
--date	SUM (new_cases)
--2020-01-01	15
--2020-01-02	40


SELECT date, SUM(new_cases), sum(new_deaths)
FROM [SQL Data Exploration].dbo.CovidDeaths
Where continent is not null
Group By Date
ORDER BY Date


SELECT Date, SUM(new_cases) As TotalNewCases, SUM(new_deaths) AS TotalNewDeaths,
 CASE
        WHEN SUM(new_cases) = 0 THEN 0 
        ELSE CAST(
        CASE
        WHEN SUM(new_deaths) > SUM(new_cases) THEN 100.0
        ELSE (SUM(new_deaths) * 100.0 / SUM(new_cases))
        END AS DECIMAL(10,2))
 END AS DeathPercentage
FROM [SQL Data Exploration].dbo.CovidDeaths
Where continent is not null
Group By Date 
ORDER BY Date 

SELECT SUM(new_cases) As TotalNewCases, SUM(new_deaths) AS TotalNewDeaths,
 CASE
        WHEN SUM(new_cases) = 0 THEN 0 
        ELSE CAST(
        CASE
        WHEN SUM(new_deaths) > SUM(new_cases) THEN 100.0
        ELSE (SUM(new_deaths) * 100.0 / SUM(new_cases))
        END AS DECIMAL(10,2))
 END AS DeathPercentage
FROM [SQL Data Exploration].dbo.CovidDeaths
Where continent is not null

--✅ If you want overall result (all together) → keep it like this.
--✅ If you want per-day results → add GROUP BY Date.

--✅ This is the best practical approach for this metric in your case, because:
--•	Handles division by zero.
--•	Handles unrealistic spikes.
--•	Keeps precision.

--Imagine this simplified table after WHERE continent IS NOT NULL:
--Date	new_cases	new_deaths
--Day 1	2	1
--Day 2	3	2
--Day 3	0	1
--Now let’s compute:
--1.	SUM(new_cases) = 2 + 3 + 0 = 5
--2.	SUM(new_deaths) = 1 + 2 + 1 = 4
--TotalNewCases	TotalNewDeaths	DeathPercentage
--5	4	80.00%
--query solve : "What is the overall case fatality rate across all data?


-------------------------------------------------------------------------------------------------------------------------------------------------------
-- Looking at total population vs vaccinations

Select *
From [SQL Data Exploration]..CovidVaccinations

Select *
From [SQL Data Exploration]..CovidDeaths

Select *
From [SQL Data Exploration]..CovidDeaths dea
Join [SQL Data Exploration]..CovidVaccinations vac
on dea.location = vac.location
and dea.date = vac.date

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM (cast(vac.new_vaccinations as decimal)) Over ( Partition by dea.location)
From [SQL Data Exploration]..CovidDeaths dea
Join [SQL Data Exploration]..CovidVaccinations vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
order by 2,3

--How the query works:  For each row, it displays the current day's vaccinations AND the TotalDosesAdministered  for that location across all rows.

--Partition by location means:
--•	For Barbados, sum all new_vaccinations rows together:
--83 + 120 = 203
--So the result will look like this:
--continent	location	date	population	new_vaccinations	TotalDosesAdministered
--North America	Barbados	2023-03-08	281646	83	203
--North America	Barbados	2023-03-10	281646	120	203

--Now to understand Null:
--✅ Case 1: 
--SUM() ignores NULLs by default in SQL.
--That means:
--o	If new_vaccinations = NULL, it does not add anything to the TotalDosesAdministered
--o	It uses only non-null values.
--Example:
--Date	new_vaccinations	TotalDosesAdministered
--2023-03-08	83	83
--2023-03-09	NULL	83
--✅ TotalDosesAdministered stays at  83 on 2023-03-09 because NULL means "unknown", not 0.

--✅ Case 2: Can TotalDosesAdministered be NULL?
--Yes, but only in one situation:
--•	If ALL rows in that partition are NULL for new_vaccinations, then the SUM has nothing to add → result is NULL.
--Example:
--Date	new_vaccinations	TotalDosesAdministered
--2023-03-08	NULL	NULL
--2023-03-09	NULL	NULL
--2023-03-10	NULL	NULL
--✅ Here, because every value is NULL, SQL cannot even assume 0; the entire sum stays NULL.

--Updated Project Query:

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM (cast(vac.new_vaccinations as decimal)) Over ( Partition by dea.location
Order by dea.location, dea.Date)
From [SQL Data Exploration]..CovidDeaths dea
Join [SQL Data Exploration]..CovidVaccinations vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
order by 2,3

--inside the OVER() clause changes the behavior of the window function to running total (cumulative sum) for each location in date order.
--________________________________________
--✅ What our query now does:
--•	PARTITION BY dea.location → Restart the calculation for each country.
--•	ORDER BY dea.location, dea.date → Within each country, accumulate values in chronological order.
--•	So now you can clearly see how new vaccinations add up row by row over time for each country.

--✅ Example with data:
--location	date	new_vaccinations	TotalDosesAdministered
--Barbados	2023-03-08	83	83
--Barbados	2023-03-09	NULL	83
--Barbados	2023-03-10	120	203
--Barbados	2023-03-11	50	253
--✔ On 2023-03-08 → total = 83
--✔ On 2023-03-09 → stays 83 (NULL ignored)
--✔ On 2023-03-10 → 83 + 120 = 203
--✔ On 2023-03-11 → 203 + 50 = 253

-- first method how to get PercentDosesPerPopulation
-- Use CTE
With PopvsVac ( Continent, Location, Date, Population, New_vaccinations, TotalDosesAdministered)
As
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM (cast(vac.new_vaccinations as decimal)) Over ( Partition by dea.location
Order by dea.location, dea.Date) as TotalDosesAdministered
From [SQL Data Exploration]..CovidDeaths dea
Join [SQL Data Exploration]..CovidVaccinations vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
-- order by 2,3 order dosen't work here
)
Select *, 
Round ( 
(TotalDosesAdministered / population) * 100, 
2 
) As PercentDosesPerPopulation
From PopvsVac

--It answers the question:
--"How many doses have been administered compared to the population size?"
--Example:
--•	Population = 1,000
--•	TotalDosesAdministered = 1,500
--•	Percentage = (1500 / 1000) * 100 = 150%
--This means on average, each person received 1.5 doses.
--✅ So percent above 100% is correct in this context.
--Why TotalDosesAdministered increasing more than population :
--•  For each location, population is fixed (e.g., Barbados = 281,646).
--•  The query adds new_vaccinations day by day into a cumulative total.
--•  new_vaccinations = doses given that day, not unique people.
--•  Over time, the same person can appear multiple times in this sum because: They take first dose., Weeks/months later, second dose., Later, booster(s).
--Purpose to use Round : Limit the number of decimal places for readability.
--•	By default, SQL Server gives full precision.
--•	You can round to a fixed number of decimals:
--ROUND(number, 2)   -- rounds to 2 decimal places
--Example:
--SELECT ROUND(49.8779869106835, 2); -- Returns 49.88
--SELECT ROUND(201.570984770737, 2); -- Returns 201.57

--2 method how to get PercentDosesPerPopulation :

-- TEMP Table #PercentDosesPerPopulation
DROP TABLE IF EXISTS #DosePercentPerPopulation
CREATE TABLE #DosePercentPerPopulation
(
continent nvarchar(255),
location  nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
TotalDosesAdministered numeric
)
INSERT INTO #DosePercentPerPopulation
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM (cast(vac.new_vaccinations as decimal)) Over ( Partition by dea.location
Order by dea.location, dea.Date) as TotalDosesAdministered
From [SQL Data Exploration]..CovidDeaths dea
Join [SQL Data Exploration]..CovidVaccinations vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null

Select *, 
Round ( (TotalDosesAdministered / population) * 100, 2 ) As PercentDosesPerPopulation
From #DosePercentPerPopulation

-- to fix the round problem
Select *, 
Cast(Round ( (TotalDosesAdministered / population) * 100, 2) As Decimal(10,2)) As PercentDosesPerPopulation
From #DosePercentPerPopulation

-- CREATING VIEW TO STORE DATA FOR LATER VISUALIZATIONS

--Create View DosesTotalAdministered as
--Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
--SUM (cast(vac.new_vaccinations as decimal)) Over ( Partition by dea.location
--Order by dea.location, dea.Date) as TotalDosesAdministered
--From [SQL Data Exploration]..CovidDeaths dea
--Join [SQL Data Exploration]..CovidVaccinations vac
--on dea.location = vac.location
--and dea.date = vac.date
--where dea.continent is not null
---- order by 2,3 order dosen't work here

--Select *
--from DosesTotalAdministered


--WHEN RUN SEPARTELY OR TOGETHER ITS SHOWS AN ERROR 
--Incorrect syntax: 'CREATE VIEW' must be the only statement in the batch.

--TO SOLVE THIS ISSUE:
--USE GO AFTER ONE BATCH

--GO tells SQL Server: “End this batch here; start a new batch for the next statement.”

-- CREATING VIEW TO STORE DATA FOR LATER VISUALIZATIONS
CREATE VIEW AdministeredTotalDoses AS
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM (cast(vac.new_vaccinations as decimal)) Over ( Partition by dea.location
Order by dea.location, dea.Date) as TotalDosesAdministered
From [SQL Data Exploration]..CovidDeaths dea
Join [SQL Data Exploration]..CovidVaccinations vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null;
GO
-- order by 2,3 order dosen't work here

SELECT *
from AdministeredTotalDoses

--Now it is not temporary its permanent and this could be something that can be use for a visualization later.
