# ====================================================================
# Extra diagnostics
#
# Figures of the input data and the SAM fit that are not part of the
# standard diagnostics (output_diagnostic_std.R), but are useful to check
# the assessment. Add, remove or change them for the stock; a diagnostic
# that needs new model runs is run in model_assessment_SAM.R.
# The file names start with the group they belong to: data_ and model_
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data/*.csv (data_SAM.R), fit.rds, residuals.rds, leaveoneout.rds
#         (model/assessment); previous_assessment/ or
#         previous_assessment_example/ (boot/data): fit_old.rds
# After:  data_*.png, model_*.png (output/diagnostic_ext)

library(TAF)
library(stockassessment)

# Functions: save_png(), plot_by_age(), plot_catch_bubbles(),
# plot_internal_consistency(), plot_at_age(), plot_sd_log(),
# plot_rec_per_ssb(), obs_correlation(), res_correlation(),
# plot_correlation()
source("utilities.R")

dir <- "output/diagnostic_ext"
mkdir(dir)

# SAM fit, residuals and leave-one-out runs, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")
res <- readRDS("model/assessment/residuals.rds")
leaveoneout <- readRDS("model/assessment/leaveoneout.rds")

# Last year's assessment: the example in
# boot/data/previous_assessment_example, or the stock's own in
# boot/data/previous_assessment, set by run_example in config.R
source("config.R")
previous_folder <- if (run_example) "previous_assessment_example" else "previous_assessment"
fit_old <- readRDS(taf.data.path(previous_folder, "fit_old.rds"))
fits <- c(current = fit, previous = fit_old)


# ====================================================================
# Data
# ====================================================================

# Years with data for each fleet.
# Look for: gaps, fleets that start or end, and whether the catch and the
# surveys cover the same years. A survey in the assessment year shows as
# one year more than the catch
save_png(dataplot(fit), "data_overview", dir = dir)

# Catch numbers at age, one line per age.
# Look for: strong year classes, which show as peaks that move one age up
# each year, and sudden changes in all ages at once (often a change in
# sampling or reporting rather than in the stock)
save_png(plot_by_age("catage.csv", "Catch numbers"), "data_catch_numbers",
         dir = dir)

# Catch numbers at age as bubbles, with lines along the cohorts.
# Look for: large bubbles that follow a cohort line (a strong year class
# that is tracked through the ages), and bubbles that are out of line with
# their cohort (possible ageing or sampling errors)
save_png(plot_catch_bubbles("catage.csv"), "data_catch_numbers_bubbles",
         dir = dir)

# Mean weight at age in the catch, landings, discards and stock.
# Look for: trends (e.g. lower growth), single years that stand out
# (often few samples), and ages where the weights cross or are not in order
save_png(plot_by_age("wcatch.csv", "Catch mean weight"), "data_catch_weight",
         dir = dir)
save_png(plot_by_age("wlandings.csv", "Landings mean weight"),
         "data_landings_weight", dir = dir)
save_png(plot_by_age("wdiscards.csv", "Discards mean weight"),
         "data_discards_weight", dir = dir)
save_png(plot_by_age("wstock.csv", "Stock mean weight"), "data_stock_weight",
         dir = dir)

# Landings fraction at age (landings / catch).
# Look for: changes in discarding over time, e.g. after a change in
# regulations or minimum size. Values should be between 0 and 1
save_png(plot_by_age("landfrac.csv", "Landings fraction"),
         "data_landings_fraction", dir = dir)

# Biological parameters: maturity, natural mortality, and the proportions
# of F and M before spawning.
# Look for: whether they are constant or vary by year, and that changes
# are intended (a new maturity ogive or M estimate changes SSB and the
# reference points)
save_png(plot_by_age("maturity.csv", "Proportion mature"), "data_maturity",
         dir = dir)
save_png(plot_by_age("natmort.csv", "Natural mortality"),
         "data_natural_mortality", dir = dir)
save_png(plot_by_age("propf.csv", "Proportion of F before spawning"),
         "data_prop_f", dir = dir)
save_png(plot_by_age("propm.csv", "Proportion of M before spawning"),
         "data_prop_m", dir = dir)

# Each survey index by age over the years, and its internal consistency
# (when the survey has more than one age): the log index of each age
# against the other ages of the same cohort.
# Look for (index): year classes that can be followed through the ages, and
# years where all ages are high or low (year effects).
# Look for (consistency): positive, tight relations between neighbouring
# ages. A survey with weak or no relation between ages tracks the cohorts
# poorly, and gives little information on the year class strength
for (file in dir("data", pattern = "^survey_.*\\.csv$")) {
  survey <- sub("^survey_(.*)\\.csv$", "\\1", file)
  save_png(plot_by_age(file, "Index", paste("Survey", survey)),
           paste0("data_survey_", survey), dir = dir)
  if (ncol(read.taf(file.path("data", file))) > 2) {
    save_png(plot_internal_consistency(file, paste("Survey", survey)),
             paste0("data_survey_consistency_", survey), dir = dir,
             width = 8, height = 8)
  }
}


# ====================================================================
# Model
# ====================================================================

# Stock summary of this year's and last year's assessment: SSB, Fbar,
# recruitment, catch and total biomass, with the confidence interval of
# this year's.
# Look for: how much the estimates have changed from last year (revision),
# especially in the last years, and whether last year's estimates are
# within this year's confidence interval. Large revisions should be
# explained (new data, revised data, a change in the configuration)
save_png(ssbplot(fits), "model_ssb", dir = dir)
save_png(fbarplot(fits), "model_fbar", dir = dir)
save_png(recplot(fits), "model_recruitment", dir = dir)
save_png(catchplot(fits), "model_catch", dir = dir)
save_png(tsbplot(fits), "model_tsb", dir = dir)

# Uncertainty of the estimates: SD of log recruitment, log SSB and log Fbar
# by year (on the log scale, about the CV).
# Look for: a sharp increase in the last years, which means the recent
# estimates are poorly determined by the data
save_png(plot_sd_log(fit, "logR", "SD of log(recruitment)"),
         "model_sd_log_recruitment", dir = dir)
save_png(plot_sd_log(fit, "logssb", "SD of log(SSB)"), "model_sd_log_ssb",
         dir = dir)
save_png(plot_sd_log(fit, "logfbar", "SD of log(Fbar)"), "model_sd_log_fbar",
         dir = dir)

# Stock-recruitment: recruitment against SSB, labelled by year.
# Look for: lower recruitment at low SSB (impaired recruitment, relevant
# for Blim), and periods with different productivity
save_png(srplot(fit), "model_stock_recruitment", dir = dir)

# F at age over the years (partial F).
# Look for: which ages are fished hardest, and changes in the pattern over
# time (e.g. a change in the fishery or gear)
save_png(plot_at_age(data.frame(Year = as.numeric(rownames(faytable(fit))),
                                faytable(fit), check.names = FALSE),
                     "F at age"), "model_partial_f", dir = dir)

# Recruits per spawner: ln(R/SSB) by year.
# Look for: trends in recruitment success that are not explained by SSB,
# e.g. a change in productivity. Such a change can mean that the
# reference points no longer fit the stock
save_png(plot_rec_per_ssb(fit), "model_recruits_per_ssb", dir = dir)

# Correlation between the ages of each fleet: as estimated by the model
# (observation correlation), and from the one-observation-ahead residuals
# (empirical correlation), with the correlation written in each cell.
# Look for: whether they are alike. If the residuals are correlated where
# the model is not, consider another correlation structure of the
# observations (obsCorStruct in the configuration). corplot(fit) and
# corplot(res) show the same as ellipses
save_png(plot_correlation(obs_correlation(fit)),
         "model_observation_correlation", dir = dir, width = 8, height = 8)
save_png(plot_correlation(res_correlation(res)),
         "model_residual_correlation", dir = dir, width = 8, height = 8)

# Leave-one-out: the model refitted with one survey fleet left out at a
# time.
# Look for: how much each survey drives the assessment. A run that differs
# a lot from the others means the assessment depends strongly on that
# survey (or that the survey conflicts with the other data)
save_png(plot(leaveoneout), "model_leaveout", dir = dir, height = 9)

# Other examples:
# - a fit without a fleet or some years: runwithout(fit, fleet = 2)
# - hindcast: predict each survey one year ahead from the retrospective
#   peels, and compare with the observations (MASE)


# ====================================================================
# Forecast
# ====================================================================

# Not yet decided which forecast diagnostics belong here. The forecast
# tables and figures are made in output_forecast_SAM.R
