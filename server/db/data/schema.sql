CREATE TABLE Region (  
    regionID VARCHAR2(255) PRIMARY KEY NOT NULL,  
    regionName VARCHAR2(255)  
); 
 
CREATE TABLE Country (  
    countryID VARCHAR2(255) PRIMARY KEY NOT NULL,  
    regionID VARCHAR2(255) NOT NULL,  
    countryName VARCHAR2(255),  
    currencyUnit VARCHAR2(255)
); 
 
ALTER TABLE Country ADD CONSTRAINT FK_CountryREFRegion
  FOREIGN KEY (regionID) REFERENCES Region(regionID)
  INITIALLY DEFERRED DEFERRABLE;
  
CREATE TABLE DevelopmentIndicator (  
    indicatorID VARCHAR2(255) PRIMARY KEY NOT NULL,
    indicatorName VARCHAR2(255),  
    topic VARCHAR2(255),  
    unitsOfMeasure VARCHAR2(255)
); 
 
CREATE TABLE PovertyAndIncome (
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    watts INTEGER, 
    welfareType VARCHAR2(255), 
    povertyLine FLOAT, 
    povertySeverity VARCHAR2(255), 
    mean FLOAT, 
    decile1to9 FLOAT, 
    mld VARCHAR2(255), 
    purchasingPowerParities FLOAT, 
    gdp FLOAT, 
    giniIndex FLOAT, 
    median FLOAT, 
    povertyGap FLOAT, 
    headCount INTEGER, 
    PRIMARY KEY(indicatorID, countryID, year),
    FOREIGN KEY (indicatorID) REFERENCES DevelopmentIndicator(indicatorID),
    FOREIGN KEY (countryID) REFERENCES Country(countryID)
);

CREATE TABLE PersonalOfficialAssistance ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    personalRemittancesReceived FLOAT, 
    netAssistanceReceived FLOAT, 
    immigrationStockShare_PercOfPop VARCHAR2(255), 
    numberOfImmigrants INTEGER,
    PRIMARY KEY(indicatorID, countryID, year)
);
 
CREATE TABLE MigrationAndRefugees ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    remittance FLOAT, 
    typeOfMigrants VARCHAR2(255), 
    PRIMARY KEY(indicatorID, countryID, year)
); 
 
CREATE TABLE ForeignAid ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    aidGiven_PercOfGNI FLOAT, 
    aidReceived_TotalUSDollars FLOAT, 
    aidReceived_PersonUSDollars FLOAT, 
    aidGiven_USDollars FLOAT, 
    aidGiven_PersonUSDollars FLOAT, 
    aidReceived_PercofGNI FLOAT, 
    PRIMARY KEY(indicatorID, countryID, year)
);

CREATE TABLE MilitaryExpenditure ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    totalMilitaryExpenditure INTEGER, 
    armedForcesPersonnel_PercTotalLaborForce FLOAT, 
    militaryExpenditurePerCapita FLOAT, 
    armedForcesSharePop FLOAT, 
    militaryExpenditureGdp FLOAT, 
    armedForcesPersonnel INTEGER, 
    PRIMARY KEY(indicatorID, countryID, year)
);
 
CREATE TABLE SafeWaterAccess ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    TypeOfDeaths VARCHAR2(255), 
    sex CHAR, 
    ageGroup VARCHAR2(255), 
    riskFactor VARCHAR2(255), 
    PRIMARY KEY(indicatorID, countryID, year)
);
 
CREATE TABLE MentalHealthAndLiteracy ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    suicideRates FLOAT, 
    literacyRateInYouthTotal FLOAT, 
    literacyRateAdult FLOAT, 
    shareSchizophrenia FLOAT, 
    shareAnxietyDisorder FLOAT, 
    shareDepression FLOAT, 
    shareBipolarDisorder FLOAT, 
    shareSubstanceDisorder FLOAT, 
    shareMentalDisorder FLOAT, 
    PRIMARY KEY(indicatorID, countryID, year)
);

CREATE TABLE Vaccination ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    typesOfVaccineCoverage VARCHAR2(255), 
    numNursesAndCMSPer1kPpl NUMBER,
    population INTEGER, 
    percImmunized FLOAT, 
    sharePplNeutralVaccAreSafe FLOAT, 
    sharePplAgreeVaccAreSafe FLOAT, 
    childhoodVaccinePolicy VARCHAR2(255), 
    trusdtInMedProfessional FLOAT, 
    sharePplDisagreeVaccAreSafe FLOAT, 
    PRIMARY KEY(indicatorID, countryID, year)
);
 
CREATE TABLE WorkingHours ( 
    indicatorID VARCHAR2(255) NOT NULL,  
    countryID VARCHAR2(255) NOT NULL,  
    year INTEGER NOT NULL,  
    prodOutputPerHrsWorked FLOAT, 
    annualWorkHrsWorker FLOAT, 
    gdpPerCapita FLOAT, 
    avgAnnuWorkHrsPerWorking FLOAT, 
    PRIMARY KEY(indicatorID, countryID, year)
);
