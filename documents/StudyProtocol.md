# Study Protocol

**Denosumab versus nitrogen-containing bisphosphonates and risk of dementia in older adults with osteoporosis**

**Study package:** APACdementia (APAC osteo-dementia)  
**Version:** 1.0  
**Date:** 2026-12-08  
**Status:** Draft — for protocol registration and ethics review  
**Study type:** Multi-database observational comparative effectiveness study (OHDSI network–ready)  

> Fields marked *[to be completed]* must be filled in before submission: principal investigator, contact details, registration number, and the final calendar study period for each participating data source.

---

## 1. Summary

This study emulates a target trial comparing new users of denosumab with new users of nitrogen-containing bisphosphonates (NBP; intravenous or oral) among adults aged 65 years or older with osteoporosis, all free of dementia at treatment initiation. The primary outcome is incident all-cause dementia; secondary outcomes are Alzheimer's disease and vascular dementia. Effects are estimated with an active-comparator, new-user cohort design using propensity-score matching and stratified Cox models, with negative-control outcomes and empirical calibration to assess residual bias. All analyses are specified in the reproducible OHDSI study package `APACdementia`.

---

## 2. Background and rationale

Osteoporosis treatments are long-term therapies, and any adverse cognitive effect would have substantial clinical and public-health impact. Denosumab (a RANKL inhibitor) and nitrogen-containing bisphosphonates are the two main first-line bone-targeting therapies in older adults, but comparative evidence on dementia risk is limited and confounded by indication, frailty, and differential monitoring.

This study addresses that gap by:

- using an **active comparator** (another osteoporosis treatment) rather than a non-user control, reducing confounding by the underlying osteoporosis severity and healthcare-seeking behaviour;
- enforcing a **new-user, treatment-naive** design with a 365-day washout to avoid prevalent-user and depletion-of-susceptibles biases;
- applying **large-scale propensity-score methods**, 1:10 or 1:1 matching, and stratified Cox regression;
- triangulating findings with **heterogeneity analyses** (sex, age, prior fracture, route of NBP) and an explicit **negative-control** calibration framework.

---

## 3. Objectives and hypotheses

### Primary objective
Estimate the hazard ratio (HR) for incident all-cause dementia associated with initiating denosumab compared with initiating NBP.

### Secondary objectives
1. Estimate the HR for Alzheimer's disease and vascular dementia separately.
2. Compare denosumab with intravenous NBP and with oral NBP separately.
3. Evaluate consistency of the effect across sex, age groups (65–74 and ≥75 years), and presence/absence of prior fracture.
4. Assess robustness of the estimate across alternative risk windows and propensity-score strategies.

### Hypothesis
No material difference in dementia risk between denosumab and NBP initiators; the study is designed as a safety/comparative-effectiveness evaluation rather than to confirm a specific effect size.

---

## 4. Study design

- **Design:** Retrospective, population-based, active-comparator, new-user cohort study emulating a target trial.
- **Index date:** Date of first qualifying treatment exposure (drug exposure record).
- **Time at risk:** Starts 180 days after index (primary analysis; latency/induction allowance) and ends at 1,825 days (5 years), with alternative windows starting at 365 days or ending at 1,095 days.
- **Censoring:** End of observation period, outcome occurrence, or end of the risk window, whichever comes first.
- **Outcome ascertainment:** First qualifying condition occurrence during the risk window; subjects with a prior outcome are excluded (`priorOutcomeLookback = 99999` days).
- **Confounding control:** Large-scale propensity score with regularized logistic regression; matching on the logit of the PS (caliper 0.2, standardized logit scale) or PS stratification; Cox model stratified on matched sets.
- **No fixed calendar dates** are imposed in the analysis settings (`studyStartDate`/`studyEndDate` are `NULL`); the observation window is determined by each data source and restricted to the common period between cohorts.

---

## 5. Data sources and setting

- **Data source:** An OMOP Common Data Model v5 database selected by the executing site (CDM schema supplied via `CDM_DATABASE_SCHEMA`).
- **Results location:** The site-specific results schema (`CDM_RESULTS_SCHEMA`) and cohort table (`CDM_COHORT_TABLE`). All connection details and site identifiers are supplied at runtime through environment variables and are not stored in this repository.
- **Eligible platforms:** SQL Server, Oracle, PostgreSQL, IBM Netezza, Impala, Amazon RedShift, BigQuery, Spark, Microsoft APS (via `DatabaseConnector`/`SqlRender`).
- **Network participation:** The package is structured for execution on additional OHDSI CDM data sources using the same cohort definitions and analysis list; each site retains its own data and only aggregate results are exported.
- **Required CDM tables:** `PERSON`, `OBSERVATION_PERIOD`, `CONDITION_OCCURRENCE`, `DRUG_EXPOSURE`, `DRUG_ERA`, `CONCEPT`, `CONCEPT_ANCESTOR`, plus vocabulary tables.

