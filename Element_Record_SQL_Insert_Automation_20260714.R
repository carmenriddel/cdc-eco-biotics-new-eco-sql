####################################################### LICENSE #######################################################
Copyright 2026 Province of British Columbia

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at 

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.


####################################################### Libraries #######################################################
library(tidyverse)
library(readxl)
#### Data ####
new_eco <- read_xlsx("data/new_ecos_20260714.xlsx", sheet = "Element") # used in Part 1
new_bgc <- read_xlsx("data/new_ecos_20260714.xlsx", sheet = "BGC") # used in Part 2
#### PART 1 Ecosystem Element Creation ####
#### 1. INSERT Statements for SCIENTIFIC_NAME ####
# this generates scientific name record for the CDC name for the element
# CDC names may change over time.
new_eco$sci.name.cdc.sql <- paste0(
  "INSERT INTO scientific_name (SCIENTIFIC_NAME, FORMATTED_SCIENTIFIC_NAME, D_NAME_CATEGORY_ID, D_CLASSIFICATION_LEVEL_ID, AUTHOR_NAME, REC_CREATE_USER, D_MAINTAINED_BY_STATUS_ID) 
  VALUES ('",
  trimws(new_eco$sci.cdc), "', '",
  trimws(new_eco$sci.cdc.html), "', ",
  "11, 52, 'BC', 'ida_test_77', 2);"
)

# this generates scientific name record for the BEC name for the element
# BEC names should come verbatim from the vegetation hierarchy and should never be modified. They are the durable linkage between BEC and Biotics.
new_eco$sci.name.bec.sql <- paste0(
  "INSERT INTO scientific_name (SCIENTIFIC_NAME, FORMATTED_SCIENTIFIC_NAME, D_NAME_CATEGORY_ID, D_CLASSIFICATION_LEVEL_ID, AUTHOR_NAME, REC_CREATE_USER, D_MAINTAINED_BY_STATUS_ID) 
  VALUES ('",
  trimws(new_eco$sci.bec), "', '",
  trimws(new_eco$sci.bec.html), "', ",
  "11, 52, 'BC', 'ida_test_77',2);"
)

#### 2. INSERT Statements for ELEMENT_GLOBAL ####
# CONCEPT_REFERENCE_ID = 292448 is the draft reference for the 2026 veg hierarchy
new_eco$elem.glo.sql <- paste0(
  "INSERT INTO element_global (ELCODE_BCD, GNAME_ID, CONCEPT_REFERENCE_ID, CONCEPT_NAME_ID, INACTIVE_IND, G_PRIMARY_COMMON_NAME, D_CLASSIFICATION_STATUS_ID, D_LANGUAGE_ID, REC_CREATE_USER, D_MAINTAINED_BY_STATUS_ID) 
  VALUES ('",
  trimws(new_eco$elcode), "', ",
  "(SELECT SCIENTIFIC_NAME_ID FROM scientific_name WHERE SCIENTIFIC_NAME = '", 
  trimws(new_eco$sci.cdc), "' AND REC_CREATE_USER = 'ida_test_77'), ",  "'292448', ",
  "(SELECT SCIENTIFIC_NAME_ID FROM scientific_name WHERE SCIENTIFIC_NAME = '", 
  trimws(new_eco$sci.bec), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'Y', ",
  "'", trimws(new_eco$com.ns), "', ",
  "1, 1, 'ida_test_77', 2);"
)


#### 3. INSERT Statements for SCIENTIFIC_NAME_REF ####
# REFERENCE_ID = 292448 is the draft reference for the 2026 veg hierarchy
new_eco$sci.ref.sql <- paste0(
  "INSERT INTO scientific_name_ref (SCIENTIFIC_NAME_ID, PRIMARY_NAME_REF_IND, REC_CREATE_USER, REFERENCE_ID) 
  VALUES (",
  "(SELECT SCIENTIFIC_NAME_ID FROM scientific_name WHERE SCIENTIFIC_NAME = '", 
  trimws(new_eco$sci.cdc), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'Y', 'ida_test_77', 292448);"
)

#### 4. INSERT Statements for ELEMENT_NATIONAL ####
new_eco$elem.nat.sql <- paste0(
  "INSERT INTO element_national (ELEMENT_GLOBAL_ID, NATION_ID, NNAME_ID, N_PRIMARY_COMMON_NAME, D_LANGUAGE_ID, REC_CREATE_USER, D_MAINTAINED_BY_STATUS_ID) 
  VALUES (",
  "(SELECT ELEMENT_GLOBAL_ID FROM element_global WHERE G_PRIMARY_COMMON_NAME = '", trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "38, ",
  "(SELECT scientific_name_id FROM scientific_name WHERE SCIENTIFIC_NAME = '", trimws(new_eco$sci.cdc), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'", trimws(new_eco$com.ns), "', ",
  "1, 'ida_test_77', 2);"
)

#### 5. INSERT Statements for COMMUNITY_NATIONAL ####
new_eco$com.nat.sql <- paste0(
  "INSERT INTO community_national (ELEMENT_NATIONAL_ID, D_CURR_PRESENCE_ABSENCE_ID, D_DIST_CONFIDENCE_ID, REC_CREATE_USER) 
  VALUES (",
  "(SELECT ELEMENT_NATIONAL_ID FROM element_national WHERE N_PRIMARY_COMMON_NAME = '", trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "1, 1, 'ida_test_77');"
)

#### 6. INSERT Statements for ELEMENT_SUBNATIONAL ####
new_eco$elem.sub.sql <- paste0(
  "INSERT INTO element_subnational (ELEMENT_NATIONAL_ID, SUBNATION_ID, SNAME_ID, S_PRIMARY_COMMON_NAME, D_LANGUAGE_ID, REC_CREATE_USER, D_DATA_SENSITIVE_ID, D_MAINTAINED_BY_STATUS_ID) 
  VALUES (",
  "(SELECT ELEMENT_NATIONAL_ID FROM element_national WHERE N_PRIMARY_COMMON_NAME = '", trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "61, ",
  "(SELECT scientific_name_id FROM scientific_name WHERE SCIENTIFIC_NAME = '", trimws(new_eco$sci.cdc), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'", trimws(new_eco$com.ns), "', ",
  "1, 'ida_test_77', 2, 2);"
)

#### 7. INSERT Statements for COMMUNITY_SUBNATIONAL ####
new_eco$com.sub.ns.sql <- paste0(
  "INSERT INTO community_subnational (ELEMENT_SUBNATIONAL_ID, D_CURR_PRESENCE_ABSENCE_ID, D_DIST_CONFIDENCE_ID, REC_CREATE_USER) 
  VALUES (",
  "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '", 
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "1, 1, 'ida_test_77');"
)

#### 8. INSERT Statements for ELEMENT_SUBNATL_REF ####
# REFERENCE_ID = 292448 is the draft reference for the 2026 veg hierarchy
new_eco$sub.ref.vh.sql <- paste0(
  "INSERT INTO element_subnatl_ref (ELEMENT_SUBNATIONAL_ID, REFERENCE_ID, SCIENTIFIC_NAME_IND, ",
  "PRIMARY_SCIENTIFIC_NAME_IND, CLASSIFICATION_TAXONOMY_IND, RANK_FACTORS_IND, REC_CREATE_USER) 
  VALUES (",
  "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '", 
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "292448, 'Y', 'Y', 'Y', 'N', 'ida_test_77');"
)

#### 8. (Continued) INSERT Statements for ELEMENT_SUBNATL_REF ####
# REFERENCE_ID = 292449 is the draft reference for LMH77
new_eco$sub.ref.77.sql <- paste0(
  "INSERT INTO element_subnatl_ref (ELEMENT_SUBNATIONAL_ID, REFERENCE_ID, SCIENTIFIC_NAME_IND, ",
  "PRIMARY_SCIENTIFIC_NAME_IND, CLASSIFICATION_TAXONOMY_IND, RANK_FACTORS_IND, REC_CREATE_USER) 
  VALUES (",
  "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '", 
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "292449, 'N', 'N', 'Y', 'Y', 'ida_test_77');"
)

# REFERENCE_ID = 169749 is the reference for LMH 52

new_eco$sub.ref.52.sql <- ifelse(
  new_eco$lmh52 == 1,
  paste0(
    "INSERT INTO element_subnatl_ref (ELEMENT_SUBNATIONAL_ID, REFERENCE_ID, SCIENTIFIC_NAME_IND, ",
    "PRIMARY_SCIENTIFIC_NAME_IND, CLASSIFICATION_TAXONOMY_IND, RANK_FACTORS_IND, REC_CREATE_USER) ",
    "VALUES (","(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '", 
    trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
    "169749, 'N', 'N', 'N', 'Y', 'ida_test_77');"
  ),
  ""
)

#### 8. (Continued) INSERT Statements for ELEMENT_GLOBAL_REF ####
# REFERENCE_ID = 292448 is the draft reference for the 2026 veg hierarchy
new_eco$glo.ref.sql <- paste0(
  "INSERT INTO element_global_ref (ELEMENT_GLOBAL_REF_ID, ELEMENT_GLOBAL_ID, REFERENCE_ID, ",
  "SCIENTIFIC_NAME_IND, PRIMARY_SCIENTIFIC_NAME_IND, CLASSIFICATION_TAXONOMY_IND, REC_CREATE_USER, DISPLAY_ORDER) ",
  "VALUES (",
  "getnextseq('element_global_ref'), ",
  "(SELECT ELEMENT_GLOBAL_ID FROM element_global WHERE G_PRIMARY_COMMON_NAME = '", trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "292448, 'Y', 'Y', 'Y', 'ida_test_77', 1);"
)

#### 9. INSERT Statements for OTHER_SUB_COMMON_NAME ####
#a. BEC Name (matches BEC) TO CONFIRM WITH CORA AND JASON THAT WE WANT THIS
new_eco$oth.sub.com.bec.sql <- paste0(
  "INSERT INTO other_sub_common_name (ELEMENT_SUBNATIONAL_ID, OTHER_SUB_COMMON_NAME, D_LANGUAGE_ID, REC_CREATE_USER) ", 
  "VALUES (", "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '", 
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'", trimws(new_eco$com.bec), "', ",
  "1, 'ida_test_77');"
)
#b. CDC Name for BCSEE (Matches CDC botany lowercase naming)
new_eco$oth.sub.com.cdc.sql <- paste0(
  "INSERT INTO other_sub_common_name (ELEMENT_SUBNATIONAL_ID, OTHER_SUB_COMMON_NAME, D_LANGUAGE_ID, REC_CREATE_USER) ", 
  "VALUES (", "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '", 
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'", trimws(new_eco$com.cdc), "', ",
  "7, 'ida_test_77');"
)
#c. nBEC Name for BCSEE
new_eco$oth.sub.com.nbec.sql <- paste0(
  "INSERT INTO other_sub_common_name (ELEMENT_SUBNATIONAL_ID, OTHER_SUB_COMMON_NAME, D_LANGUAGE_ID, REC_CREATE_USER) ", 
  "VALUES (", "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '", 
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'", trimws(new_eco$com.nbec), "', ",
  "1, 'ida_test_77');"
)

#### 10. INSERT Statements for EL_SUBNATL_AGENCY_STATUS ####
new_eco$agen.stat.sql <- paste0(
  "INSERT INTO el_subnatl_agency_status (ELEMENT_SUBNATIONAL_ID, AGENCY_NAME, AGENCY_STATUS, REC_CREATE_USER) 
  VALUES (","(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '",
  trimws(new_eco$com.ns), 
  "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'BC Conservation Data Centre','N/A', 'ida_test_77');"
)

#### 11. INSERT Statements for BC_COMM_SUB_ECOSYS_GRP ####
new_eco$eco.grp.sql <- paste0(
  "INSERT INTO bc_comm_sub_ecosys_grp (BC_COMM_SUB_ECOSYS_GRP_ID, ELEMENT_SUBNATIONAL_ID, ECOSYS_GRP_ID, DATE_ASSESSED, REC_CREATE_USER) 
  VALUES (","getnextseq('bc_comm_sub_ecosys_grp'), ",
  "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '",
  trimws(new_eco$com.ns), 
  "' AND REC_CREATE_USER = 'ida_test_77'), ","'", trimws(new_eco$eco.grp), "', '2025-07-15', 'ida_test_77');"
)

#### 12. INSERT Statements for SYNONYM_SUBNATIONAL ####
new_eco$syn.sub.sql <- paste0(
  "INSERT INTO synonym_subnational (ELEMENT_SUBNATIONAL_ID, SCIENTIFIC_NAME_ID, S_SYNONYM_ADD_DATE, REC_CREATE_USER) VALUES (",
  "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '",
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "(SELECT SCIENTIFIC_NAME_ID FROM scientific_name WHERE SCIENTIFIC_NAME = '", 
  trimws(new_eco$sci.bec), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'2025-07-15','ida_test_77');"
)

#### 13. INSERT Statements for COMM_CAS ####
# required to avoid the glitch that Robyn and Ira learned about where creation of a new CAS deletes some of the data in an element.
new_eco$comm.cas.sql <- paste0(
  "INSERT INTO comm_cas (ELEMENT_SUBNATIONAL_ID, REC_CREATE_USER) VALUES (",
  "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '",
  trimws(new_eco$com.ns), 
  "' AND REC_CREATE_USER = 'ida_test_77'), 'ida_test_77');"
)

#### 14. INSERT Statements for COMMUNITY_GLOBAL ####
new_eco$comm.glob.sql <- paste0(
  "INSERT INTO community_global (ELEMENT_GLOBAL_ID, RUDERAL_IND, CULTURAL_IND, ",
  "INVASIVE_IND, MODIFIED_MANAGED_IND, REC_CREATE_USER) ",
  "VALUES (",
  "(SELECT ELEMENT_GLOBAL_ID FROM element_global WHERE G_PRIMARY_COMMON_NAME = '", 
  trimws(new_eco$com.ns), "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'N', 'N', 'N', 'N', 'ida_test_77');"
)
#### 15. WRITE SQL Statements to File ####
# Generate today's date in yyyymmdd format
today <- format(Sys.Date(), "%Y%m%d")
# Create the filename with the date appended
sql_filename <- paste0("outputs/", "Ecology_Element_Insert_", today, ".sql")
# Open a connection to the output SQL file
sql_file <- file(sql_filename, open = "wt")
# Loop through each row and write the SQL statements in order, with a blank line between sets
for (i in 1:nrow(new_eco)) {
  writeLines(new_eco$sci.name.cdc.sql[i], sql_file)
  writeLines(new_eco$sci.name.bec.sql[i], sql_file)
  writeLines(new_eco$elem.glo.sql[i], sql_file)
  writeLines(new_eco$sci.ref.sql[i], sql_file)
  writeLines(new_eco$elem.nat.sql[i],sql_file)
  writeLines(new_eco$com.nat.sql[i],sql_file)
  writeLines(new_eco$elem.sub.sql[i],sql_file)
  writeLines(new_eco$com.sub.ns.sql[i],sql_file)
  writeLines(new_eco$sub.ref.vh.sql[i],sql_file)
  writeLines(new_eco$sub.ref.77.sql[i],sql_file)
  writeLines(new_eco$sub.ref.52.sql[i],sql_file)
  writeLines(new_eco$glo.ref.sql[i],sql_file)
  writeLines(new_eco$oth.sub.com.bec.sql[i],sql_file)
  writeLines(new_eco$oth.sub.com.cdc.sql[i],sql_file)
  writeLines(new_eco$oth.sub.com.nbec.sql[i],sql_file)
  writeLines(new_eco$agen.stat.sql[i],sql_file)
  writeLines(new_eco$eco.grp.sql[i],sql_file)
  writeLines(new_eco$syn.sub.sql[i],sql_file)
  writeLines(new_eco$comm.cas.sql[i],sql_file)
  writeLines(new_eco$comm.glob.sql[i],sql_file)
  writeLines("", sql_file) # Add a blank line between each set
}
# Close the file connection
close(sql_file)
#### PART 2 BGC Range ####

#### 16. INSERT Statements for BC_COMM_SUB_BGC ####
#E26MAC01BCCA is the 2026 BEC vegetation hierarchy
new_bgc$comm.sub.bgc.sql <- paste0(
  "INSERT INTO bc_comm_sub_bgc (BC_COMM_SUB_BGC_ID, ELEMENT_SUBNATIONAL_ID, BGC_CD, SITE_SERIES, D_OCCURRENCE_STATUS_ID, NOTE, REC_CREATE_USER) VALUES (",
  "getnextseq('bc_comm_sub_bgc'), ",
  "(SELECT ELEMENT_SUBNATIONAL_ID FROM element_subnational WHERE S_PRIMARY_COMMON_NAME = '",
  trimws(new_bgc$com.ns), 
  "' AND REC_CREATE_USER = 'ida_test_77'), ",
  "'", trimws(new_bgc$bgc), "', ",
  "'", trimws(new_bgc$ss), "', ",
  "1, 'Reference: E26MAC01BCCA', ",
  "'ida_test_77');"
)
#### 17. WRITE BGC SQL Statements to File ####
# Create the filename with the date appended
bgc.sql.name <- paste0("outputs/", "Ecology_BGC_Insert_", today, ".sql")
# Open the file for writing
sql_file <- file(bgc.sql.name, open = "wt")
# Loop through each row and write the SQL statements
for (i in 1:nrow(new_bgc)) {
  writeLines(new_bgc$comm.sub.bgc.sql[i], sql_file)
  writeLines("", sql_file)  # Add a blank line between entries
}
# Close the file connection
close(sql_file)