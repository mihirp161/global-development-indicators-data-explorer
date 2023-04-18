--*************************************************************--
/* CIS4301, Spring 2023; GROUP 04's DDL SCRIPT*/
/* Any questions?! Please message Mihir Patel. Thank you :)*/
--*************************************************************--

------------------------------------------------------------------------------
/* DROP*/
------------------------------------------------------------------------------

DROP TABLE Region CASCADE CONSTRAINTS;
DROP TABLE Country CASCADE CONSTRAINTS;
DROP TABLE DevelopmentIndicator CASCADE CONSTRAINTS;
DROP TABLE PovertyAndIncome CASCADE CONSTRAINTS;
DROP TABLE PersonalOfficialAssistance CASCADE CONSTRAINTS;
DROP TABLE MigrationAndRefugees CASCADE CONSTRAINTS;
DROP TABLE ForeignAid CASCADE CONSTRAINTS;
DROP TABLE MilitaryExpenditure CASCADE CONSTRAINTS;
DROP TABLE SafeWaterAccess CASCADE CONSTRAINTS;
DROP TABLE MentalHealthAndLiteracy CASCADE CONSTRAINTS;
DROP TABLE Vaccination CASCADE CONSTRAINTS;
DROP TABLE WorkingHours CASCADE CONSTRAINTS;

------------------------------------------------------------------------------
/* CREATE AND ALTER*/
------------------------------------------------------------------------------

CREATE TABLE Region (
     regID VARCHAR2(10) PRIMARY KEY NOVALIDATE,
     regionName VARCHAR2(80),
     altRegionName VARCHAR(80)
);


CREATE TABLE Country (
     cntryID VARCHAR2(10) PRIMARY KEY NOVALIDATE,
     regID VARCHAR2(10),
     countryName VARCHAR2(100),
     countryName_1 VARCHAR2(100),
     countryName_2 VARCHAR2(100),
     countryName_3 VARCHAR2(100),
     currencyUnit VARCHAR2(100),
     debtReportStatus VARCHAR2(150),
     incomeGroup VARCHAR2(100),
     lendingGroup VARCHAR2(150) 
);

ALTER TABLE Country ADD CONSTRAINT FK_CountryREFRegion
  FOREIGN KEY (regID) REFERENCES Region(regID)
  INITIALLY DEFERRED DEFERRABLE;
  
CREATE TABLE DevelopmentIndicator (
     indID VARCHAR2(255) ,
     cntryID VARCHAR2(10),
     year INTEGER,
     indicatorValue FLOAT,
     indicatorName VARCHAR2(255),
     topic VARCHAR2(255),
     unitsOfMeasure VARCHAR2(255),
     relatedIndicator VARCHAR2(255),
     periodicity VARCHAR2(255),
     limitException VARCHAR2(1200),
     develRelevance VARCHAR2(1200),
     statsMethodology VARCHAR2(255), 
     aggregateMethod VARCHAR2(255), 
     population FLOAT
);

ALTER TABLE DevelopmentIndicator ADD CONSTRAINT FK_CountryREFDevelopmentIndicator
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
  
  
CREATE TABLE PovertyAndIncome (
     indID VARCHAR2(255),
     cntryID VARCHAR2(10),
     year INTEGER,
     watts FLOAT,
     welfareType VARCHAR2(100),---
     povertyLine FLOAT,
     povertySeverity FLOAT,
     mean FLOAT,
     decile1to9 VARCHAR2(225), 
     decile1to9Value FLOAT, 
     mld VARCHAR2(255),
     purchasingPowerParities FLOAT, 
     gdp FLOAT,
     giniIndex FLOAT,
     median FLOAT,
     povertyGap FLOAT, 
     headCount FLOAT--,
     --gp4_key VARCHAR2(355),
     --CONSTRAINT PK_CountryREFPovertyAndIncome PRIMARY KEY (indID, cntryID, year) --COMPUND KEY: TO DO
     --CONSTRAINT PK_CountryREFPovertyAndIncome PRIMARY KEY (gp4_key)
);

ALTER TABLE PovertyAndIncome ADD CONSTRAINT FK_CountryREFPovertyAndIncome
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
 

 
 CREATE TABLE PersonalOfficialAssistance (
     indID VARCHAR2(255),
     cntryID VARCHAR2(10),
     year INTEGER,
     personalRemittancesReceived FLOAT,
     netAssistanceReceived FLOAT,
     immigrationStockShareyPercOfPop VARCHAR2(255),
     numberOfImmigrants INTEGER
);