---

## 6. Study population

### Inclusion criteria (both exposure cohorts)
- At least one qualifying drug exposure (denosumab or NBP) in `DRUG_EXPOSURE`.
- Age **≥65 years** at index ("Osteoporosis Age ≥65").
- Evidence of **primary osteoporosis** (cohort concept set).
- Continuous observation before index sufficient for the 365-day baseline washout.

### Exclusion rules applied in the cohort definitions
The index cohort JSON definitions (`inst/cohorts/1333.json` for denosumab, `inst/cohorts/1336.json` for NBP) implement the following inclusion rules, which are reproduced here verbatim as rule labels:

| Exposure cohort | Rule sequence |
|---|---|
| Denosumab (1333) | Osteoporosis Age ≥65; No same day NBP; Treatment-naive; No secondary osteoporosis; No Paget disease; No malignancy; No advanced CKD / dialysis; No prior dementia; No recent hypocalcaemia |
| NBP, any route (1336) | Osteoporosis Age ≥65; No same day Denosumab; Treatment-naive; No secondary osteoporosis; No Paget disease; No malignancy; No advanced CKD / dialysis; No prior dementia; No recent hypocalcaemia |
| IV NBP (1335) | As NBP plus: No prior NBP of any route; No same-day oral NBP |
| Oral NBP (1342) | As NBP plus: No prior NBP of any route; No same-day IV NBP |

Subgroups replicate these rules with sex-specific (female 1344/1350, male 1345/1351), age-specific (65–74: 1346/1352; ≥75: 1347/1353), and fracture-status-specific (with fracture 1348/1354; without fracture 1349/1355) cohorts. Full computable definitions are in `inst/cohorts/*.json` and generated SQL in `inst/sql/sql_server/`.

**Washout:** 365 days of prior observation; first exposure only; duplicate subjects removed ("remove all"); no cap on cohort size.

---

## 7. Exposures, comparators, and outcomes

| Role | Cohort ID | Cohort |
|---|---:|---|
| Exposure | 1333 | Denosumab new users |
| Comparator | 1336 | NBP new users (any route) |
| Comparator | 1335 | Intravenous NBP new users |
| Comparator | 1342 | Oral NBP new users |
| Outcome (primary) | 1330 | All-cause dementia |
| Outcome (secondary) | 1337 | Alzheimer's disease ("confirmed AD", "no VaD") |
| Outcome (secondary) | 1338 | Vascular dementia ("confirmed VaD", "no AD") |

### Target–comparator–outcome pairs (`inst/settings/TcosOfInterest.csv`)

| Target | Comparator | Outcomes |
|---:|---:|---|
| 1333 | 1336 | 1338; 1337; 1330 |
| 1333 | 1335 | 1338; 1337; 1330 |
| 1333 | 1342 | 1338; 1337; 1330 |
| 1344 | 1350 | 1330 |
| 1345 | 1351 | 1330 |
| 1346 | 1352 | 1330 |
| 1347 | 1353 | 1330 |
| 1348 | 1354 | 1330 |
| 1349 | 1355 | 1330 |

---

## 8. Covariates and confounding assessment

Covariates are measured in the 365 days before index using the default `FeatureExtraction` covariate settings embedded in `inst/settings/cmAnalysisList.json`, including:

- demographics: age, age group, sex, race, ethnicity, index year/month;
- conditions: condition occurrence (any time prior, long term), condition groups, condition eras, Charlson index, DCSI, CHADS₂, CHADS₂-VASc;
- drugs: drug era long term / overlapping, drug group era long term / overlapping / short term / medium term;
- procedures and devices: procedure occurrence, device exposure;
- measurements: measurement long term / short term, measurement value and range groups;
- observation and visit counts.

The propensity score is fitted with regularized logistic regression (`Cyclops`, Laplacian prior variance 1 with cross-validation; up to 250,000 subjects for fitting; `errorOnHighCorrelation = TRUE`). Covariate balance is assessed after matching/stratification and exported for review.

---

## 9. Statistical analysis

### Analysis specifications (`inst/settings/cmAnalysisList.json`)

| Analysis | Description | Risk window (days) | PS strategy | Outcome model |
|---:|---|---|---|---|
| 1 | ITT5y_1to10_primary | 180–1,825 | 1:10 PS matching (caliper 0.2) | Stratified Cox |
| 2 | ITT3y_1to10 | 180–1,095 | 1:10 PS matching | Stratified Cox |
| 3 | ITT5y_1to1 | 180–1,825 | 1:1 PS matching | Stratified Cox |
| 4 | ITT5y_strat10 | 180–1,825 | PS stratification (5 strata), no matching | Stratified Cox |
| 5 | ITT5y_lat365 | 365–1,825 | 1:10 PS matching | Stratified Cox |

