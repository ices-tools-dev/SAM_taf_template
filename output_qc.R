# ====================================================================
# Output QC
#
# Check the SAG and ASD upload files against the DATSU checks, the checks
# ICES runs when the files are uploaded
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: output/sag/<stock>_sag_upload.csv, output/asd/<stock>_asd_upload.xml
# After:  datsu_checks.csv, datsu_failures.csv (output/qc)

# The checks run locally with icesDatsuQC: only the check definitions are
# downloaded from DATSU, no data are sent. If DATSU cannot be reached, a
# file is recorded as not checked and the run carries on

library(TAF)
library(icesDatsuQC)

mkdir("output/qc")

# DATSU dataset version and record types of each upload file. SAG is 126
# (as in icesSAG::uploadStock). ASD has no DATSU dataset yet
uploads <- list(
  SAG = list(file = dir("output/sag", "_sag_upload\\.csv$", full.names = TRUE),
             dataset = 126, records = c("AA", "AF")),
  ASD = list(file = dir("output/asd", "_asd_upload\\.xml$", full.names = TRUE),
             dataset = NA, records = NA)
)

# Check one record type of an upload file: "passed", "<n> failed" or "not
# checked: <reason>". The failed checks are added to failures
failures <- data.frame(upload = character(0), record = character(0),
                       Linenumber = integer(0), check_Description = character(0),
                       errorType = character(0))
check_record <- function(upload, u, record) {
  if (length(u$file) == 0) return("not checked: no file")
  if (is.na(u$dataset)) return("not checked: no DATSU dataset")
  # runQCChecks reads a file of one record type, so the lines of the record
  # are written to a temporary file
  lines <- readLines(u$file)
  lines <- lines[sub(",.*", "", gsub('"', "", lines)) == record]
  if (length(lines) == 0) return(paste("not checked: no", record, "records"))
  tmp <- tempfile(fileext = ".csv")
  writeLines(lines, tmp)
  qc <- tryCatch(icesDatsu::getListQCChecks(u$dataset, record),
                 error = function(e) NULL)
  if (!is.data.frame(qc)) return("not checked: DATSU did not return its checks")
  res <- tryCatch(runQCChecks(tmp, u$dataset, record), error = function(e) e)
  if (inherits(res, "error")) return(paste("not checked:", conditionMessage(res)))
  if (is.null(res)) return("passed")
  failures <<- rbind(failures, data.frame(upload = upload, record = record, res))
  paste(nrow(res), "failed")
}

datsu_checks <- do.call(rbind, lapply(names(uploads), function(upload) {
  u <- uploads[[upload]]
  do.call(rbind, lapply(u$records, function(record) {
    data.frame(upload = upload, file = basename(u$file[1]),
               dataset = u$dataset, record = record,
               status = check_record(upload, u, record))
  }))
}))
datsu_failures <- failures

write.taf(c("datsu_checks", "datsu_failures"), dir = "output/qc", quote = TRUE)