ALTER TABLE PersonalOfficialAssistance ADD CONSTRAINT FK_CountryREFPersonalOfficialAssistance
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
  
  
CREATE TABLE MigrationAndRefugees (
     indID VARCHAR2(255),
     cntryID VARCHAR2(10),
     year INTEGER,
     remittancePercentOfGDP FLOAT,
     typeOfMigrants VARCHAR2(255),
     MigrantValue FLOAT
);


ALTER TABLE MigrationAndRefugees ADD CONSTRAINT FK_CountryREFMigrationAndRefugees
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;


CREATE TABLE ForeignAid (
     indID VARCHAR2(255),
     cntryID VARCHAR2(10),
     year INTEGER,
     aidGivenPercentOfGNI FLOAT, 
     aidReceivedTotalUSDollars FLOAT, 
     aidReceivedPerPersonUSDollars FLOAT,
     aidGivenUSDollars FLOAT,  
     aidGivenPerPersonUSDollars FLOAT,
     aidReceivedPercentOfGNI FLOAT  
 );

ALTER TABLE ForeignAid ADD CONSTRAINT FK_CountryREFForeignAid
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
  
  
CREATE TABLE MilitaryExpenditure (
     indID VARCHAR2(255),
     cntryID VARCHAR2(10),
     year INTEGER,
     totalMilitaryExpenditure INTEGER,
     armedForcesPersonnelPercentTotalLaborForce FLOAT,
     militaryExpenditurePerCapita FLOAT,
     armedForcesSharePopulation FLOAT,
     militaryExpenditureShareGDP FLOAT,
     armedForcesPersonnel INTEGER
);

ALTER TABLE MilitaryExpenditure ADD CONSTRAINT FK_CountryREFMilitaryExpenditure
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
  


CREATE TABLE SafeWaterAccess (
     indID VARCHAR2(255),
     cntryID VARCHAR2(10),
     year INTEGER,
     typeOfDeaths VARCHAR2(255),
     --sex CHAR, -- Not present, looked into source data, but numbers are for both genders/sex
     ageGroup VARCHAR2(255),
     totalDeaths FLOAT -- added a value column
     --riskFactor VARCHAR2(255) -- riskFactor should go under the TypeOfDeaths
);

ALTER TABLE SafeWaterAccess ADD CONSTRAINT FK_CountryREFSafeWaterAccess
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
  
  

CREATE TABLE MentalHealthAndLiteracy (
     indID VARCHAR2(255),
      cntryID VARCHAR2(10),
     year INTEGER,
     suicideRates FLOAT,
     literacyRateInYouthTotal FLOAT,
     literacyRateAdult FLOAT,
     shareSchizophernia FLOAT,
     shareAnxietyDisorder FLOAT,
     shareDepression FLOAT, 
     shareBipolarDisorder FLOAT,
     shareSubstanceDisorder FLOAT,
     shareMentalDisorder FLOAT
);

ALTER TABLE MentalHealthAndLiteracy ADD CONSTRAINT FK_CountryREFMentalHealthAndLiteracy
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
  
  

CREATE TABLE Vaccination (
     indID VARCHAR2(255),
     cntryID VARCHAR2(10),
     year INTEGER,
     typesOfVaccineCoverage VARCHAR2(255),
     numNursesAndCMSPer1kPpl NUMBER,
     percImmunized FLOAT,
     sharePplNeutralVaccAreSafe FLOAT,
     sharePplAgreeVaccAreSafe FLOAT,
     --childhoodVaccinePolicy VARCHAR2(255), -- Only 2019 is present, creates outliers and unuseful
     trusdtInMedProfessional FLOAT,
     sharePplDisagreeVaccAreSafe FLOAT
);

ALTER TABLE Vaccination ADD CONSTRAINT FK_CountryREFVaccination
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;
  


CREATE TABLE WorkingHours (
     indID VARCHAR2(255),
      cntryID VARCHAR2(10),
     year INTEGER,
     prodOutputPerHrsWorked FLOAT,
     annualWorkHrsWorker FLOAT,
     gdpPerCapita FLOAT,
     avgAnnuWorkHrsPerWorker FLOAT
); 


ALTER TABLE WorkingHours ADD CONSTRAINT FK_CountryREFWorkingHours
  FOREIGN KEY (cntryID) REFERENCES Country(cntryID) 
  INITIALLY DEFERRED DEFERRABLE;

