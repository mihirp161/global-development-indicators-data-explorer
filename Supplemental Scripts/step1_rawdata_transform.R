#/**************************************************************/
#
# CIS4301, Spring 2023; GROUP 04's Data Transformation SCRIPT*/
# Any questions?! Please message Mihir Patel. Thank you :)
#
#/***************************************************************/


options(scipen = 999999)
library(tidyverse)
library(tidyr)
library(writexl)
library(readr)
library(gsubfn)


#--------cut large excel file into individual sheets (Done only for github)

# Read sheets and use for filenames
sheets <- readxl::excel_sheets("...\\Data\\WDI_EXCEL\\WDIEXCEL.xlsx")
filenames <- paste0("WDI_",sheets, ".xlsx")

# read_excel only reads a single sheet, so lapply over each sheet name
dats <- lapply(sheets, readxl::read_excel, path = "...\\Data\\WDI_EXCEL\\WDIEXCEL.xlsx")

# Save each data frame with different filename using write_csv
lapply(seq_along(dats), function(i) writexl::write_xlsx(dats[[i]], filenames[i]))

names(dats) <- sheets

grps <- (split(dats[["Data"]], (seq(nrow(dats[["Data"]]))-1) %/% 95899))
for (i in seq_along(grps)) {
  writexl::write_xlsx(grps[[i]], paste0("Data_", i, ".xlsx"))
}


#---------- Region (DONE)


Region <- dplyr::bind_rows(readxl::read_xlsx("...\\Data\\poverty and income\\ppi.xlsx") %>%
            dplyr::select(regID = region_code, regionName = region_name) %>% dplyr::distinct() ,
            readxl::read_xlsx("...\\Data\\WDI_EXCEL\\WDIEXCEL.xlsx",
                              sheet = 2) %>%
              dplyr::filter(is.na(Region)) %>%
              dplyr::select(regID = `Country Code`, regionName = `Long Name`) %>% dplyr::distinct()
          ) %>%
          dplyr::group_by(regID) %>%
          dplyr::mutate(Order = seq_along(regID)) %>%
          tidyr::spread(key = Order, value = regionName) %>%
          dplyr::rename(regionName = "1", altRegionName = "2")


writexl::write_xlsx(Region, "Region.xlsx")


#---------- Country (DONE)

Country <- dplyr::bind_rows(readxl::read_xlsx("...\\Data\\WDI_EXCEL\\WDIEXCEL.xlsx",
                        sheet = 2)%>%
      dplyr::filter(!is.na(Region)) %>%
      dplyr::select(cntryID = `Country Code`, countryName = `Long Name`,
                    regionName = Region,
                    currencyUnit = `Currency Unit`,
                    debtReportStatus = `External debt Reporting status`,
                    incomeGroup = `Income Group`,
                    lendingGroup = `Lending category`) %>%
      dplyr::distinct() %>%
      dplyr::left_join(Region, by = c("regionName"), multiple = "first") %>%
      dplyr::select(cntryID,
                    regID,
                    countryName,
                    currencyUnit,
                    debtReportStatus,
                    incomeGroup,
                    lendingGroup),
      readxl::read_xlsx("...\\Data\\WDI_EXCEL\\WDIEXCEL.xlsx",
                        sheet = 1)%>%
      dplyr::select(cntryID = `Country Code`, countryName = `Country Name`) %>% distinct()
      )  

Country <- Country [!duplicated(Country[c("cntryID", "countryName")]), ]

temp_more_countries <- Country %>% select(cntryID, countryName) %>% distinct()

Country <- Country [!duplicated(Country[c("cntryID")]), ]

temp_more_countries <- temp_more_countries %>%
                          dplyr::group_by(cntryID) %>%
                          dplyr::mutate(Order = seq_along(cntryID)) %>%
                          tidyr::spread(key = Order, value = countryName) %>%
                          dplyr::rename(countryName = "1", altCountryName = "2")


Country <- dplyr::inner_join(Country, temp_more_countries, by = c("cntryID", "countryName"))


#-------

more_countries <- dplyr::bind_rows(Country,
                  readr::read_csv("...\\Data\\personalOfficialAssistance\\personal-remittances-oda.csv") %>%
                  dplyr::select(cntryID = Code, countryName = Entity) %>% distinct()) %>%
                  dplyr::filter(!is.na(cntryID)) %>%
                  dplyr::distinct()


more_countries <- more_countries[!duplicated(more_countries[c("cntryID", "countryName")]), ]


temp_more_countries <- more_countries %>%
                      dplyr::select(cntryID, countryName) %>%
                      dplyr::distinct()


temp_more_countries <- temp_more_countries %>%
                        dplyr::group_by(cntryID) %>%
                        dplyr::mutate(Order = seq_along(cntryID)) %>%
                        tidyr::spread(key = Order, value = countryName) %>%
                        dplyr::rename(countryName = "1", altCountryName = "2")


more_countries <- dplyr::inner_join((more_countries %>% select(cntryID, countryName)), 
                                    temp_more_countries, by = c("cntryID", "countryName"))


Country <- dplyr::left_join(more_countries, Country, by = c("cntryID", "countryName")) %>%
  dplyr::mutate(altCountryName = dplyr::coalesce(.$altCountryName.x, .$altCountryName.y)) %>%
  dplyr::mutate(altCountryName= ifelse(altCountryName.x != altCountryName.y & !is.na(altCountryName.x) &
                                         !is.na(altCountryName.y), "?", altCountryName)) %>%
  dplyr::mutate(altCountryName= ifelse(altCountryName == '?',
                                       altCountryName.y,
                                       altCountryName)) %>%
  dplyr::select(-altCountryName.y) %>%
  dplyr::select( cntryID ,
                 regID,
                 countryName,
                 countryName_1 = altCountryName,
                 countryName_2 = altCountryName.x,
                 currencyUnit,
                 debtReportStatus,
                 incomeGroup,
                 lendingGroup) %>%
  dplyr::mutate(countryName_2 = ifelse(((countryName_2 == countryName_1) | (countryName_2 == countryName)), 
                                       NA, countryName_2))

Country <-  Country %>%
            dplyr::mutate(countryName_3 = NA) %>%
            dplyr::relocate(countryName_3, .after = "countryName_2") %>%
            dplyr::mutate(countryName_3 = dplyr::case_when(countryName_2 == "Hong Kong" ~ "Hong Kong, China",
                                   countryName_2 == "Macao"~ "Macao, China",
                                   countryName_2 == "Laos" ~ "Lao",
                                   TRUE ~ NA))

writexl::write_xlsx(Country, "Country.xlsx")


#------------- DevelopmentIndicator (DONE)

DevelopmentIndicator <- (dplyr::left_join(
  readxl::read_xlsx("...\\Data\\WDI_EXCEL\\WDIEXCEL.xlsx",
                             sheet = 1) %>%
  dplyr::select(indID = `Indicator Code`, 
                cntryID = `Country Code`,
                starts_with("19"),
                starts_with("20"),
                indicatorName = `Indicator Name`),
  readxl::read_xlsx("...\\Data\\WDI_EXCEL\\WDIEXCEL.xlsx",
                    sheet = 3) %>%
    dplyr::select(`Series Code`, 
                  unitsOfMeasure = `Unit of measure`,
                  topic = Topic,
                  periodicity = Periodicity,
                  limitException = `Limitations and exceptions`,
                  statsMethodology = `Statistical concept and methodology`,
                  develRelevance = `Development relevance`,
                  relatedIndicator = `Related indicators`,
                  aggregateMethod = `Aggregation method`),
  by = c("indID" = "Series Code")) %>%
  dplyr::distinct())

