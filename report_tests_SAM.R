# ====================================================================
# Report: tests
#
# Checks of the data, the model, the forecast and the output: one row per
# test with the result and the status (OK or WARNING). Shown on the second
# slide of the presentation
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data/data_qc.csv (data_qc.R), fit.rds, retro_fit.rds,
#         leaveoneout.rds (model/assessment), forecast.RData
#         (model/forecast), output/sag, output/asd
# After:  tests.csv (report/tests)

library(TAF)
library(stockassessment)

mkdir("report/tests")

# Limits of the tests. Mohn's rho: ICES guideline for long-lived stocks
# (-0.15 to 0.20; for short-lived stocks -0.22 to 0.30). Gradient: the
# largest absolute gradient of the fixed parameters at the optimum.
# Probability of SSB below Blim: 5%
rho_limits <- c(-0.15, 0.20)
max_gradient <- 1e-3
max_prob_blim <- 0.05

tests <- data.frame(group = character(), test = character(),
                    result = character(), status = character())
add_test <- function(group, test, result, ok) {
  tests[nrow(tests) + 1, ] <<- list(group, test, as.character(result),
                                    if (isTRUE(ok)) "OK" else "WARNING")
}

# Data: the checks of data_qc.R, one per DATA.bib entry
data_qc <- read.taf("data/data_qc.csv")
for (i in seq_len(nrow(data_qc))) {
  add_test("Data", paste("DATA.bib entry", data_qc$entry[i]),
           data_qc$status[i], data_qc$status[i] == "ok")
}

# Model: convergence, gradient and Hessian
fit <- readRDS("model/assessment/fit.rds")
add_test("Model", "SAM converged", fit$opt$message, fit$opt$convergence == 0)
grad <- max(abs(fit$sdrep$gradient.fixed))
add_test("Model", paste("Largest gradient below", max_gradient),
         signif(grad, 3), grad < max_gradient)
add_test("Model", "Hessian positive definite", fit$sdrep$pdHess,
         fit$sdrep$pdHess)

# Diagnostics: retrospective peels and leave-one-out runs converged, and
# Mohn's rho of SSB (lag 0) and Fbar (lag 1) within the limits
retro_fit <- readRDS("model/assessment/retro_fit.rds")
leaveoneout <- readRDS("model/assessment/leaveoneout.rds")
conv <- sapply(retro_fit, function(x) x$opt$convergence == 0)
add_test("Diagnostics", "Retrospective peels converged",
         paste(sum(conv), "of", length(conv)), all(conv))
conv <- sapply(leaveoneout, function(x) x$opt$convergence == 0)
add_test("Diagnostics", "Leave-one-out runs converged",
         paste(sum(conv), "of", length(conv)), all(conv))
rho_ssb <- mohn(retro_fit, lag = 0)[2]
rho_fbar <- mohn(retro_fit, lag = 1)[3]
add_test("Diagnostics", paste0("Mohn's rho SSB within ", rho_limits[1], " to ",
                               rho_limits[2]),
         round(rho_ssb, 3), rho_ssb >= rho_limits[1] & rho_ssb <= rho_limits[2])
add_test("Diagnostics", paste0("Mohn's rho Fbar within ", rho_limits[1], " to ",
                               rho_limits[2]),
         round(rho_fbar, 3), rho_fbar >= rho_limits[1] & rho_fbar <= rho_limits[2])

# Forecast: the basis of the advice (the first scenario) gives a catch, and
# the probability of SSB below Blim the year after the advice year
load("model/forecast/forecast.RData")
tab <- attr(ls.forecast[[1]], "tab")
advice.yr <- as.character(ls.forecast[[1]][[3]]$year)
catch <- tab[advice.yr, "catch:median"]
add_test("Forecast", paste("Catch in", advice.yr, "of", names(ls.forecast)[1]),
         round(catch), is.finite(catch) && catch >= 0)
options <- read.taf("output/assessment/forecast_catch_options.csv")
prob <- options$prob_ssb_below_blim[1]
add_test("Forecast", paste0("Probability of SSB below Blim below ",
                            100 * max_prob_blim, "%"),
         paste0(round(100 * prob, 1), "%"), prob < max_prob_blim)

# Output: the upload files are written
add_test("Output", "SAG upload file written",
         paste(dir("output/sag"), collapse = ", "),
         length(dir("output/sag", pattern = "\\.csv$")) == 1)
add_test("Output", "ASD upload file written",
         paste(dir("output/asd"), collapse = ", "),
         length(dir("output/asd", pattern = "\\.xml$")) == 1)

write.taf(tests, dir = "report/tests", quote = TRUE)
