# ====================================================================
# Assessment output
#
# Tables and figures of the input data and the SAM fit. The file names
# start with data_ or model_. The figures and tables of the diagnostics are
# made in output_diagnostic_std.R and output_diagnostic_ext.R
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data/*.csv (data_SAM.R), fit.rds (model/assessment)
# After:  data_*.png, model_*.csv, model_*.png (output/assessment)

library(TAF)
library(stockassessment)

# Functions: save_png(), plot_by_age(), plot_catch_bubbles(),
# plot_internal_consistency(), plot_at_age()
source("utilities.R")

mkdir("output/assessment")

# SAM fit, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")


# ====================================================================
# Data
# ====================================================================

# Years with data for each fleet
save_png(dataplot(fit), "data_overview")

# Each data source by age over the years, from the tables of data_SAM.R
save_png(plot_by_age("catage.csv", "Catch numbers"), "data_catch_numbers")
save_png(plot_catch_bubbles("catage.csv"), "data_catch_numbers_bubbles")
save_png(plot_by_age("wcatch.csv", "Catch mean weight"), "data_catch_weight")
save_png(plot_by_age("wstock.csv", "Stock mean weight"), "data_stock_weight")
save_png(plot_by_age("landfrac.csv", "Landings fraction"), "data_landings_fraction")
save_png(plot_by_age("maturity.csv", "Proportion mature"), "data_maturity")
save_png(plot_by_age("natmort.csv", "Natural mortality"), "data_natural_mortality")
save_png(plot_by_age("wlandings.csv", "Landings mean weight"), "data_landings_weight")
save_png(plot_by_age("wdiscards.csv", "Discards mean weight"), "data_discards_weight")
save_png(plot_by_age("propf.csv", "Proportion of F before spawning"), "data_prop_f")
save_png(plot_by_age("propm.csv", "Proportion of M before spawning"), "data_prop_m")

# Each survey by age over the years, and its internal consistency (when it
# has more than one age)
for (file in dir("data", pattern = "^survey_.*\\.csv$")) {
  survey <- sub("^survey_(.*)\\.csv$", "\\1", file)
  save_png(plot_by_age(file, "Index", paste("Survey", survey)),
           paste0("data_survey_", survey))
  if (ncol(read.taf(file.path("data", file))) > 2) {
    save_png(plot_internal_consistency(file, paste("Survey", survey)),
             paste0("data_survey_consistency_", survey), width = 8, height = 8)
  }
}


# ====================================================================
# Model: tables
# ====================================================================

# Summary: recruitment, SSB, Fbar and catch by year, with confidence
# intervals. The catch is NA in a year with surveys but no catch data (e.g.
# a survey in the assessment year)
rec <- rectable(fit)
ssb <- ssbtable(fit)
fbar <- fbartable(fit)
catch <- catchtable(fit)
model_summary <- data.frame(Year = as.numeric(rownames(rec)), rec, ssb, fbar,
                            check.names = FALSE)
names(model_summary)[-1] <- c(colnames(summary(fit))[1], "R Low", "R High",
                              "SSB", "SSB Low", "SSB High",
                              colnames(summary(fit))[7], "Fbar Low", "Fbar High")
catch <- data.frame(Year = as.numeric(rownames(catch)), catch)
names(catch) <- c("Year", "Catch", "Catch Low", "Catch High")
model_summary <- merge(model_summary, catch, by = "Year", all.x = TRUE)

# Numbers and fishing mortality at age
model_natage <- data.frame(Year = rownames(ntable(fit)), ntable(fit),
                           check.names = FALSE)
model_fatage <- data.frame(Year = rownames(faytable(fit)), faytable(fit),
                           check.names = FALSE)

# Model parameters, and log-likelihood, number of parameters and AIC
partab <- partable(fit)
model_parameters <- data.frame(Parameter = rownames(partab), partab,
                               check.names = FALSE)
model_likelihood <- as.data.frame(modeltable(fit))

write.taf(c("model_summary", "model_natage", "model_fatage",
            "model_parameters", "model_likelihood"),
          dir = "output/assessment")


# ====================================================================
# Model: figures
# ====================================================================

# Stock summary
save_png(ssbplot(fit), "model_ssb")
save_png(fbarplot(fit), "model_fbar")
save_png(recplot(fit), "model_recruitment")
save_png(catchplot(fit), "model_catch")
save_png(tsbplot(fit), "model_tsb")

# Fishing mortality: F at age over the years (partial F)
save_png(plot_at_age(data.frame(Year = as.numeric(rownames(faytable(fit))),
                                faytable(fit), check.names = FALSE),
                     "F at age"), "model_partial_f")