DevelopmentIndicator <- dplyr::left_join(DevelopmentIndicator, 
    (readxl::read_xlsx("...\\Data\\poverty and income\\ppi.xlsx") %>% 
    dplyr::select(country_code,
                population = pop) %>%
    dplyr::group_by(country_code) %>% dplyr::summarise(population = max(population)) %>%
    dplyr::distinct()),
    by = c("cntryID" = "country_code")
  ) %>%
  dplyr::select(indID ,
                cntryID ,
                dplyr::starts_with("19"),
                dplyr::starts_with("20"),
                indicatorName,
                topic,
                unitsOfMeasure,
                relatedIndicator,
                periodicity,
                aggregateMethod,
                population) %>%
  #dplyr::filter(grepl('poverty|welfare|assistance|remittance|immigrant|migrant| aid |military|refugees|armed|Death|suicide|literacy|midwives|vaccine|vaccination|working hours',
  #              indicatorName)) # -346,322 tuples
  dplyr::filter(grepl('poverty|welfare|assistance|remittance|immigrant|migrant| aid |military|refugees|armed|death|suicide|literacy|midwives|vaccine|vaccination|working hours',
               tolower(indicatorName))) 

DevelopmentIndicator <- tidyr::pivot_longer(DevelopmentIndicator, cols = colnames(DevelopmentIndicator %>%
                                              select(dplyr::starts_with("19"),
                                                      dplyr::starts_with("20")))
                                            ) %>%
                        dplyr::select(indID,
                        cntryID,
                        year = name,
                        indicatorValue = value,
                        indicatorName,
                        topic,
                        unitsOfMeasure,
                        relatedIndicator,
                        periodicity,
                        aggregateMethod,
                        population)

# standardize/normalize query related indicator ids
DevelopmentIndicator <- DevelopmentIndicator %>%
  dplyr::mutate(indID = dplyr::case_when(grepl("poverty|welfare", tolower(indicatorName))~ "DI.POV.WELF",
                             grepl("assistance|remittance", tolower(indicatorName))~ "DI.AST.RMIT",
                             grepl("immigrant|refugees|migrant", tolower(indicatorName))~ "DI.IMM.REFU",
                             grepl(" aid |refugees|migrant", tolower(indicatorName))~ "DI.AID.FORN",
                             grepl("military|armed", tolower(indicatorName))~ "DI.MIL.XPND",
                             grepl("Death|death", tolower(indicatorName))~ "DI.DTH.RISK",
                             grepl("suicide|literacy", tolower(indicatorName))~ "DI.LIT.SUIC",
                             grepl("midwives|vaccine|vaccination", tolower(indicatorName))~ "DI.MED.VACC",
                             grepl("working hours", tolower(indicatorName))~ "DI.WRK.PROD",
                             TRUE ~ indID))


DevelopmentIndicator <- DevelopmentIndicator %>%
                          dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)


readr::write_csv(DevelopmentIndicator, "DevelopmentIndicator.csv")


#------------- PovertyAndIncome (DONE)

PovertyAndIncome <- readxl::read_xlsx("...\\Data\\poverty and income\\ppi.xlsx") %>%
                    dplyr::select(cntryID = country_code,
                                  year,
                                  watts,
                                  welfareType = welfare_type,
                                  povertyLine = poverty_line,
                                  povertySeverity = poverty_severity,
                                  mean,
                                  mld,
                                  gdp,
                                  purchasingPowerParities = ppp,
                                  giniIndex = gini,
                                  median,
                                  povertyGap = poverty_gap,
                                  headCount = headcount,
                                  dplyr::starts_with("decile"))

PovertyAndIncome <- tidyr::pivot_longer(PovertyAndIncome, cols = colnames(PovertyAndIncome %>%
                         dplyr::select(dplyr::starts_with("decile")))) %>%
                        dplyr::select(cntryID,
                                      year,
                                      watts,
                                      welfareType,
                                      povertyLine,
                                      povertySeverity,
                                      mean,
                                      decile1to9 = name, 
                                      decile1to9Value = value, 
                                      mld,
                                      purchasingPowerParities, 
                                      gdp,
                                      giniIndex,
                                      median,
                                      povertyGap, 
                                      headCount)

PovertyAndIncome <- PovertyAndIncome %>% 
                    dplyr::mutate(indID = rep(NA, nrow(PovertyAndIncome))) %>%  
                    dplyr::select(indID,
                                  cntryID,
                                  year,
                                  watts,
                                  welfareType,
                                  povertyLine,
                                  povertySeverity,
                                  mean,
                                  decile1to9, 
                                  decile1to9Value, 
                                  mld,
                                  purchasingPowerParities, 
                                  gdp,
                                  giniIndex,
                                  median,
                                  povertyGap, 
                                  headCount)  %>%
  dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)

PovertyAndIncome <-  PovertyAndIncome %>% 
                        mutate(indID = "DI.POV.WELF")
  
  
writexl::write_xlsx(PovertyAndIncome, "PovertyAndIncome.xlsx")


#------------- PersonalOfficialAssistance (DONE)


PersonalOfficialAssistance <- readr::read_csv("...\\Data\\personalOfficialAssistance\\personal-remittances-oda.csv")

PersonalOfficialAssistance <- PersonalOfficialAssistance %>%
                      dplyr::mutate(indID = rep(NA, nrow(PersonalOfficialAssistance))) %>%
                      dplyr::select(cntryID = Code,
                                    year = Year,
                                    personalRemittancesReceived = `Personal remittances, received (current US$)`,
                                    netAssistanceReceived = `Net official development assistance and official aid received (current US$)`) %>%
                      dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)



immigrationStockShareyPercOfPop_df <- readxl::read_xlsx("...\\Data\\personalOfficialAssistance\\immigrant_pc.xlsx")

immigrationStockShareyPercOfPop_df <- tidyr::pivot_longer(immigrationStockShareyPercOfPop_df, cols = colnames(immigrationStockShareyPercOfPop_df %>%
                                      dplyr::select(dplyr::starts_with("19"),
                                                    dplyr::starts_with("20")))) %>%
                      dplyr::select(cntryID = country,
                                    year = name, 
                                    immigrationStockShareyPercOfPop = value) %>%
                      dplyr::mutate(year = as.numeric(year)) %>%
                      dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)




dict<- list("k" = "e3","K" = "e3", "M" = "e6", "m" = "e6", "b" = "e9", "B" = "e9")

numberOfImmigrants_df <- readxl::read_xlsx("...\\Data\\personalOfficialAssistance\\immigrant_n.xlsx")


numberOfImmigrants_df <- tidyr::pivot_longer(numberOfImmigrants_df, cols = colnames(numberOfImmigrants_df %>%
                                                                                      dplyr::select(dplyr::starts_with("19"),
                                                                                                    dplyr::starts_with("20")))) %>%
                                      dplyr::select(cntryID = country,
                                                    year = name, 
                                                    numberOfImmigrants = value) %>%
                                      dplyr::mutate(year = as.numeric(year))


numberOfImmigrants_df <- dplyr::mutate(numberOfImmigrants_df,
                                       numberOfImmigrants = as.numeric(gsubfn::gsubfn(paste(names(dict),collapse="|"),dict,numberOfImmigrants)))
              

numberOfImmigrants_df <- numberOfImmigrants_df %>% dplyr::mutate_if(is.numeric , replace_na, replace = 0.0) 

cc_immigration <- bind_rows(inner_join(Country %>% select(cntryID, countryName), immigrationStockShareyPercOfPop_df %>% select(cntryID),
                       by = c("countryName" ="cntryID"), multiple = "first"),
            inner_join(Country %>% select(cntryID, countryName = countryName_1), immigrationStockShareyPercOfPop_df %>% select(cntryID),
                       by = c("countryName" ="cntryID"), multiple = "first"),
            inner_join(Country %>% select(cntryID, countryName = countryName_2), immigrationStockShareyPercOfPop_df %>% select(cntryID),
                       by = c("countryName" ="cntryID"), multiple = "first"),
            inner_join(Country %>% select(cntryID, countryName = countryName_3), immigrationStockShareyPercOfPop_df %>% select(cntryID),
                       by = c("countryName" ="cntryID"), multiple = "first"))

