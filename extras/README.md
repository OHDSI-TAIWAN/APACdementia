# ATLAS definitions for Objective 1 (descriptive)

Import these files into your local ATLAS (Utilities → Import), generate them on your CDM, and export the results.

| File | ATLAS module | Content |
|---|---|---|
| `IncidenceRate_Dmab_vs_NBP.json` | Incidence Rates | Targets: denosumab (1333), NBP (1336), IV NBP (1335), oral NBP (1342) new users. Outcomes: all-cause dementia (1330), Alzheimer's disease (1337), vascular dementia (1338). Time-at-risk: day 180 to day 1,825 after cohort start. Strata: female, age ≥75, fragility fracture history. |
| `Characterization_Dmab_vs_NBP.json` | Characterizations | Baseline characteristics of the same four cohorts, stratified by sex, age group and fracture history. |

The cohort definitions are embedded in the files and are identical to those in `inst/cohorts/`. ATLAS exports are not suppressed automatically: replace counts below 5 with "<5" before sending the results to the study coordinator together with `export/Results_<databaseId>.zip` (protocol v0.3, Section 8.9).
