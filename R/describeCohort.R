# Create eunomia cdm connection for testing
CDMConnector::requireEunomia() 
connection <- DBI::dbConnect(duckdb::duckdb(dbdir = CDMConnector::eunomiaDir()))

cdm <- CDMConnector::cdmFromCon(con = connection,
                                cdmSchema = "main",
                                writeSchema = "main")


cohortSet <- CDMConnector::readCohortSet('inst/cohorts')

cdm  <- CDMConnector::generateCohortSet(
  cdm = cdm,
  cohortSet = cohortSet,
  name = "alzheimers"
)

# Use `PatientProfiles` to add age and sex categories to cohort tables --> useful for testwriting?

cdm$alzheimers <- cdm$alzheimers |> 
  PatientProfiles::addAge(ageGroup = list(
  "0 to 17" = c(0, 17),
  "18 to 55" = c(18, 55),
  "56 to 65" = c(56, 65),
  "66 to 75" = c(66, 75),
  "76 to 85" = c(76, 85),
  ">= 86" = c(86, Inf)
  )) |>
  addSex() |>
  addInObservation() |>
  addPriorObservation() |>
  addFutureObservation()


# test incidence prevalence
cdm <- IncidencePrevalence::generateDenominatorCohortSet(
  cdm,
  "denominator",
  cohortDateRange = as.Date(c("2014-01-01", "2024-12-31")),
  ageGroup = list(
    c(18, 55), 
    c(56, 65), 
    c(66, 75), 
    c(76, 85), 
    c(86, 150)),
  sex = c("Male", "Female", "Both"),
  daysPriorObservation = 365,
  requirementInteractions = TRUE
)

prev <- IncidencePrevalence::estimatePeriodPrevalence(
  cdm = cdm,
  denominatorTable = "alzheimers",
  outcomeTable = "outcome",
  interval = "quarters"
)