immigrationStockShareyPercOfPop_df <- inner_join(immigrationStockShareyPercOfPop_df %>% rename(countryName = cntryID), 
                                                    cc_immigration,
                                                    by = c("countryName" = "countryName"))
            


cc_Assistance <- bind_rows(inner_join(Country %>% select(cntryID, countryName), numberOfImmigrants_df %>% select(cntryID),
                                       by = c("countryName" ="cntryID"), multiple = "first"),
                            inner_join(Country %>% select(cntryID, countryName = countryName_1), numberOfImmigrants_df %>% select(cntryID),
                                       by = c("countryName" ="cntryID"), multiple = "first"),
                            inner_join(Country %>% select(cntryID, countryName = countryName_2), numberOfImmigrants_df %>% select(cntryID),
                                       by = c("countryName" ="cntryID"), multiple = "first"),
                            inner_join(Country %>% select(cntryID, countryName = countryName_3), numberOfImmigrants_df %>% select(cntryID),
                                       by = c("countryName" ="cntryID"), multiple = "first"))
  

numberOfImmigrants_df <- inner_join(numberOfImmigrants_df %>% rename(countryName = cntryID), 
                                    cc_Assistance,
                                    by = c("countryName" = "countryName"))



PersonalOfficialAssistance <- dplyr::left_join(PersonalOfficialAssistance, immigrationStockShareyPercOfPop_df %>% select(-countryName),
                                               by = c("cntryID", "year"))


PersonalOfficialAssistance <- dplyr::left_join(PersonalOfficialAssistance, numberOfImmigrants_df %>% select(-countryName),
                                               by = c("cntryID", "year"))


PersonalOfficialAssistance <- PersonalOfficialAssistance %>%
                                mutate(indID = NA) %>%
                                relocate(indID, .before = "cntryID")


PersonalOfficialAssistance <-  PersonalOfficialAssistance %>% 
                                  mutate(indID = "DI.AST.RMIT")


writexl::write_xlsx(PersonalOfficialAssistance, "PersonalOfficialAssistance.xlsx")


#--------------------------------------   MigrationAndRefugees (DONE) 

MigrationAndRefugees <- readr::read_csv("...\\Data\\Refugees\\migration.csv")


cc_Migration <- bind_rows(inner_join(Country %>% select(cntryID, countryName), MigrationAndRefugees %>% select(Country),
                                      by = c("countryName" ="Country"), multiple = "first"),
                           inner_join(Country %>% select(cntryID, countryName = countryName_1), MigrationAndRefugees %>% select(Country),
                                      by = c("countryName" ="Country"), multiple = "first"),
                           inner_join(Country %>% select(cntryID, countryName = countryName_2), MigrationAndRefugees %>% select(Country),
                                      by = c("countryName" ="Country"), multiple = "first"),
                           inner_join(Country %>% select(cntryID, countryName = countryName_3), MigrationAndRefugees %>% select(Country),
                                      by = c("countryName" ="Country"), multiple = "first"))


MigrationAndRefugees <- inner_join(MigrationAndRefugees %>% rename("countryName" = "Country"), 
                          cc_Migration,
                          by = c("countryName" = "countryName"),
                          multiple = "first")


MigrationAndRefugees <- MigrationAndRefugees %>%
                          select(
                            cntryID,
                            year = Year,
                            remittancePercentOfGDP = `Remittances (% GDP)`,
                            `Displacement due to conflict` = "Annual internal displacement (conflict)",
                            `Displacement due to disaster` = "Annual internal displacements (Disaster)",
                            `Asylum seekers by destination` = "Asylum seekers by destination",
                            `Asylum seekers by origin` = "Asylum seekers by origin",
                            `Child migrants` = "Child migrants (UNDESA)",
                            `Internal displacement due to conflict` = "Internal displacement (conflict)",
                            `Internal emigrants percent population` = "International emigrants (% population)",
                            `Internal immigrants percent population` = "International immigrants (% population)",
                            `Internal migrants` = "International migrants",
                            `Net migration` = "Net migration",
                            `Refugees by destination` = "Refugees by destination...13",
                            `Refugees by origin` = "Refugees by origin"
                          )




MigrationAndRefugees <- tidyr::pivot_longer(MigrationAndRefugees, cols = colnames(MigrationAndRefugees %>%
                                                                     dplyr::select("Displacement due to conflict",
                                                                                   "Displacement due to disaster",
                                                                                   "Asylum seekers by destination",
                                                                                   "Asylum seekers by origin",
                                                                                   "Child migrants",
                                                                                   "Internal displacement due to conflict",
                                                                                   "Internal emigrants percent population",
                                                                                   "Internal immigrants percent population",
                                                                                   "Internal migrants",
                                                                                   "Net migration",
                                                                                   "Refugees by destination",
                                                                                   "Refugees by origin"))) %>%
                                                               dplyr::mutate(indID = NA) %>%
                                                               dplyr::select(indID,
                                                                             cntryID,
                                                                             year,
                                                                             remittancePercentOfGDP,
                                                                             typeOfMigrants = name, 
                                                                             MigrantValue = value) %>%
                                                               dplyr::mutate(year = as.numeric(year)) %>%
                                                               dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)
     

MigrationAndRefugees <-  MigrationAndRefugees %>% 
                            mutate(indID = "DI.IMM.REFU") 

writexl::write_xlsx(MigrationAndRefugees, "MigrationAndRefugees.xlsx")


#--------------------------------------   ForeignAid (DONE) 

aid_given_2007_us <- readr::read_csv("...\\Data\\aid\\aid_given_2007_us.csv")
aid_given_per_person_2007_us <- readxl::read_xlsx("...\\Data\\aid\\aid_given_per_person_2007_us.xlsx")
aid_given_percent_of_gni <- readxl::read_xlsx("...\\Data\\aid\\aid_given_percent_of_gni.xlsx")
aid_received_per_person_current_us <- readxl::read_xlsx("...\\Data\\aid\\aid_received_per_person_current_us.xlsx")
aid_received_percent_of_gni <- readxl::read_xlsx("...\\Data\\aid\\aid_received_percent_of_gni.xlsx")
aid_received_total_us_inflation_adjusted <- readxl::read_xlsx("...\\Data\\aid\\aid_received_total_us_inflation_adjusted.xlsx")



aid_given_2007_us <- tidyr::pivot_longer(aid_given_2007_us, cols = colnames(aid_given_2007_us %>%
                                                                                dplyr::select(dplyr::starts_with("19"),
                                                                                              dplyr::starts_with("20")))) %>%
                                                          dplyr::select(cntryID = country,
                                                                        year = name, 
                                                                        aidGivenUSDollars = value) %>%
                                                          dplyr::mutate(year = as.numeric(year))


aid_given_2007_us <- dplyr::mutate(aid_given_2007_us,
                                   aidGivenUSDollars = as.numeric(gsubfn::gsubfn(paste(names(dict),collapse="|"),
                                                                    dict, aidGivenUSDollars))) %>%
                      dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)


aid_given_per_person_2007_us <- tidyr::pivot_longer(aid_given_per_person_2007_us, cols = colnames(aid_given_per_person_2007_us %>%
                                                                                            dplyr::select(dplyr::starts_with("19"),
                                                                                                          dplyr::starts_with("20")))) %>%
                                    dplyr::select(cntryID = country,
                                                  year = name, 
                                                  aidGivenPerPersonUSDollars = value) %>%
                                    dplyr::mutate(year = as.numeric(year)) %>%
                                    dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)



