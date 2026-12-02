# Check that boot/DATA.bib describes the data that are used

# Before: boot/DATA.bib, boot/data, data/catage.csv
# After:  data_qc.csv (data)

# For each entry in DATA.bib, the check compares the description with the
# data copied to boot/data by taf.boot():
# - the entry exists in boot/data
# - the period in DATA.bib (e.g. 1980-2025) is the range of years in the
#   files: Lowestoft files (.dat, .txt) and tables with a Year column
# - the year in DATA.bib is the assessment year, the year after the last
#   year of catch data
# Problems are given as warnings and written to data/data_qc.csv; they do not
# stop the run. Only the entries in use are checked: the example entries
# (ending in _example) when run_example is TRUE, the others when it is FALSE.

library(TAF)
library(stockassessment)

mkdir("data")

# run_example: example or stock data
source("config.R")

bib <- read.bib("boot/DATA.bib")
is_example <- grepl("_example$", names(bib))
bib <- bib[is_example == run_example]

# Assessment year: the year after the last year of catch data (not checked
# when there is no data/catage.csv)
assessment_year <- if (file.exists("data/catage.csv")) {
  max(read.taf("data/catage.csv")$Year) + 1
} else NA

# Range of years in a file, or NULL if it has none that can be read
file_years <- function(file) {
  years <- tryCatch({
    if (grepl("\\.(dat|txt)$", file, ignore.case = TRUE)) {
      x <- suppressWarnings(read.ices(file))
      if (is.matrix(x)) rownames(x) else unlist(lapply(x, rownames))
    } else if (grepl("\\.csv$", file, ignore.case = TRUE)) {
      x <- read.csv(file, check.names = FALSE)
      x[[grep("^year$", names(x), ignore.case = TRUE)[1]]]
    }
  }, error = function(e) NULL)
  years <- suppressWarnings(as.numeric(years))
  years <- years[!is.na(years)]
  if (length(years) == 0) NULL else range(years)
}

checks <- data.frame()
for (key in names(bib)) {
  entry <- bib[[key]]
  path <- file.path("boot/data", key)
  files <- if (dir.exists(path)) {
    dir(path, recursive = TRUE, full.names = TRUE)
  } else if (file.exists(path)) path else character(0)

  years <- lapply(files, file_years)
  years <- unlist(years[!vapply(years, is.null, TRUE)])
  period_data <- if (length(years)) paste(min(years), max(years), sep = "-") else NA
  period_bib <- if (is.null(entry$period)) NA else
    gsub("[[:space:]]*-+[[:space:]]*", "-", trimws(entry$period))
  year_bib <- if (is.null(entry$year)) NA else entry$year

  status <- character(0)
  if (length(files) == 0) status <- c(status, "not found in boot/data")
  if (is.na(period_bib) && !is.na(period_data))
    status <- c(status, paste0("no period in DATA.bib (data ", period_data, ")"))
  if (!is.na(period_bib) && is.na(period_data))
    status <- c(status, "period in DATA.bib, but no years found in the data")
  if (!is.na(period_bib) && !is.na(period_data) && period_bib != period_data)
    status <- c(status, paste0("period ", period_bib, " in DATA.bib, ",
                               period_data, " in the data"))
  if (!is.na(assessment_year) && !identical(year_bib, as.character(assessment_year)))
    status <- c(status, paste0("year ", year_bib, " in DATA.bib, assessment year ",
                               assessment_year))
  status <- if (length(status)) paste(status, collapse = "; ") else "ok"
  if (status != "ok") warning("DATA.bib entry '", key, "': ", status, call. = FALSE)

  checks <- rbind(checks, data.frame(entry = key, year = year_bib,
                                     period_bib = period_bib,
                                     period_data = period_data,
                                     status = status))
}

print(checks)
write.taf(checks, "data_qc.csv", dir = "data", quote = TRUE)
