# ====================================================================
# Report: tests
#
# Checks of the data, the model and the upload files: one row per
# test with the result and the status (OK, WARNING, NOT CHECKED, or N/A
# when there is no earlier run on GitHub to compare with). Shown
# on the second
# slide of the presentation
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data/data_qc.csv (data_qc.R), model/assessment/fit.rds,
#         output/qc/datsu_checks.csv (output_qc.R),
#         report/tests/github_comparison.csv (report_compare_github.R)
# After:  tests.csv (report/tests)

library(TAF)
library(stockassessment)

mkdir("report/tests")

# Limit of the largest absolute gradient of the fixed parameters at the
# optimum
max_gradient <- 1e-3

tests <- data.frame(group = character(), test = character(),
                    result = character(), status = character())
add_test <- function(group, test, result, ok, status = NULL) {
  if (is.null(status)) {
    status <- if (is.na(ok)) "NOT CHECKED" else if (isTRUE(ok)) "OK" else "WARNING"
  }
  tests[nrow(tests) + 1, ] <<- list(group, test, as.character(result), status)
}

# Data: the checks of data_qc.R (the DATA.bib entries are found, and their
# year and period match the data), with the entries that are not ok
data_qc <- read.taf("data/data_qc.csv")
ok <- data_qc$status == "ok"
add_test("Data", "DATA.bib entries match the data",
         if (all(ok)) paste(sum(ok), "of", length(ok), "ok")
         else paste0(data_qc$entry[!ok], ": ", data_qc$status[!ok], collapse = "; "),
         all(ok))

# Model: convergence, gradient and Hessian
fit <- readRDS("model/assessment/fit.rds")
add_test("Model", "SAM converged", fit$opt$message, fit$opt$convergence == 0)
grad <- max(abs(fit$sdrep$gradient.fixed))
add_test("Model", paste("Largest gradient below", max_gradient),
         signif(grad, 3), grad < max_gradient)
add_test("Model", "Hessian positive definite", fit$sdrep$pdHess,
         fit$sdrep$pdHess)

# Upload files: the files pass the checks ICES runs when they are
# uploaded (DATSU, from output_qc.R), so they are ready to be sent. One
# test per record type (SAG: AA stock information, AF summary by year).
# The failed checks are in output/qc/datsu_failures.csv
datsu <- read.taf("output/qc/datsu_checks.csv")
records <- c(AA = "stock information", AF = "summary by year")
for (i in seq_len(nrow(datsu))) {
  record <- if (is.na(datsu$record[i])) "" else
    paste0(", ", records[datsu$record[i]], " (", datsu$record[i], ")")
  add_test("Upload files", paste0(datsu$upload[i],
                                  " file passes the ICES upload checks", record),
           datsu$status[i],
           if (grepl("^not checked", datsu$status[i])) NA
           else datsu$status[i] == "passed")
}

# Comparison with the last run on GitHub: the csv files are identical (within
# the tolerance), and no files are new or missing. The files that differ
# are in report/tests/github_comparison.csv
comparison <- read.taf("report/tests/github_comparison.csv")
if (all(is.na(comparison$file))) {
  # No earlier run, e.g. the first run of the workflow: there is nothing on
  # GitHub yet when the presentation is made
  add_test("GitHub", "Results match the last run on GitHub",
           "No earlier run on GitHub", NA, status = "N/A")
} else {
  n <- function(pattern) sum(grepl(pattern, comparison$status))
  csv <- grepl("\\.csv$", comparison$file) & !comparison$status %in% c("new", "missing")
  add_test("GitHub", "Results match the last run on GitHub",
           paste0(sum(comparison$status[csv] == "identical"), " of ", sum(csv),
                  " csv files identical, ", n("^different"), " different, ",
                  n("^new$"), " new, ", n("^missing$"), " missing"),
           n("^different") + n("^new$") + n("^missing$") == 0)
}

write.taf(tests, dir = "report/tests", quote = TRUE)