aid_given_percent_of_gni <- tidyr::pivot_longer(aid_given_percent_of_gni, cols = colnames(aid_given_percent_of_gni %>%
                                                                              dplyr::select(dplyr::starts_with("19"),
                                                                                            dplyr::starts_with("20")))) %>%
                                  dplyr::select(cntryID = country,
                                                year = name, 
                                                aidGivenPercentOfGNI = value) %>%
                                  dplyr::mutate(year = as.numeric(year)) %>%
                                  dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)




aid_received_per_person_current_us <- tidyr::pivot_longer(aid_received_per_person_current_us %>%
                                                            mutate_if(is.double, as.character),
                                                          cols = colnames(aid_received_per_person_current_us %>%
                                                                            mutate_if(is.double, as.character) %>%
                                                                          dplyr::select(dplyr::starts_with("19"),
                                                                                        dplyr::starts_with("20")))) %>%
                                        dplyr::select(cntryID = country,
                                                      year = name, 
                                                      aidReceivedPerPersonUSDollars = value) %>%
                                        dplyr::mutate(year = as.numeric(year)) %>%
                                        dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)
  

aid_received_per_person_current_us$aidReceivedPerPersonUSDollars <- as.numeric(str_replace_all(aid_received_per_person_current_us$aidReceivedPerPersonUSDollars, "???", "-"))



aid_received_percent_of_gni <- tidyr::pivot_longer(aid_received_percent_of_gni %>%
                                                     mutate_if(is.double, as.character), cols = colnames(aid_received_percent_of_gni %>%
                                                                                                           mutate_if(is.double, as.character) %>%
                                                                              dplyr::select(dplyr::starts_with("19"),
                                                                                            dplyr::starts_with("20")))) %>%
                                                      dplyr::select(cntryID = country,
                                                                    year = name, 
                                                                    aidReceivedPercentOfGNI = value) %>%
                                                      dplyr::mutate(year = as.numeric(year))


aid_received_percent_of_gni$aidReceivedPercentOfGNI <- as.numeric(str_replace_all(aid_received_percent_of_gni$aidReceivedPercentOfGNI, "???", "-"))



aid_received_total_us_inflation_adjusted <- tidyr::pivot_longer(aid_received_total_us_inflation_adjusted, cols = colnames(aid_received_total_us_inflation_adjusted %>%
                                                                              dplyr::select(dplyr::starts_with("19"),
                                                                                            dplyr::starts_with("20")))) %>%
                                            dplyr::select(cntryID = country,
                                                          year = name, 
                                                          aidReceivedTotalUSDollars = value) %>%
                                            dplyr::mutate(year = as.numeric(year))


aid_received_total_us_inflation_adjusted <- dplyr::mutate(aid_received_total_us_inflation_adjusted,
                                                          aidReceivedTotalUSDollars = as.numeric(gsubfn::gsubfn(paste(names(dict),collapse="|"),
                                                                                  dict, aidReceivedTotalUSDollars))) %>%
                                            dplyr::mutate_if(is.numeric , replace_na, replace = 0.0)


ForeignAid <- data.frame(indID = NA,
                          cntryID = NA,
                          year = NA,
                         aidGivenPercentOfGNI = NA, 
                         aidReceivedTotalUSDollars  = NA, 
                         aidReceivedPerPersonUSDollars  = NA,
                         aidGivenUSDollars = NA,  
                         aidGivenPerPersonUSDollars = NA,
                         aidReceivedPercentOfGNI = NA  
                         )


ForeignAid <- bind_rows(ForeignAid,
          aid_given_2007_us,
          aid_given_per_person_2007_us,
          aid_given_percent_of_gni,
          aid_received_per_person_current_us, 
          aid_received_percent_of_gni, 
          aid_received_total_us_inflation_adjusted) %>%
          group_by(indID, cntryID, year) %>%
          summarise_each(list(~sum(., na.rm = TRUE))) %>%
          filter(!is.na(cntryID)) %>%
          distinct() %>%
          ungroup()  %>%
          mutate_if(is.numeric, ~replace(., is.na(.), 0)) %>%
          mutate_if(is.character, ~replace(., is.na(.), "0"))


cc_Aid <- bind_rows(inner_join(Country %>% select(cntryID, countryName), ForeignAid %>% select(cntryID),
                                     by = c("countryName" ="cntryID"), multiple = "first"),
                  inner_join(Country %>% select(cntryID, countryName = countryName_1), ForeignAid %>% select(cntryID),
                             by = c("countryName" ="cntryID"), multiple = "first"),
                  inner_join(Country %>% select(cntryID, countryName = countryName_2), ForeignAid %>% select(cntryID),
                             by = c("countryName" ="cntryID"), multiple = "first"),
                  inner_join(Country %>% select(cntryID, countryName = countryName_3), ForeignAid %>% select(cntryID),
                             by = c("countryName" ="cntryID"), multiple = "first"))



ForeignAid <- left_join(ForeignAid %>% rename("countryName" = "cntryID"), 
                         cc_Aid,
                         by = c("countryName" = "countryName"),
                         multiple = "first") %>% filter(!is.na(cntryID)) %>%
                relocate(cntryID, .after = "indID") %>% 
                select(-countryName)


ForeignAid <-  ForeignAid %>% 
                            mutate(indID = "DI.AID.FORN") 

writexl::write_xlsx(ForeignAid, "ForeignAid.xlsx")



#--------------------------------------   MilitaryExpenditure (DONE) 

totalMilitaryExpenditure <- readr::read_csv("...\\Data\\military spending\\military-expenditure-total.csv")
armedForcesPersonnelPercentTotalLaborForce <- readr::read_csv("...\\Data\\military spending\\armed-forces-personnel-of-total-labor-force.csv")
militaryExpenditurePerCapita <-  readr::read_csv("...\\Data\\military spending\\military-spending-per-capita.csv")
armedForcesSharePopulation <- readr::read_csv("...\\Data\\military spending\\military-personnel-relative-to-total-population.csv")
militaryExpenditureShareGDP <- readr::read_csv("...\\Data\\military spending\\military-expenditure-share-gdp.csv")
armedForcesPersonnel <- readr::read_csv("...\\Data\\military spending\\armed-forces-personnel.csv")


MilitaryExpenditure <- data.frame(indID = NA,
                                  cntryID = NA,
                                  year = NA,
                                  totalMilitaryExpenditure = NA,
                                  armedForcesPersonnelPercentTotalLaborForce = NA,
                                  militaryExpenditurePerCapita = NA,
                                  armedForcesSharePopulation = NA,
                                  militaryExpenditureShareGDP = NA,
                                  armedForcesPersonnel = NA)


totalMilitaryExpenditure <- totalMilitaryExpenditure %>% 
  rename(totalMilitaryExpenditure = military_expenditure,
         countryName = Entity,
         cntryID = Code,
         year = Year)

armedForcesPersonnelPercentTotalLaborForce <- armedForcesPersonnelPercentTotalLaborForce%>% 
    rename(armedForcesPersonnelPercentTotalLaborForce = "Armed forces personnel (% of total labor force)",
           countryName = Entity,
           cntryID = Code,
           year = Year)
 

militaryExpenditurePerCapita <- militaryExpenditurePerCapita %>% 
  rename(militaryExpenditurePerCapita = military_expenditure_per_capita,
         countryName = Entity,
         cntryID = Code,
         year = Year)

armedForcesSharePopulation <- armedForcesSharePopulation %>%
  rename(armedForcesSharePopulation = military_personnel_share,
         countryName = Entity,
         cntryID = Code,
         year = Year)
  
militaryExpenditureShareGDP <- militaryExpenditureShareGDP %>%
  rename(militaryExpenditureShareGDP = military_expenditure_share_gdp,
         countryName = Entity,
         cntryID = Code,
         year = Year)

