-- numTuples
WITH TupleCounts AS (
        SELECT 'country' as TableName, COUNT(*) as NumberOfTuples FROM country
        UNION ALL
        SELECT 'region' as TableName, COUNT(*) as NumberOfTuples FROM region
        UNION ALL
        SELECT 'developmentindicator' as TableName, COUNT(*) as NumberOfTuples FROM developmentindicator
        UNION ALL
        SELECT 'foreignaid' as TableName, COUNT(*) as NumberOfTuples FROM foreignaid
        UNION ALL
        SELECT 'mentalhealthandliteracy' as TableName, COUNT(*) as NumberOfTuples FROM mentalhealthandliteracy
        UNION ALL
        SELECT 'migrationandrefugees' as TableName, COUNT(*) as NumberOfTuples FROM migrationandrefugees
        UNION ALL
        SELECT 'militaryexpenditure' as TableName, COUNT(*) as NumberOfTuples FROM militaryexpenditure
        UNION ALL
        SELECT 'personalofficialassistance' as TableName, COUNT(*) as NumberOfTuples FROM personalofficialassistance
        UNION ALL
        SELECT 'povertyandincome' as TableName, COUNT(*) as NumberOfTuples FROM povertyandincome
        UNION ALL
        SELECT 'safewateraccess' as TableName, COUNT(*) as NumberOfTuples FROM safewateraccess
        UNION ALL
        SELECT 'vaccination' as TableName, COUNT(*) as NumberOfTuples FROM vaccination
        UNION ALL
        SELECT 'workinghours' as TableName, COUNT(*) as NumberOfTuples FROM workinghours
    )
    SELECT TableName, NumberOfTuples
    FROM TupleCounts
    UNION ALL
    SELECT 'TotalNumberOfTuples' as TableName, SUM(NumberOfTuples) as NumberOfTuples
    FROM TupleCounts;

-- totalNumTuples
SELECT SUM(x.NumberOfTuples) as NumberOfTuples FROM (
        SELECT 'country' as TableName, COUNT(*) as NumberOfTuples FROM country
        UNION ALL
        SELECT 'region' as TableName, COUNT(*) as NumberOfTuples FROM region
        UNION ALL
        SELECT 'developmentindicator' as TableName, COUNT(*) as NumberOfTuples FROM developmentindicator
        UNION ALL
        SELECT 'foreignaid' as TableName, COUNT(*) as NumberOfTuples FROM foreignaid
        UNION ALL
        SELECT 'mentalhealthandliteracy' as TableName, COUNT(*) as NumberOfTuples FROM mentalhealthandliteracy
        UNION ALL
        SELECT 'migrationandrefugees' as TableName, COUNT(*) as NumberOfTuples FROM migrationandrefugees
        UNION ALL
        SELECT 'militaryexpenditure' as TableName, COUNT(*) as NumberOfTuples FROM militaryexpenditure
        UNION ALL
        SELECT 'personalofficialassistance' as TableName, COUNT(*) as NumberOfTuples FROM personalofficialassistance
        UNION ALL
        SELECT 'povertyandincome' as TableName, COUNT(*) as NumberOfTuples FROM povertyandincome
        UNION ALL
        SELECT 'safewateraccess' as TableName, COUNT(*) as NumberOfTuples FROM safewateraccess
        UNION ALL
        SELECT 'vaccination' as TableName, COUNT(*) as NumberOfTuples FROM vaccination
        UNION ALL
        SELECT 'workinghours' as TableName, COUNT(*) as NumberOfTuples FROM workinghours
    ) x;



-- poverty
SELECT DISTINCT R.regionName AS region,  
       countryData.year AS year, 
       AVG(countryData.povertyRate) AS value 
