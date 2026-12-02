# ====================================================================
# Extra diagnostics
#
# Figures of diagnostics that are not needed for every assessment, but may
# be useful for the stock. Add, remove or change them as needed; a
# diagnostic that needs new model runs is run in model_assessment_SAM.R.
# The standard diagnostics are in output_diagnostic_std.R
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: fit.rds, leaveoneout.rds (model/assessment)
# After:  figures (png) (output/diagnostic_ext)

library(TAF)
library(stockassessment)

# Functions: save_png(), plot_rec_per_ssb()
source("utilities.R")

dir <- "output/diagnostic_ext"
mkdir(dir)

# SAM fit and leave-one-out runs, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")
leaveoneout <- readRDS("model/assessment/leaveoneout.rds")


# Leave-one-out: the model refitted with one survey fleet left out at a
# time, to see how much each survey drives the assessment
save_png(plot(leaveoneout), "leaveout", dir = dir, height = 9)

# Recruits per spawner: ln(R/SSB) by year
save_png(plot_rec_per_ssb(fit), "recruits_per_ssb", dir = dir)

# Other examples:
# - a fit without a fleet or some years: runwithout(fit, fleet = 2)
# - hindcast: predict each survey one year ahead from the retrospective
#   peels, and compare with the observations (MASE)
