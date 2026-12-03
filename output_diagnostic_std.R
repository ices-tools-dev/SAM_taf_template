# ====================================================================
# Standard diagnostics
#
# Tables and figures of the diagnostics every assessment must have, in four
# parts:
#   1. Convergence and model stability
#   2. Plausibility
#   3. Goodness of fit: residual analysis
#   4. Retrospective pattern analysis
# The file names start with the part they belong to: convergence_,
# plausibility_, fit_ and retro_. The diagnostics are run in
# model_assessment_SAM.R. Diagnostics that are not needed for every
# assessment go in output_diagnostic_ext.R
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: fit.rds, jitter.rds (when run), residuals.rds, procres.rds, retro_fit.rds
#         (model/assessment); previous_assessment/ or
#         previous_assessment_example/ (boot/data): fit_old.rds
# After:  tables (csv) and figures (png) (output/diagnostic_std)

library(TAF)
library(stockassessment)

# Functions: save_png(), plot_selectivity(),
# sam_parameters(), plot_sam_parameters()
source("utilities.R")

dir <- "output/diagnostic_std"
mkdir(dir)

# SAM fit and diagnostics, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")
res <- readRDS("model/assessment/residuals.rds")
pres <- readRDS("model/assessment/procres.rds")
retro_fit <- readRDS("model/assessment/retro_fit.rds")

# Last year's assessment: the example in
# boot/data/previous_assessment_example, or the stock's own in
# boot/data/previous_assessment, set by run_example in config.R
source("config.R")
previous_folder <- if (run_example) "previous_assessment_example" else "previous_assessment"
fit_old <- readRDS(taf.data.path(previous_folder, "fit_old.rds"))


# ====================================================================
# 1. Convergence and model stability
# ====================================================================

# Convergence: the optimiser converged, the largest gradient of the fixed
# parameters at the optimum, and whether the Hessian is positive definite.
# With log-likelihood, number of parameters and AIC
convergence <- data.frame(
  converged = fit$opt$convergence == 0,
  message = fit$opt$message,
  max_gradient = max(abs(fit$sdrep$gradient.fixed)),
  pd_hessian = fit$sdrep$pdHess,
  modeltable(fit), check.names = FALSE)

write.taf(convergence, dir = dir)

# Stability (jitter), when it was run in model_assessment_SAM.R
# (run_jitter): SAM's summary of the refits from starting values changed
# at random, print(jitter). For each parameter group, SSB, Fbar,
# recruitment, catch and the log-likelihood: the largest absolute
# difference between the refits and the fit
if (file.exists("model/assessment/jitter.rds")) {
  jitter <- readRDS("model/assessment/jitter.rds")
  capture.output(jitter_summary <- print(jitter))
  convergence_jitter <- data.frame(quantity = rownames(jitter_summary),
                                   max_abs_delta = jitter_summary[, 1])
  write.taf(convergence_jitter, dir = dir)
}


# ====================================================================
# 2. Plausibility
# ====================================================================

# Parameter estimates of this year's and last year's assessment, with
# confidence intervals, by type (catchability, observation and process SD),
# labelled with the fleet and ages from the configuration. Large changes
# from one year to the next should be explained (new data, a change in the
# configuration)
save_png(plot_sam_parameters(list(current = fit, previous = fit_old)),
         "plausibility_parameters", dir = dir, width = 10)

# Table of all parameters: this year's estimate with its confidence
# interval, and last year's estimate
current <- sam_parameters(fit)
previous <- sam_parameters(fit_old)[c("parameter", "label", "estimate")]
names(previous)[3] <- "previous"
plausibility_parameters <- merge(current, previous, by = c("parameter", "label"),
                                 all.x = TRUE, sort = FALSE)
plausibility_parameters <- plausibility_parameters[
  c("type", "label", "estimate", "low", "high", "previous")]
write.taf(plausibility_parameters, dir = dir)

# Selectivity (F/Fbar at age) by year
save_png(plot_selectivity(fit), "plausibility_selectivity", dir = dir,
         height = 8)


# ====================================================================
# 3. Goodness of fit: residual analysis
# ====================================================================

# Fit to the observations, one figure per fleet
for (f in seq_along(attr(fit$data, "fleetNames"))) {
  name <- gsub("[^a-z0-9]+", "_", tolower(trimws(attr(fit$data, "fleetNames")[f])))
  save_png(fitplot(fit, fleets = f), paste0("fit_fleet_", name), dir = dir)
}

# One-observation-ahead residuals, and process residuals of N and F
save_png(plot(res), "fit_residuals", dir = dir)
save_png(plot(pres), "fit_process_residuals", dir = dir)


# ====================================================================
# 4. Retrospective pattern analysis
# ====================================================================

# Mohn's rho, lag 0 and lag 1
retro_mohns_rho <- data.frame(lag = c(0, 1),
                              rbind(mohn(retro_fit, lag = 0),
                                    mohn(retro_fit, lag = 1)),
                              check.names = FALSE)
write.taf(retro_mohns_rho, dir = dir)

# SSB, Fbar, recruitment and catch of the peels
save_png(plot(retro_fit), "retro", dir = dir, height = 9)

# Parameters of the peels and the fit, labelled with the last data year of
# each run: the parameters should be stable when years are removed
peels <- c(unclass(retro_fit), list(fit))
names(peels) <- paste("data to", sapply(peels, function(x) max(x$data$years)))
save_png(plot_sam_parameters(peels), "retro_parameters", dir = dir, width = 11)