All analyses use `modelType = "cox"`, `stratified = TRUE`, `useCovariates = FALSE` in the outcome model, and a Laplacian prior with cross-validation. Effect estimates are reported as HR with 95% confidence intervals.

### Bias control and calibration

- **Negative controls:** 66 outcome negative controls (`inst/settings/NegativeControls.csv`, 594 target–comparator–outcome combinations), all of type `outcome`.
- **Positive control synthesis:** simulated outcome controls with effect sizes 1.5, 2, and 4 using a survival model, 365-day washout, first outcome only, and a Laplace prior with cross-validation (`StudySpecification.json`).
- **Empirical calibration:** main-effect estimates are calibrated against the null distribution derived from controls (`R/Export.R`, function `calibrate`).
- **Minimum cell count:** 5; all exported counts below this threshold are censored.

---

## 10. Subgroup and sensitivity analyses

Pre-specified subgroups (each with matched denosumab/NBP cohorts): female, male, age 65–74, age ≥75, prior fracture, no prior fracture. Sensitivity analyses: shorter (3-year) and longer-latency (365-day start) risk windows, 1:1 matching, and PS stratification. Intravenous and oral NBP are analyzed as separate comparators to assess route-specific effects.

---

## 11. Cohort diagnostics and quality assurance

`CohortDiagnostics` v3.0.3 is run with the following modules enabled: inclusion statistics, included source concepts, orphan concepts, index-event breakdown, incidence rates, time series, visit context, cohort relationships, and temporal cohort characterization (`minCellCount = 5`). Outputs are exported to `osteo_diagnostics` and can be reviewed in the Diagnostics Explorer (merged SQLite result, LAN port 4001). These diagnostics verify cohort instantiation, coding, and expected temporal patterns before effect estimates are interpreted.

---

## 12. Ethics, privacy, and data governance

- The study uses **de-identified, standardized OMOP CDM data**; no identifiable patient-level data leave the data source.
- Only aggregate results are exported, with **cell counts below 5 censored**.
- Each participating site is responsible for its own ethics approval, data-use agreement, and governance requirements *[to be completed]*.
- Study registration: *[to be completed]*.

---

## 13. Strengths and limitations

**Strengths:** active-comparator new-user design; explicit treatment-naive and washout rules; large-scale propensity modelling; 1:10 matching with sensitivity analyses; negative-control empirical calibration; reproducible, version-controlled OHDSI package; comprehensive cohort diagnostics.

**Limitations:** observational design cannot eliminate unmeasured confounding (e.g., frailty, prescriber preference, bone-density severity); misclassification of dementia subtypes is possible; results depend on CDM coding completeness and the single database currently executed; risk windows are fixed a priori and may not capture all latency patterns; the diagnosis of dementia requires validated algorithms that vary by site.

---

## 14. Timeline and deliverables

| Phase | Activity | Output |
|---|---|---|
| 1 | Protocol finalization, registration, ethics approvals | Registered protocol |
| 2 | Cohort instantiation and diagnostics | `osteo_diagnostics/Results_<database_id>.zip` |
| 3 | CohortMethod analyses, positive/negative controls | `output/` analysis files |
| 4 | Export, empirical calibration, packaging | `Results_<database_id>.zip`, Evidence Explorer data |
| 5 | Interpretation, manuscript, network dissemination | Manuscript and results explorer |

*Planned dates to be completed by the study team.*

---

## Appendix A — Software and reproducibility

- R 4.2.3; environment locked with `renv.lock`.
- Key packages: `APACdementia` 0.0.1, `CohortGenerator` 0.5.0, `CohortDiagnostics` 3.0.3, `DatabaseConnector` 5.0.2, `FeatureExtraction` 3.2.0, `CohortMethod` 4.2.2, `EmpiricalCalibration` 3.0.0, `MethodEvaluation` 2.2.0, `SqlRender` 1.9.2.
- Entry point: `extras/CodeToRun.R`; all settings are in `inst/settings/` and `inst/cohorts/`.
- Cohort and analysis code: `R/CreateAllCohorts.R`, `R/CohortMethod.R`, `R/SynthesizePositiveControls.R`, `R/Export.R`, `R/Main.R`.

## Appendix B — References

1. OHDSI. *The Book of OHDSI* (Observational Health Data Sciences and Informatics). https://ohdsi.github.io/TheBookOfOhdsi/
2. Hernán MA, Robins JM. *Causal Inference: What If*. Chapman & Hall/CRC, 2020.
3. Schuemie MJ, et al. Empirical calibration of observational databases. *Journal of the American Medical Informatics Association*, 2020.
4. OHDSI CohortDiagnostics documentation. https://ohdsi.github.io/CohortDiagnostics/
