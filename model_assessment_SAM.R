# ====================================================================
# Run the SAM assessment
#
# Fit SAM with a ready-made model configuration, and run the diagnostics.
# The figures and tables of the diagnostics are made in
# output_diagnostic_std.R and output_diagnostic_ext.R
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data/data.stock.rds,
#         sam_config/ or sam_config_example/ (boot/data): model.cfg
# After:  fit.rds, jitter.rds, residuals.rds, procres.rds, retro_fit.rds,
#         leaveoneout.rds (model/assessment)

# The model configuration is read from model.cfg, a file written by
# stockassessment::saveConf(). To make one for the stock, set up the
# configuration in R (conf <- defcon(data), then change conf), and save it
# with saveConf(conf, "boot/initial/data/sam_config/model.cfg").

library(TAF)
library(stockassessment)

mkdir("model/assessment")

# Configuration folder. TRUE uses the configuration for the example data
# (North Sea cod) in boot/data/sam_config_example. FALSE uses the stock's own
# configuration in boot/data/sam_config. Use the same value as run_example in
# data_SAM.R.
run_example <- TRUE
config_folder <- if (run_example) "sam_config_example" else "sam_config"

# SAM data, from data_SAM.R
data <- readRDS("data/data.stock.rds")


## Model setup:
# Model configuration and starting values of the parameters
conf <- loadConf(data, taf.data.path(config_folder, "model.cfg"), patch = TRUE)
par <- defpar(data, conf)

## Model Fit
# Fit the model
fit <- sam.fit(data, conf, par)

## Model check
# Stop when the model has not converged (0 means converged); all later
# results would be built on an invalid fit
print(fit$opt$message)
if (fit$opt$convergence != 0) stop("SAM did not converge")

saveRDS(fit, "model/assessment/fit.rds")


# ====================================================================
# Diagnostics
# ====================================================================

# Settings
# Jitter: number of refits, and the SD of the random change of the starting
# values
jitter_runs <- 10
jitter_sd <- 0.25
# Retrospective analysis: number of peels, and the fleets that keep all
# their data in every peel (e.g. a survey in the assessment year)
retro_peels <- 5
retro_keep_fleets <- c()

# Model stability (jitter): refit the model from starting values changed
# at random. The starting values are random: the seed makes the run
# reproducible
set.seed(1)
jitter <- jit(fit, nojit = jitter_runs, sd = jitter_sd)
saveRDS(jitter, "model/assessment/jitter.rds")

# One-observation-ahead residuals of the observations
res <- residuals(fit)
saveRDS(res, "model/assessment/residuals.rds")

# Process residuals: residuals of the processes for N and F
pres <- procres(fit)
saveRDS(pres, "model/assessment/procres.rds")

# Retrospective analysis: each peel refits the model to the data of an
# earlier assessment, one to retro_peels years ago. The first year removed,
# one row per peel and one column per fleet. For a fleet in
# retro_keep_fleets it is the year after the data, so nothing is removed
fleet_names <- attr(data, "fleetNames")
fleet_last_year <- tapply(data$aux[, "year"], data$aux[, "fleet"], max)
retro_years <- sapply(seq_along(fleet_names), function(f) {
  if (fleet_names[f] %in% retro_keep_fleets) {
    rep(max(data$years) + 1, retro_peels)
  } else {
    fleet_last_year[f] - 0:(retro_peels - 1)
  }
})
dimnames(retro_years) <- list(paste("peel", 1:retro_peels), fleet_names)
print(retro_years)

retro_fit <- retro(fit, year = retro_years)
saveRDS(retro_fit, "model/assessment/retro_fit.rds")

# Leave-one-out: refit the model with one survey fleet left out at a time
leaveoneout <- leaveout(fit)
saveRDS(leaveoneout, "model/assessment/leaveoneout.rds")