FROM ( 
    SELECT DISTINCT PAI.cntryID, PAI.year, AVG(PAI.HEADCOUNT) AS povertyRate 
    FROM PovertyAndIncome PAI 
    JOIN DevelopmentIndicator DI ON PAI.cntryID = DI.cntryID AND PAI.year = DI.year AND PAI.INDID = DI.INDID 
    WHERE DI.POPULATION > 0 AND PAI.HEADCOUNT > 0 
    GROUP BY PAI.cntryID, PAI.year 
    ORDER BY PAI.cntryID, PAI.year 
) countryData 
JOIN ( 
    SELECT DISTINCT subquery.year, AVG(subquery.povertyRate) AS GlobalAveragePovertyRate 
    FROM ( 
        SELECT DISTINCT PAI.cntryID, PAI.year, (PAI.HEADCOUNT) AS povertyRate 
        FROM PovertyAndIncome PAI 
        JOIN DevelopmentIndicator DI ON PAI.cntryID = DI.cntryID AND PAI.year = DI.year AND PAI.INDID = DI.INDID 
        WHERE DI.POPULATION > 0 AND PAI.HEADCOUNT > 0 
    ) subquery 
    WHERE subquery.year >= 1960 
    GROUP BY subquery.year 
    ORDER BY subquery.year 
) GlobalAverage ON countryData.year = GlobalAverage.year 
JOIN Country C ON countryData.cntryID = C.cntryID 
JOIN Region R ON C.regID = R.regID 
WHERE countryData.PovertyRate > GlobalAverage.GlobalAveragePovertyRate 
GROUP BY R.regionName, countryData.year 
ORDER BY region, year;

-- workHours
SELECT DISTINCT R.regionName AS region, 
       WH.year AS year, 
       AVG(WH.annualWorkHrsWorker) AS value 
    FROM Region R 
    JOIN Country C ON R.regID = C.regID 
    JOIN WorkingHours WH ON C.cntryID = WH.cntryID 
    JOIN DevelopmentIndicator DI ON WH.indId = DI.indId AND WH.cntryID = DI.cntryID AND WH.year = DI.year 
    WHERE WH.ANNUALWORKHRSWORKER IS NOT NULL AND WH.ANNUALWORKHRSWORKER > 0 
    GROUP BY R.regionName, WH.year 
    ORDER BY region, year;



-- vaccination
WITH VaccinationRateChange AS (
    SELECT V1989.cntryID, (V2000.percImmunized - V1989.percImmunized) AS rate_change
    FROM Vaccination V1989
    JOIN Vaccination V2000 ON V1989.cntryID = V2000.cntryID
    WHERE V1989.year = 1989 AND V2000.year = 2000
),

BiggestDecreaseCountries AS (
    SELECT cntryID
    FROM VaccinationRateChange
    ORDER BY rate_change
    FETCH FIRST 5 ROWS ONLY
),

EarliestNurseMidwifeData AS (
    SELECT cntryID, MIN(year) AS earliest_year
    FROM DevelopmentIndicator
    WHERE indicatorName = 'Nurses and midwives (per 1,000 people)' AND cntryID IN (SELECT cntryID FROM BiggestDecreaseCountries)
    GROUP BY cntryID
),

LatestNurseMidwifeData AS (
    SELECT cntryID, MAX(year) AS latest_year
    FROM DevelopmentIndicator
    WHERE indicatorName = 'Nurses and midwives (per 1,000 people)' AND cntryID IN (SELECT cntryID FROM BiggestDecreaseCountries)
    GROUP BY cntryID
),

NurseMidwifeChange AS (
    SELECT E.cntryID, (L.indicatorValue - E.indicatorValue) AS nurse_midwife_change
    FROM DevelopmentIndicator E
    JOIN DevelopmentIndicator L ON E.cntryID = L.cntryID
    WHERE E.year IN (SELECT earliest_year FROM EarliestNurseMidwifeData WHERE cntryID = E.cntryID) 
      AND L.year IN (SELECT latest_year FROM LatestNurseMidwifeData WHERE cntryID = L.cntryID)
      AND E.indicatorName = 'Nurses and midwives (per 1,000 people)' AND L.indicatorName = 'Nurses and midwives (per 1,000 people)'
      AND E.cntryID IN (SELECT cntryID FROM BiggestDecreaseCountries)
)

SELECT C.countryName, NMC.nurse_midwife_change
FROM NurseMidwifeChange NMC
JOIN Country C ON NMC.cntryID = C.cntryID
ORDER BY C.countryName;


-- literacy
WITH CountryLiteracyGroups AS (
    SELECT MH.year, C.cntryID,
           CASE
               WHEN MH.literacyRateAdult >= 90 THEN 'High'
               ELSE 'Lower or Average'
           END AS literacy_group
    FROM MentalHealthAndLiteracy MH
    JOIN Country C ON MH.cntryID = C.cntryID
    WHERE MH.year >= 1990
),

