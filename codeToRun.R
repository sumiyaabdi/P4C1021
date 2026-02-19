# Create cdm connection
connection <- DBI::dbConnect(duckdb::duckdb(dbdir = CDMConnector::eunomiaDir()))

cdm <- CDMConnector::cdmFromCon(con = con,
                                cdmSchema = "main",
                                writeSchema = "main")