armedForcesPersonnel <- armedForcesPersonnel %>%
  rename(armedForcesPersonnel = "Armed forces personnel, total",
         countryName = Entity,
         cntryID = Code,
         year = Year)


MilitaryExpenditure <- bind_rows(MilitaryExpenditure,
                                  armedForcesSharePopulation,
                                  totalMilitaryExpenditure,
                                  militaryExpenditureShareGDP,
                                  armedForcesPersonnelPercentTotalLaborForce, 
                                  militaryExpenditurePerCapita, 
                                  armedForcesPersonnel) %>%
                      #select(-countryName) %>%
                      group_by(indID, cntryID, year, countryName) %>%
                      summarise_each(list(~sum(., na.rm = TRUE))) %>%
                      filter(!is.na(cntryID)) %>%
                      distinct() %>%
                      ungroup()  %>%
                      mutate_if(is.numeric, ~replace(., is.na(.), 0)) %>%
                      mutate_if(is.character, ~replace(., is.na(.), "0")) 

 
MilitaryExpenditure <-  MilitaryExpenditure %>% 
                          mutate(indID = "DI.MIL.XPND") %>%
                          select(-countryName)

writexl::write_xlsx(MilitaryExpenditure, "MilitaryExpenditure.xlsx")

#--------------------------------------   MentalHealthAndLiteracy (DONE) 

suicideRates <- readr::read_csv("...\\Data\\mentalHealth\\suicide-rates-vs-prevalence-of-mental-and-substance-use-disorders.csv")
literacyRateInYouthTotal <- readxl::read_xlsx("...\\Data\\mentalHealth\\literacy_rate_youth_total_percent_of_people_ages_15_24.xlsx")
literacyRateAdult <- readxl::read_xlsx("...\\Data\\mentalHealth\\literacy_rate_adult_total_percent_of_people_ages_15_and_above.xlsx")
shareSchizophernia <- readr::read_csv("...\\Data\\mentalHealth\\share-of-population-with-schizophrenia.csv")
shareAnxietyDisorder <- readr::read_csv("...\\Data\\mentalHealth\\share-with-anxiety-disorders.csv")
shareDepression <- readr::read_csv("...\\Data\\mentalHealth\\share-with-depression.csv")
shareBipolarDisorder <- readr::read_csv("...\\Data\\mentalHealth\\share-with-bipolar-disorder.csv")
shareSubstanceDisorder <- readr::read_csv("...\\Data\\mentalHealth\\share-with-mental-and-substance-disorders.csv")
shareMentalDisorder <- readr::read_csv("...\\Data\\mentalHealth\\share-with-mental-or-substance-disorders-by-sex.csv")

MentalHealthAndLiteracy <- data.frame(indID = NA,
                                     cntryID  = NA,
                                     year  = NA,
                                     suicideRates  = NA,
                                     literacyRateInYouthTotal  = NA,
                                     literacyRateAdult  = NA,
                                     shareSchizophernia  = NA,
                                     shareAnxietyDisorder  = NA,
                                     shareDepression  = NA, 
                                     shareBipolarDisorder  = NA,
                                     shareSubstanceDisorder  = NA,
                                     shareMentalDisorder  = NA)

#-------------- 

suicideRates <- suicideRates %>%
  select(countryName = Entity, 
         cntryID = Code,
         year = Year,
         suicideRates = "Deaths - Self-harm - Sex: Both - Age: Age-standardized (Rate)")
  

cc_sucide <- bind_rows(inner_join(Country %>% select(cntryID, countryName), suicideRates %>% select(countryName),
                                         by = c("countryName" ="countryName"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_1), suicideRates %>% select(countryName),
                                         by = c("countryName" ="countryName"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_2), suicideRates %>% select(countryName),
                                         by = c("countryName" ="countryName"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_3), suicideRates %>% select(countryName),
                                         by = c("countryName" ="countryName"), multiple = "first")) %>% 
                        distinct()


suicideRates <-left_join(suicideRates %>% select(-countryName), 
               cc_sucide, by = c("cntryID" = "cntryID")) %>% 
                filter(!is.na(cntryID)) %>%
                filter(!is.na(countryName)) %>%
                select(-countryName)
     
#-------

shareSchizophernia <- shareSchizophernia %>%
                    select(countryName = Entity, 
                           cntryID = Code,
                           year = Year,
                           shareSchizophernia = "Prevalence - Schizophrenia - Sex: Both - Age: Age-standardized (Percent)")
  

cc_shareSchizophernia <- bind_rows(inner_join(Country %>% select(cntryID, countryName), 
                                              shareSchizophernia %>% select(countryName),
                                  by = c("countryName" ="countryName"), multiple = "first"),
                       inner_join(Country %>% select(cntryID, countryName = countryName_1), 
                                              shareSchizophernia %>% select(countryName),
                                  by = c("countryName" ="countryName"), multiple = "first"),
                       inner_join(Country %>% select(cntryID, countryName = countryName_2), 
                                              shareSchizophernia %>% select(countryName),
                                  by = c("countryName" ="countryName"), multiple = "first"),
                       inner_join(Country %>% select(cntryID, countryName = countryName_3), 
                                              shareSchizophernia %>% select(countryName),
                                  by = c("countryName" ="countryName"), multiple = "first")) %>% distinct()


shareSchizophernia <-left_join(shareSchizophernia %>% select(-countryName), 
                               cc_shareSchizophernia, by = c("cntryID" = "cntryID")) %>% 
                      filter(!is.na(cntryID)) %>%
                      filter(!is.na(countryName)) %>%
                      select(-countryName)

#-------

shareAnxietyDisorder <- shareAnxietyDisorder %>%
  select(countryName = Entity, 
         cntryID = Code,
         year = Year,
         shareAnxietyDisorder = "Prevalence - Anxiety disorders - Sex: Both - Age: Age-standardized (Percent)")


cc_shareAnxietyDisorder <- bind_rows(inner_join(Country %>% select(cntryID, countryName), shareAnxietyDisorder %>% select(countryName),
                                              by = c("countryName" ="countryName"), multiple = "first"),
                                   inner_join(Country %>% select(cntryID, countryName = countryName_1), shareAnxietyDisorder %>% select(countryName),
                                              by = c("countryName" ="countryName"), multiple = "first"),
                                   inner_join(Country %>% select(cntryID, countryName = countryName_2), shareAnxietyDisorder %>% select(countryName),
                                              by = c("countryName" ="countryName"), multiple = "first"),
                                   inner_join(Country %>% select(cntryID, countryName = countryName_3), shareAnxietyDisorder %>% select(countryName),
                                              by = c("countryName" ="countryName"), multiple = "first")) %>% distinct()


shareAnxietyDisorder <-left_join(shareAnxietyDisorder %>% select(-countryName), 
                                 cc_shareAnxietyDisorder, by = c("cntryID" = "cntryID")) %>% 
                      filter(!is.na(cntryID)) %>%
                      filter(!is.na(countryName)) %>%
                      select(-countryName)


#--------

shareDepression <- shareDepression %>%
  select(countryName = Entity, 
         cntryID = Code,
         year = Year,
         shareDepression = "Prevalence - Depressive disorders - Sex: Both - Age: Age-standardized (Percent)")


