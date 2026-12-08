library(APACdementia)

# CohortDiagnostics: pin to v3.0.3 (BIGINT fix for large CDMs).
# GitHub HEAD (3.4.2) requires FeatureExtraction >= 3.7.1 and
# CohortGenerator >= 0.10.0, incompatible with this project's pins.
if (!requireNamespace("CohortDiagnostics", quietly = TRUE)) {
  remotes::install_github("OHDSI/CohortDiagnostics@v3.0.3",
                          dependencies = FALSE,
                          upgrade = FALSE)
}

# Optional: specify where the temporary files (used by the Andromeda package) will be created:
options(andromedaTempFolder = "/tmp/andromedaTemp")

# Maximum number of cores to be used:
maxCores <- parallel::detectCores() - 1

# The folder where the study intermediate and result files will be written:
outputFolder <- "output"
# Absolute path: relative exportFolder breaks the final zip step in CD 3.0.3
diagnosticsFolder <- file.path(getwd(), "osteo_diagnostics")

# ── Database configuration ───────────────────────────────────────────────────
# Supply all site-specific values through environment variables (or keyring).
# Never commit server names, usernames, passwords, or schema names to this repo.
env <- function(name, default = NULL) {
  value <- Sys.getenv(name, unset = "")
  if (value == "") {
    if (is.null(default)) stop("Missing required environment variable: ", name)
    return(default)
  }
  value
}

dbms                 <- env("CDM_DBMS", "sql server")
dbServer             <- env("CDM_SERVER")
dbUser               <- env("CDM_USER")
dbPassword           <- env("CDM_PASSWORD")
pathToDriver         <- env("CDM_JDBC_DRIVER", "~/.config/jdbc")
cdmDatabaseSchema    <- env("CDM_DATABASE_SCHEMA")
cohortDatabaseSchema <- env("CDM_RESULTS_SCHEMA")
cohortTable          <- env("CDM_COHORT_TABLE", "osteo2dementia")

connectionDetails <- DatabaseConnector::createConnectionDetails(
  dbms         = dbms,
  server       = dbServer,
  user         = dbUser,
  password     = dbPassword,
  pathToDriver = pathToDriver
)

# Database labels used only in exported result files:
databaseId          <- env("CDM_DATABASE_ID", "NEW_DATABASE")
databaseName        <- env("CDM_DATABASE_NAME", databaseId)
databaseDescription <- env("CDM_DATABASE_DESCRIPTION", databaseId)

# For some database platforms (e.g. Oracle): define a schema that can be used to emulate temp tables:
options(sqlRenderTempEmulationSchema = NULL)

# Cohort definitions and table names required by CohortDiagnostics.
cohortDefinitionSet <- CohortGenerator::getCohortDefinitionSet(
  packageName         = "APACdementia",
  settingsFileName    = "CohortsSnakeCase.csv",
  cohortFileNameValue = "cohortId"
)
cohortTableNames <- CohortGenerator::getCohortTableNames(cohortTable = cohortTable)


execute(connectionDetails = connectionDetails,
        cdmDatabaseSchema = cdmDatabaseSchema,
        cohortDatabaseSchema = cohortDatabaseSchema,
        cohortTable = cohortTable,
        outputFolder = outputFolder,
        databaseId = databaseId,
        databaseName = databaseName,
        databaseDescription = databaseDescription,
        verifyDependencies = F,
        createCohorts = T,
        synthesizePositiveControls = T,
        runAnalyses = TRUE,
        packageResults = TRUE,
        maxCores = maxCores)

# Cohort Diagnostics (requires the cohorts instantiated by execute() above)
CohortDiagnostics::executeDiagnostics(
  cohortDefinitionSet               = cohortDefinitionSet,
  connectionDetails                 = connectionDetails,
  cdmDatabaseSchema                 = cdmDatabaseSchema,
  cohortDatabaseSchema              = cohortDatabaseSchema,
  cohortTable                       = cohortTable,
  cohortTableNames                  = cohortTableNames,
  exportFolder                      = diagnosticsFolder,
  databaseId                        = databaseId,
  runInclusionStatistics            = TRUE,
  runIncludedSourceConcepts         = TRUE,
  runOrphanConcepts                 = TRUE,
  runBreakdownIndexEvents           = TRUE,
  runIncidenceRate                  = TRUE,
  runTimeSeries                     = TRUE,
  runVisitContext                   = TRUE,
  runCohortRelationship             = TRUE,
  runTemporalCohortCharacterization = TRUE,
  minCellCount                      = 5
)

# Visualize CohortDiagnostics results: the viewer needs a SQLite database
# built from the zipped diagnostics output, not the export folder itself.
sqliteDb <- file.path(diagnosticsFolder, "CohortDiagnostics.sqlite")
CohortDiagnostics::createMergedResultsFile(
  dataFolder   = diagnosticsFolder,
  sqliteDbPath = sqliteDb,
  overwrite    = TRUE
)

# Bind to all interfaces on port 4001 (adjust if the port is in use).
# runOverNetwork = TRUE calls the Windows-only "ipconfig" command and fails on
# Linux/macOS servers, so bind to all interfaces with shiny.host instead and
# open http://<server-ip>:4001 in a browser.
options(shiny.port = 4001, shiny.host = "0.0.0.0")
CohortDiagnostics::launchDiagnosticsExplorer(
  sqliteDbPath   = sqliteDb,
  runOverNetwork = FALSE,
  port           = 4001
)

resultsZipFile <- file.path(outputFolder, "export", paste0("Results_", databaseId, ".zip"))
dataFolder <- file.path(outputFolder, "shinyData")

# You can inspect the results if you want:
prepareForEvidenceExplorer(resultsZipFile = resultsZipFile, dataFolder = dataFolder)
# blind = TRUE hides effect estimates so that study diagnostics are reviewed first
# (protocol v0.3, Section 8.6). Set blind = FALSE only after diagnostics are reviewed.
launchEvidenceExplorer(dataFolder = dataFolder, blind = TRUE, launch.browser = FALSE)
