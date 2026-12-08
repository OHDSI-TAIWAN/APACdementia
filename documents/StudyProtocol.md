# Study Protocol

The current study protocol is **version 0.3 (December 8, 2026)**:

- [Protocol_Antiresorptives_Drugs_Dementia_v0.3.pdf](Protocol_Antiresorptives_Drugs_Dementia_v0.3.pdf)
- [Protocol_Antiresorptives_Drugs_Dementia_v0.3.docx](Protocol_Antiresorptives_Drugs_Dementia_v0.3.docx)

**Dementia Incidence and the Comparative Risk of Dementia with Denosumab versus Nitrogen-Containing Bisphosphonates among Older Adults with Osteoporosis: A Multinational Real-World Data Study**

Key points for data partners:

- Primary analysis: denosumab vs. NBP new users, all-cause dementia, ITT from day 180 to day 1,825 after the index date, 1:10 PS matching (package analysis 1, `ITT5y_1to10_primary`). A 1-year latency (analysis 5, `ITT5y_lat365`) is a sensitivity analysis.
- Study diagnostics (max SMD < 0.25; > 30% of each cohort with preference score 0.3–0.7; EASE < 0.25) are reviewed before effect estimates are examined (`blind = TRUE` in the Evidence Explorer).
- Objective 1 (descriptive): import the ATLAS definitions in `extras/atlas/` (incidence rates and characterization), generate them on your CDM and export the results.
- Send to the study coordinator: `export/Results_<databaseId>.zip` (Objective 2) and the exported ATLAS results (Objective 1), with counts below 5 suppressed.

See the amendment table (Section 4) for changes between versions.