MentalHealthChange AS (
    SELECT CLG.year, CLG.literacy_group,
           AVG(MH.shareMentalDisorder) AS avg_mental_health_change
    FROM CountryLiteracyGroups CLG
    JOIN MentalHealthAndLiteracy MH ON CLG.cntryID = MH.cntryID AND CLG.year = MH.year
    GROUP BY CLG.year, CLG.literacy_group
)

SELECT MHC.year, MHC.literacy_group, MHC.avg_mental_health_change
FROM MentalHealthChange MHC
ORDER BY MHC.year, MHC.literacy_group;

-- water
WITH UnsafeWaterDeaths AS (
SELECT SWA.year, SUM(SWA.totalDeaths) AS total_deaths
FROM SafeWaterAccess SWA
WHERE SWA.year >= 1990
GROUP BY SWA.year
)

SELECT year, total_deaths
FROM UnsafeWaterDeaths
ORDER BY year;



-- military
WITH BillionDollarDefenseCountries AS (
    SELECT ME.cntryID
    FROM MilitaryExpenditure ME
    WHERE ME.year BETWEEN 1959 AND 2019
    GROUP BY ME.cntryID
    HAVING MIN(ME.totalMilitaryExpenditure) > 1000000000
),

IncomeInequality AS (
    SELECT PAI.year, PAI.cntryID, PAI.giniIndex
    FROM PovertyAndIncome PAI
)

SELECT II.year, AVG(II.giniIndex) AS avg_income_inequality
FROM BillionDollarDefenseCountries BDDC
JOIN IncomeInequality II ON BDDC.cntryID = II.cntryID
WHERE II.year BETWEEN 1959 AND 2019
GROUP BY II.year
ORDER BY II.year;



-- migration
WITH RefugeeChange AS (
    SELECT cntryID, SUM(MigrantValue) AS refugee_change
    FROM MigrationAndRefugees
    WHERE (year = 2001 OR year = 2002) AND typeOfMigrants  = 'Refugees by origin'
    GROUP BY cntryID
    HAVING COUNT(year) = 2
),

TopRefugeeChangeCountries AS (
    SELECT cntryID
    FROM (
        SELECT cntryID, refugee_change, ROW_NUMBER() OVER (ORDER BY refugee_change) AS rn_dec, ROW_NUMBER() OVER (ORDER BY refugee_change DESC) AS rn_inc
        FROM RefugeeChange
    )
    WHERE rn_dec <= 5 OR rn_inc <= 5
),

TotalMilitaryExpenditure AS (
    SELECT cntryID, year, SUM(totalMilitaryExpenditure) AS total_expenditure
    FROM MilitaryExpenditure
    WHERE year BETWEEN 1959 AND 2019
    GROUP BY cntryID, year
)

SELECT C.countryName, TME.year, TME.total_expenditure
FROM TotalMilitaryExpenditure TME
JOIN TopRefugeeChangeCountries TRCC ON TME.cntryID = TRCC.cntryID
JOIN Country C ON TME.cntryID = C.cntryID
ORDER BY C.countryName, TME.year;



-- immigrants
SELECT
    C.countryName,
    R.regionName,
    PA.year,
    SUM(PA.numberOfImmigrants) AS total_immigrants
FROM
    Country C
    INNER JOIN Region R ON C.regID = R.regID
    INNER JOIN PersonalOfficialAssistance PA ON C.cntryID = PA.cntryID
WHERE
    PA.year = 2009
GROUP BY
    C.countryName,
    R.regionName,
    PA.year
ORDER BY
    total_immigrants DESC;



-- assistance
WITH HighImmigrationCountries AS (
    SELECT year, cntryID
    FROM PersonalOfficialAssistance
    WHERE numberOfImmigrants > (SELECT AVG(numberOfImmigrants) FROM PersonalOfficialAssistance) 
),

ODAReceivedByHighImmigration AS (
    SELECT HIC.year, SUM(FA.aidReceivedTotalUSDollars) AS total_ODA_received
    FROM HighImmigrationCountries HIC
    JOIN ForeignAid FA ON HIC.cntryID = FA.cntryID AND HIC.year = FA.year
    WHERE HIC.year BETWEEN 1990 AND 2020
    GROUP BY HIC.year
)

SELECT year, total_ODA_received
FROM ODAReceivedByHighImmigration
ORDER BY year;