cc_shareDepression <- bind_rows(inner_join(Country %>% select(cntryID, countryName), shareDepression %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first"),
                                     inner_join(Country %>% select(cntryID, countryName = countryName_1), shareDepression %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first"),
                                     inner_join(Country %>% select(cntryID, countryName = countryName_2), shareDepression %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first"),
                                     inner_join(Country %>% select(cntryID, countryName = countryName_3), shareDepression %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first")) %>% distinct()


shareDepression <- left_join(shareDepression %>% select(-countryName), 
                                  cc_shareDepression, by = c("cntryID" = "cntryID")) %>% 
                          filter(!is.na(cntryID)) %>%
                          filter(!is.na(countryName)) %>%
                          select(-countryName)

#--------------------

shareBipolarDisorder <- shareBipolarDisorder %>%
  select(countryName = Entity, 
         cntryID = Code,
         year = Year,
         shareBipolarDisorder = "Prevalence - Bipolar disorder - Sex: Both - Age: Age-standardized (Percent)")


cc_shareBipolarDisorder <- bind_rows(inner_join(Country %>% select(cntryID, countryName), shareBipolarDisorder %>% select(countryName),
                                           by = c("countryName" ="countryName"), multiple = "first"),
                                inner_join(Country %>% select(cntryID, countryName = countryName_1), shareBipolarDisorder %>% select(countryName),
                                           by = c("countryName" ="countryName"), multiple = "first"),
                                inner_join(Country %>% select(cntryID, countryName = countryName_2), shareBipolarDisorder %>% select(countryName),
                                           by = c("countryName" ="countryName"), multiple = "first"),
                                inner_join(Country %>% select(cntryID, countryName = countryName_3), shareBipolarDisorder %>% select(countryName),
                                           by = c("countryName" ="countryName"), multiple = "first")) %>% distinct()


shareBipolarDisorder <- left_join(shareBipolarDisorder %>% select(-countryName), 
                                  cc_shareBipolarDisorder, by = c("cntryID" = "cntryID")) %>% 
                          filter(!is.na(cntryID)) %>%
                          filter(!is.na(countryName)) %>%
                          select(-countryName)

 
#--------------------

shareSubstanceDisorder <- shareSubstanceDisorder %>%
  select(countryName = Entity, 
         cntryID = Code,
         year = Year,
         shareSubstanceDisorder = "Prevalence - Mental disorders - Sex: Both - Age: Age-standardized (Percent)")


cc_shareSubstanceDisorder <- bind_rows(inner_join(Country %>% select(cntryID, countryName), shareSubstanceDisorder %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first"),
                                     inner_join(Country %>% select(cntryID, countryName = countryName_1), shareSubstanceDisorder %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first"),
                                     inner_join(Country %>% select(cntryID, countryName = countryName_2), shareSubstanceDisorder %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first"),
                                     inner_join(Country %>% select(cntryID, countryName = countryName_3), shareSubstanceDisorder %>% select(countryName),
                                                by = c("countryName" ="countryName"), multiple = "first")) %>% distinct()


shareSubstanceDisorder <- left_join(shareSubstanceDisorder %>% select(-countryName), 
                                  cc_shareSubstanceDisorder, by = c("cntryID" = "cntryID")) %>% 
                        filter(!is.na(cntryID)) %>%
                        filter(!is.na(countryName)) %>%
                        select(-countryName)


#--------------------

shareMentalDisorder <- shareMentalDisorder %>%
  mutate(average_Prevalence = (`Prevalence - Mental and substance use disorders - Sex: Male - Age: Age-standardized (Percent)` +
                                 `Prevalence - Mental and substance use disorders - Sex: Female - Age: Age-standardized (Percent)` ) / 2) %>%
  select(countryName = Entity, 
         cntryID = Code,
         year = Year,
         shareMentalDisorder = average_Prevalence)


cc_shareMentalDisorder <- bind_rows(inner_join(Country %>% select(cntryID, countryName), shareMentalDisorder %>% select(countryName),
                                                  by = c("countryName" ="countryName"), multiple = "first"),
                                       inner_join(Country %>% select(cntryID, countryName = countryName_1), shareMentalDisorder %>% select(countryName),
                                                  by = c("countryName" ="countryName"), multiple = "first"),
                                       inner_join(Country %>% select(cntryID, countryName = countryName_2), shareMentalDisorder %>% select(countryName),
                                                  by = c("countryName" ="countryName"), multiple = "first"),
                                       inner_join(Country %>% select(cntryID, countryName = countryName_3), shareMentalDisorder %>% select(countryName),
                                                  by = c("countryName" ="countryName"), multiple = "first")) %>% distinct()


shareMentalDisorder <- left_join(shareMentalDisorder %>% select(-countryName), 
                                    cc_shareMentalDisorder, by = c("cntryID" = "cntryID")) %>% 
                        filter(!is.na(cntryID)) %>%
                        filter(!is.na(countryName)) %>%
                        select(-countryName)
 
#-------------------- 

literacyRateInYouthTotal <- tidyr::pivot_longer(literacyRateInYouthTotal, cols = colnames(literacyRateInYouthTotal %>%
                                                  dplyr::select(dplyr::starts_with("19"),
                                                                dplyr::starts_with("20")))) %>%
                                                  dplyr::select(cntryID = country,
                                                                year = name, 
                                                                literacyRateInYouthTotal = value) %>%
                                                  dplyr::mutate(year = as.numeric(year))


literacyRateAdult <- tidyr::pivot_longer(literacyRateAdult, cols = colnames(literacyRateAdult %>%
                                                                dplyr::select(dplyr::starts_with("19"),
                                                                              dplyr::starts_with("20")))) %>%
                                                                dplyr::select(cntryID = country,
                                                                              year = name, 
                                                                              literacyRateAdult = value) %>%
                                                                dplyr::mutate(year = as.numeric(year))


cc_literacyYouth <- bind_rows(inner_join(Country %>% select(cntryID, countryName), literacyRateInYouthTotal %>% select(cntryID),
                               by = c("countryName" ="cntryID"), multiple = "first"),
                    inner_join(Country %>% select(cntryID, countryName = countryName_1), literacyRateInYouthTotal %>% select(cntryID),
                               by = c("countryName" ="cntryID"), multiple = "first"),
                    inner_join(Country %>% select(cntryID, countryName = countryName_2), literacyRateInYouthTotal %>% select(cntryID),
                               by = c("countryName" ="cntryID"), multiple = "first"),
                    inner_join(Country %>% select(cntryID, countryName = countryName_3), literacyRateInYouthTotal %>% select(cntryID),
                               by = c("countryName" ="cntryID"), multiple = "first")) %>% 
                        distinct()


cc_literacyAdult <- bind_rows(inner_join(Country %>% select(cntryID, countryName), literacyRateAdult %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_1), literacyRateAdult %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_2), literacyRateAdult %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_3), literacyRateAdult %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first")) %>% 
                        distinct()


literacyRateInYouthTotal <- left_join(literacyRateInYouthTotal %>% rename(countryName = cntryID), 
                                      cc_literacyYouth, by = c("countryName" = "countryName")) %>% 
                              filter(!is.na(cntryID)) %>%
                              filter(!is.na(countryName)) %>%
                              select(cntryID, year, literacyRateInYouthTotal)


literacyRateAdult <- left_join(literacyRateAdult %>% rename(countryName = cntryID), 
                               cc_literacyAdult, by = c("countryName" = "countryName")) %>% 
                              filter(!is.na(cntryID)) %>%
                              filter(!is.na(countryName)) %>%
                              select(cntryID, year, literacyRateAdult)


MentalHealthAndLiteracy <- bind_rows(MentalHealthAndLiteracy,
                                    suicideRates,
                                    literacyRateInYouthTotal,
                                    literacyRateAdult,
                                    shareSchizophernia,
                                    shareAnxietyDisorder,
                                    shareDepression,
                                    shareBipolarDisorder,
                                    shareSubstanceDisorder,
                                    shareMentalDisorder) %>%
                          group_by(indID, cntryID, year) %>%
                          summarise_each(list(~sum(., na.rm = TRUE))) %>%
                          filter(!is.na(cntryID)) %>%
                          distinct() %>%
                          ungroup()  %>%
                          mutate_if(is.numeric, ~replace(., is.na(.), 0)) %>%
                          mutate_if(is.character, ~replace(., is.na(.), "0"))

MentalHealthAndLiteracy <- MentalHealthAndLiteracy %>%
                              filter(year >= 1960)

MentalHealthAndLiteracy <-  MentalHealthAndLiteracy %>% 
                          mutate(indID = "DI.LIT.SUIC") 


writexl::write_xlsx(MentalHealthAndLiteracy, "MentalHealthAndLiteracy.xlsx")

#-------------------------------------- Vaccination (DONE) 

typesOfVaccineCoverage <- readr::read_csv("...\\Data\\vaccinations\\global-vaccination-coverage.csv")
childhoodVaccinePolicy <- readr::read_csv("...\\Data\\vaccinations\\mandatory-childhood-vaccination.csv")
numNursesAndCMSPer1kPpl <- readxl::read_xlsx("...\\Data\\midwives and nurses\\sh_med_numw_p3.xlsx")
trusdtInMedProfessional <- readr::read_csv("...\\Data\\vaccinations\\trust-healthcare-vs-vaccine-safety.csv")
sharePplDisagreeVaccAreSafe <- readr::read_csv("...\\Data\\vaccinations\\share-disagree-vaccines-are-safe-wellcome-trust.csv")
sharePplNeutralVaccAreSafe <- readr::read_csv("...\\Data\\vaccinations\\share-neither-agrees-nor-disagrees-vaccines-effective.csv")
sharePplAgreeVaccAreSafe <- readr::read_csv("...\\Data\\vaccinations\\share-agrees-vaccines-are-important-wellcome.csv")


Vaccination <- data.frame(indID = NA,
                          cntryID = NA,
                          year = NA,
                          typesOfVaccineCoverage = NA,
                          percImmunized = NA,
                          numNursesAndCMSPer1kPpl = NA,
                          sharePplNeutralVaccAreSafe = NA,
                          sharePplAgreeVaccAreSafe = NA,
                          #childhoodVaccinePolicy = NA,
                          trusdtInMedProfessional = NA,
                          sharePplDisagreeVaccAreSafe = NA)

typesOfVaccineCoverage <- tidyr::pivot_longer(typesOfVaccineCoverage, cols = colnames(typesOfVaccineCoverage %>%
                          dplyr::select("BCG (% of one-year-olds immunized)",  
                                        "HepB3 (% of one-year-olds immunized)",
                                        "Hib3 (% of one-year-olds immunized)", 
                                        "IPV1 (% of one-year-olds immunized)", 
                                        "MCV1 (% of one-year-olds immunized)", 
                                        "PCV3 (% of one-year-olds immunized)", 
                                        "Pol3 (% of one-year-olds immunized)", 
                                        "RCV1 (% of one-year-olds immunized)", 
                                        "RotaC (% of one-year-olds immunized)",
                                        "YFV (% of one-year-olds immunized)",  
                                        "DTP3 (% of one-year-olds immunized)"))) %>%
                          dplyr::select(cntryID = Code,
                                        year = Year, 
                                        typesOfVaccineCoverage = name,
                                        percImmunized = value) %>%
                          dplyr::mutate(year = as.numeric(year))




# childhoodVaccinePolicy <- childhoodVaccinePolicy %>%
#                             dplyr::select(cntryID = Code,
#                                           year = Year, 
#                                           childhoodVaccinePolicy = "Childhood vaccination policy")

trusdtInMedProfessional <- trusdtInMedProfessional %>%
                            dplyr::select(cntryID = Code,
                                          year = Year, 
                                          trusdtInMedProfessional = "Trust doctors and nurses in this country")  
                            
 
sharePplDisagreeVaccAreSafe <- sharePplDisagreeVaccAreSafe %>%
                                dplyr::select(cntryID = Code,
                                              year = Year, 
                                              sharePplDisagreeVaccAreSafe = "Share of people who disagree vaccines are safe (Wellcome Trust, 2019)")  
  
sharePplNeutralVaccAreSafe <- sharePplNeutralVaccAreSafe %>%
  dplyr::select(cntryID = Code,
                year = Year, 
                sharePplNeutralVaccAreSafe = "Share of people who neither agree nor disagree vaccines are effective (Wellcome Trust, 2019)")  


  
sharePplAgreeVaccAreSafe <- sharePplAgreeVaccAreSafe %>%
  dplyr::select(cntryID = Code,
                year = Year, 
                sharePplAgreeVaccAreSafe = "Share of people who agree vaccines are important for children to have (Wellcome Trust, 2019)")  

  
  
numNursesAndCMSPer1kPpl <- tidyr::pivot_longer(numNursesAndCMSPer1kPpl, cols = colnames(numNursesAndCMSPer1kPpl %>%
                                                                                            dplyr::select(dplyr::starts_with("19"),
                                                                                                          dplyr::starts_with("20")))) %>%
                            dplyr::select(cntryID = country,
                                          year = name, 
                                          numNursesAndCMSPer1kPpl = value) %>%
                            dplyr::mutate(year = as.numeric(year))


cc_nurses <- bind_rows(inner_join(Country %>% select(cntryID, countryName), numNursesAndCMSPer1kPpl %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_1), numNursesAndCMSPer1kPpl %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_2), numNursesAndCMSPer1kPpl %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first"),
                              inner_join(Country %>% select(cntryID, countryName = countryName_3), numNursesAndCMSPer1kPpl %>% select(cntryID),
                                         by = c("countryName" ="cntryID"), multiple = "first")) %>% 
                            distinct()


numNursesAndCMSPer1kPpl <- left_join(numNursesAndCMSPer1kPpl %>% rename(countryName = cntryID), 
                                      cc_nurses, by = c("countryName" = "countryName")) %>% 
                              filter(!is.na(cntryID)) %>%
                              filter(!is.na(countryName)) %>%
                              select(cntryID, year, numNursesAndCMSPer1kPpl)


Vaccination <- bind_rows(Vaccination,
                         typesOfVaccineCoverage,
                         #childhoodVaccinePolicy,
                         numNursesAndCMSPer1kPpl,
                         trusdtInMedProfessional,
                         sharePplDisagreeVaccAreSafe,
                         sharePplNeutralVaccAreSafe,
                         sharePplAgreeVaccAreSafe) %>%
            group_by(indID, cntryID, year, typesOfVaccineCoverage) %>%
            #summarise_if(is.numeric, list(~sum(., na.rm = TRUE))) %>%
            summarise_each(list(~sum(., na.rm = TRUE))) %>%
            filter(!is.na(cntryID)) %>%
            distinct() %>%
            ungroup()  %>%
            mutate_if(is.numeric, ~replace(., is.na(.), 0)) %>%
            mutate_if(is.character, ~replace(., is.na(.), "0"))


Vaccination <-  Vaccination %>% 
                  mutate(indID = "DI.MED.VACC") 

writexl::write_xlsx(Vaccination, "Vaccination.xlsx")


#--------------------------------------   WorkingHours (DONE) 
  


prodOutputPerHrsWorked <- readr::read_csv("...\\Data\\working hours\\labor-productivity-per-hour-PennWorldTable.csv")
annualWorkHrsWorker_gdpPerCapita <-  readr::read_csv("...\\Data\\working hours\\annual-working-hours-vs-gdp-per-capita-pwt.csv")
avgAnnuWorkHrsPerWorker <-  readr::read_csv("...\\Data\\working hours\\annual-working-hours-per-worker.csv")


WorkingHours <- data.frame(indID = NA,
                          cntryID = NA,
                          year = NA,
                          prodOutputPerHrsWorked = NA,
                          annualWorkHrsWorker = NA,
                          gdpPerCapita = NA,
                          avgAnnuWorkHrsPerWorker = NA)

prodOutputPerHrsWorked <- prodOutputPerHrsWorked %>%
  dplyr::select(cntryID = Code,
                year = Year, 
                prodOutputPerHrsWorked = "Productivity: output per hour worked")


avgAnnuWorkHrsPerWorker <- avgAnnuWorkHrsPerWorker %>%
  dplyr::select(cntryID = Code,
                year = Year, 
                avgAnnuWorkHrsPerWorker = "Average annual working hours per worker")


annualWorkHrsWorker_gdpPerCapita <-  annualWorkHrsWorker_gdpPerCapita %>%
  dplyr::select(cntryID = Code,
                year = Year, 
                annualWorkHrsWorker = "Annual working hours per worker",
                gdpPerCapita = "GDP per capita (output, multiple price benchmarks)")


WorkingHours <- bind_rows(WorkingHours,
                         prodOutputPerHrsWorked,
                         avgAnnuWorkHrsPerWorker,
                         annualWorkHrsWorker_gdpPerCapita) %>%
  group_by(indID, cntryID, year) %>%
  #summarise_if(is.numeric, list(~sum(., na.rm = TRUE))) %>%
  summarise_each(list(~sum(., na.rm = TRUE))) %>%
  filter(!is.na(cntryID)) %>%
  distinct() %>%
  ungroup()  %>%
  mutate_if(is.numeric, ~replace(., is.na(.), 0)) %>%
  mutate_if(is.character, ~replace(., is.na(.), "0"))

WorkingHours <-  WorkingHours %>% 
                  mutate(indID = "DI.WRK.PROD")

writexl::write_xlsx(WorkingHours, "WorkingHours.xlsx")


#--------------------------------------   SafeWaterAccess (DONE) 

df_5_14 <- readr::read_csv("...\\Data\\water unsafe\\causes-of-death-in-5-14-year-olds.csv")
df_15_49 <- readr::read_csv("...\\Data\\water unsafe\\causes-of-death-in-15-49-year-olds.csv")
df_50_69 <-readr::read_csv("...\\Data\\water unsafe\\causes-of-death-in-50-69-year-olds.csv")
df_70_up <- readr::read_csv("...\\Data\\water unsafe\\causes-of-death-in-70-year-olds.csv")
df_under_5 <- readr::read_csv("...\\Data\\water unsafe\\causes-of-death-in-children-under-5.csv")
risk_factor <- readr::read_csv("...\\Data\\water unsafe\\number-of-deaths-by-risk-factor.csv")
  
SafeWaterAccess <- data.frame(indID = NA,
                              cntryID = NA,
                              year = NA,
                              typeOfDeaths = NA,
                              #sex = NA,
                              ageGroup = NA,
                              #riskFactor = NA,
                              totalDeaths = NA)

risk_factor <- risk_factor %>% 
                rename_with(~gsub(".*Risk: (.+) - Sex.*", "\\1", .))

df_5_14 <- left_join((df_5_14 %>% 
            rename_with(~gsub(".*Deaths - (.+) - Sex.*", "\\1", .)) %>%
            mutate(ageGroup = "5-14 years")),
            risk_factor,
            by = c("Entity", "Code", "Year")) %>% 
            select(-Entity) %>%
            rename(cntryID = Code,
                   year = Year)

df_15_49 <- left_join((df_15_49 %>% 
                         rename_with(~gsub(".*Deaths - (.+) - Sex.*", "\\1", .)) %>%
                         mutate(ageGroup = "15-49 years")),
                      risk_factor,
                      by = c("Entity", "Code", "Year")) %>% 
            select(-Entity) %>%
            rename(cntryID = Code,
                   year = Year)

df_50_69 <- left_join((df_50_69 %>% 
                         rename_with(~gsub(".*Deaths - (.+) - Sex.*", "\\1", .)) %>%
                         mutate(ageGroup = "50-69 years")),
                      risk_factor,
                      by = c("Entity", "Code", "Year")) %>% 
              select(-Entity) %>%
              rename(cntryID = Code,
                     year = Year)

df_70_up <- left_join((df_70_up %>% 
                         rename_with(~gsub(".*Deaths - (.+) - Sex.*", "\\1", .)) %>%
                         mutate(ageGroup = "70+ years")),
                      risk_factor,
                      by = c("Entity", "Code", "Year")) %>% 
              select(-Entity) %>%
              rename(cntryID = Code,
                     year = Year)

df_under_5 <- left_join((df_under_5 %>% 
                           rename_with(~gsub(".*Deaths - (.+) - Sex.*", "\\1", .)) %>%
                           mutate(ageGroup = "Under 5 years")),
                        risk_factor,
                        by = c("Entity", "Code", "Year")) %>% 
                select(-Entity) %>%
                rename(cntryID = Code,
                       year = Year)


df_5_14 <- tidyr::pivot_longer(df_5_14, cols = colnames(df_5_14 %>%
                                  dplyr::select(-c(cntryID,
                                                   year,
                                                   ageGroup)))) %>%
                                  dplyr::select(cntryID,
                                                year,
                                                ageGroup,
                                                typeOfDeaths = name, 
                                                totalDeaths = value) %>%
                                  dplyr::mutate(year = as.numeric(year))


df_15_49 <- tidyr::pivot_longer(df_15_49, cols = colnames(df_15_49 %>%
                                  dplyr::select(-c(cntryID,
                                                   year,
                                                   ageGroup)))) %>%
                                  dplyr::select(cntryID,
                                                year,
                                                ageGroup,
                                                typeOfDeaths = name, 
                                                totalDeaths = value) %>%
                                  dplyr::mutate(year = as.numeric(year))


df_50_69 <- tidyr::pivot_longer(df_50_69, cols = colnames(df_50_69 %>%
                                                          dplyr::select(-c(cntryID,
                                                                           year,
                                                                           ageGroup)))) %>%
                                  dplyr::select(cntryID,
                                                year,
                                                ageGroup,
                                                typeOfDeaths = name, 
                                                totalDeaths = value) %>%
                                  dplyr::mutate(year = as.numeric(year))



df_70_up <- tidyr::pivot_longer(df_70_up, cols = colnames(df_70_up %>%
                                                          dplyr::select(-c(cntryID,
                                                                           year,
                                                                           ageGroup)))) %>%
                                dplyr::select(cntryID,
                                              year,
                                              ageGroup,
                                              typeOfDeaths = name, 
                                              totalDeaths = value) %>%
                                dplyr::mutate(year = as.numeric(year))



df_under_5 <- tidyr::pivot_longer(df_under_5, cols = colnames(df_under_5 %>%
                                                          dplyr::select(-c(cntryID,
                                                                           year,
                                                                           ageGroup)))) %>%
                              dplyr::select(cntryID,
                                            year,
                                            ageGroup,
                                            typeOfDeaths = name, 
                                            totalDeaths = value) %>%
                              dplyr::mutate(year = as.numeric(year))


SafeWaterAccess <- bind_rows(SafeWaterAccess,
                             df_5_14,
                             df_15_49,
                             df_50_69,
                             df_70_up,
                             df_under_5) %>%
  group_by(indID, cntryID, year,ageGroup,typeOfDeaths) %>%
  #summarise_if(is.numeric, list(~sum(., na.rm = TRUE))) %>%
  summarise_each(list(~sum(., na.rm = TRUE))) %>%
  filter(!is.na(cntryID)) %>%
  distinct() %>%
  ungroup()  %>%
  mutate_if(is.numeric, ~replace(., is.na(.), 0)) %>%
  mutate_if(is.character, ~replace(., is.na(.), "0")) %>%
  mutate(typeOfDeaths = ifelse(typeOfDeaths == "Fire, heat, and hot substances",
                               "Fire or heat or hot substances",
                               typeOfDeaths))

SafeWaterAccess <-  SafeWaterAccess %>% 
                    mutate(indID = "DI.DTH.RISK")


readr::write_csv(SafeWaterAccess, "SafeWaterAccess.csv")


#//// END









