# View CohortDiagnostics results with the Diagnostics Explorer Shiny app.
# Run this ONLY AFTER extras/CodeToRun.R has finished and a Results_*.zip
# exists in the diagnostics output folder.

library(CohortDiagnostics)

diagnosticsFolder <- Sys.getenv("DIAGNOSTICS_FOLDER",
                                unset = file.path(getwd(), "osteo_diagnostics"))
zips <- list.files(diagnosticsFolder, pattern = "^Results_.*\\.zip$", full.names = TRUE)
if (!length(zips)) {
  stop("No Results_*.zip found in ", diagnosticsFolder,
       ". Wait for executeDiagnostics() to finish.")
}

# The first argument of launchDiagnosticsExplorer() is a SQLite database FILE,
# not the export folder, so merge the zipped results into SQLite first.
sqliteDb <- file.path(diagnosticsFolder, "CohortDiagnostics.sqlite")
CohortDiagnostics::createMergedResultsFile(
  dataFolder   = diagnosticsFolder,
  sqliteDbPath = sqliteDb,
  overwrite    = TRUE
)

# Bind to all interfaces on port 4001 (adjust if this port is in use).
# runOverNetwork = TRUE calls the Windows-only "ipconfig" command and fails on
# Linux/macOS servers, so bind to all interfaces with shiny.host instead and
# open http://<server-ip>:4001 in a browser.
options(shiny.port = 4001, shiny.host = "0.0.0.0")
CohortDiagnostics::launchDiagnosticsExplorer(
  sqliteDbPath   = sqliteDb,
  runOverNetwork = FALSE,
  port           = 4001
)
