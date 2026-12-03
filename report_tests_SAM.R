# ====================================================================
# Report: tests
#
# Checks of the model and the upload files: one row per
# test with the result and the status (OK, WARNING or NOT CHECKED). Shown
# on the second slide of the presentation
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: model/assessment/fit.rds,
#         output/diagnostic_std/convergence_jitter.csv (output_diagnostic_std.R),
#         output/qc/datsu_checks.csv (output_qc.R)
# After:  tests.csv (report/tests)

library(TAF)
library(stockassessment)

mkdir("report/tests")

# Limit of the largest absolute gradient of the fixed parameters at the
# optimum
max_gradient <- 1e-3

tests <- data.frame(group = character(), test = character(),
                    result = character(), status = character())
add_test <- function(group, test, result, ok) {
  status <- if (is.na(ok)) "NOT CHECKED" else if (isTRUE(ok)) "OK" else "WARNING"
  tests[nrow(tests) + 1, ] <<- list(group, test, as.character(result), status)
}

# Model: convergence, gradient and Hessian
fit <- readRDS("model/assessment/fit.rds")
add_test("Model", "SAM converged", fit$opt$message, fit$opt$convergence == 0)
grad <- max(abs(fit$sdrep$gradient.fixed))
add_test("Model", paste("Largest gradient below", max_gradient),
         signif(grad, 3), grad < max_gradient)
add_test("Model", "Hessian positive definite", fit$sdrep$pdHess,
         fit$sdrep$pdHess)

# Model stability: the jitter refits reach the same optimum as the fit
# (largest change in log-likelihood below 1e-3, from SAM's jitter summary
# in output_diagnostic_std.R). Not checked when the jitter was not run
# (run_jitter in model_assessment_SAM.R)
jitter_file <- "output/diagnostic_std/convergence_jitter.csv"
if (file.exists(jitter_file)) {
  jitter <- read.taf(jitter_file)
  loglik_delta <- jitter$max_abs_delta[jitter$quantity == "logLik"]
  add_test("Model", "Jitter refits reach the same optimum",
           paste("largest change in log-likelihood", signif(loglik_delta, 3)),
           loglik_delta < 1e-3)
} else {
  add_test("Model", "Jitter refits reach the same optimum",
           "jitter not run (run_jitter = FALSE)", NA)
}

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

write.taf(tests, dir = "report/tests", quote = TRUE)
