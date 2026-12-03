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

# Functions: save_png(), plot_sd_log(), plot_selectivity(),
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

# A jitter refit has reached the same optimum when its log-likelihood is
# within jitter_tolerance of the fit
jitter_tolerance <- 1e-3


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
# (run_jitter): the refits from starting values changed at random should
# reach the same optimum (log-likelihood) and give the same SSB, Fbar and
# recruitment
if (file.exists("model/assessment/jitter.rds")) {
  jitter <- readRDS("model/assessment/jitter.rds")
  max_rel_diff <- function(a, b) max(abs(a[, 1] / b[, 1] - 1))
  convergence_jitter <- data.frame(
    run = seq_along(jitter),
    converged = sapply(jitter, function(x) x$opt$convergence == 0),
    logLik = sapply(jitter, function(x) as.numeric(logLik(x))),
    logLik_diff = sapply(jitter, function(x) as.numeric(logLik(x) - logLik(fit))),
    ssb_max_rel_diff = sapply(jitter, function(x) max_rel_diff(ssbtable(x), ssbtable(fit))),
    fbar_max_rel_diff = sapply(jitter, function(x) max_rel_diff(fbartable(x), fbartable(fit))),
    rec_max_rel_diff = sapply(jitter, function(x) max_rel_diff(rectable(x), rectable(fit))))
  convergence_jitter$same_optimum <- convergence_jitter$converged &
    abs(convergence_jitter$logLik_diff) < jitter_tolerance
  write.taf(convergence_jitter, dir = dir)

  # Log-likelihood of each refit relative to the fit (0 is the same optimum),
  # and SSB, Fbar and recruitment of the refits on top of the fit
  save_png({
    plot(convergence_jitter$run, convergence_jitter$logLik_diff, pch = 16,
         xlab = "Jitter run", ylab = "Log-likelihood - log-likelihood of the fit")
    abline(h = 0, lty = 2)
  }, "convergence_jitter_loglik", dir = dir)
  save_png({
    par(mfrow = c(3, 1), mar = c(5, 6, 1, 1), mgp = c(4, 1, 0))
    ssbplot(jitter)
    fbarplot(jitter)
    recplot(jitter)
  }, "convergence_jitter", dir = dir, height = 9)
}


# ====================================================================
# 2. Plausibility
# ====================================================================

# Parameter estimates with confidence intervals, by type (catchability,
# observation and process SD), labelled with the fleet and ages from the
# configuration
plausibility_parameters <- sam_parameters(fit)
save_png(plot_sam_parameters(fit), "plausibility_parameters", dir = dir,
         width = 10)

# Survey catchability at age, and its standard deviation
qtab <- qtable(fit)
plausibility_catchability <- data.frame(Fleet = trimws(rownames(qtab)),
                                        unclass(qtab)[, ], check.names = FALSE)
plausibility_catchability_sd <- data.frame(Fleet = trimws(rownames(attr(qtab, "sd"))),
                                           attr(qtab, "sd"), check.names = FALSE)

write.taf(c("plausibility_parameters", "plausibility_catchability",
            "plausibility_catchability_sd"), dir = dir)

# Uncertainty of the estimates: SD of log recruitment, log SSB and log Fbar
save_png(plot_sd_log(fit, "logR", "SD of log(recruitment)"),
         "plausibility_sd_log_recruitment", dir = dir)
save_png(plot_sd_log(fit, "logssb", "SD of log(SSB)"),
         "plausibility_sd_log_ssb", dir = dir)
save_png(plot_sd_log(fit, "logfbar", "SD of log(Fbar)"),
         "plausibility_sd_log_fbar", dir = dir)

# Selectivity (F/Fbar at age) by year, and stock-recruitment
save_png(plot_selectivity(fit), "plausibility_selectivity", dir = dir,
         height = 8)
save_png(srplot(fit), "plausibility_stock_recruitment", dir = dir)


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

# Correlation between the ages of each fleet: as estimated by the model
# (observation correlation), and from the one-observation-ahead residuals
# (empirical correlation). They should be alike if the correlation
# structure of the configuration fits the data
save_png(corplot(fit), "fit_observation_correlation", dir = dir)
save_png(corplot(res), "fit_residual_correlation", dir = dir)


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

# Parameters of this year's and last year's assessment: large changes from
# one year to the next should be explained (new data, a change in the
# configuration)
save_png(plot_sam_parameters(list(current = fit, previous = fit_old)),
         "retro_parameters_previous_assessment", dir = dir, width = 10)
