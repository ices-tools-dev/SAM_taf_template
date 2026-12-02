# ====================================================================
# Assessment output
#
# Tables and figures of the input data and the SAM fit with its
# diagnostics. The file names start with data_ or model_
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data/*.csv (data_SAM.R),
#         fit.rds, retro_fit.rds, leaveoneout.rds, residuals.rds,
#         procres.rds (model/assessment)
# After:  data_*.png, model_*.csv, model_*.png (output/assessment)

library(TAF)
library(stockassessment)

# Functions: save_png(), plot_by_age(), plot_catch_bubbles(),
# plot_internal_consistency(), plot_at_age(), plot_sd_log(),
# plot_rec_per_ssb(), plot_selectivity(), plot_sam_parameters()
source("utilities.R")

mkdir("output/assessment")

# SAM fit and diagnostics, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")
retro_fit <- readRDS("model/assessment/retro_fit.rds")
leaveoneout <- readRDS("model/assessment/leaveoneout.rds")
res <- readRDS("model/assessment/residuals.rds")
pres <- readRDS("model/assessment/procres.rds")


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

# Survey catchability at age, and its standard deviation
qtab <- qtable(fit)
model_catchability <- data.frame(Fleet = trimws(rownames(qtab)),
                                 unclass(qtab)[, ], check.names = FALSE)
model_catchability_sd <- data.frame(Fleet = trimws(rownames(attr(qtab, "sd"))),
                                    attr(qtab, "sd"), check.names = FALSE)

# Mohn's rho of the retrospective analysis, lag 0 and lag 1
model_mohns_rho <- data.frame(lag = c(0, 1),
                              rbind(mohn(retro_fit, lag = 0),
                                    mohn(retro_fit, lag = 1)),
                              check.names = FALSE)

write.taf(c("model_summary", "model_natage", "model_fatage",
            "model_parameters", "model_likelihood", "model_catchability",
            "model_catchability_sd", "model_mohns_rho"),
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
save_png(srplot(fit), "model_stock_recruitment")

# Uncertainty of the estimates: SD of log recruitment, log SSB and log Fbar
save_png(plot_sd_log(fit, "logR", "SD of log(recruitment)"), "model_sd_log_recruitment")
save_png(plot_sd_log(fit, "logssb", "SD of log(SSB)"), "model_sd_log_ssb")
save_png(plot_sd_log(fit, "logfbar", "SD of log(Fbar)"), "model_sd_log_fbar")

# Recruits per spawner
save_png(plot_rec_per_ssb(fit), "model_recruits_per_ssb")

# Fishing mortality: F at age over the years (partial F), and the
# selectivity (F/Fbar at age) by year
save_png(plot_at_age(data.frame(Year = as.numeric(rownames(faytable(fit))),
                                faytable(fit), check.names = FALSE),
                     "F at age"), "model_partial_f")
save_png(plot_selectivity(fit), "model_selectivity", height = 8)

# Fit to the observations, one figure per fleet
for (f in seq_along(attr(fit$data, "fleetNames"))) {
  name <- gsub("[^a-z0-9]+", "_", tolower(trimws(attr(fit$data, "fleetNames")[f])))
  save_png(fitplot(fit, fleets = f), paste0("model_fit_", name))
}

# Parameter estimates with confidence intervals, by type (catchability,
# observation and process SD), labelled with the fleet and ages from the
# configuration
save_png(plot_sam_parameters(fit), "model_parameters", width = 10)


# ====================================================================
# Model: diagnostics
# ====================================================================

# One-observation-ahead residuals and process residuals
save_png(plot(res), "model_residuals")
save_png(plot(pres), "model_process_residuals")

# Correlation between the ages of each fleet: as estimated by the model
# (observation correlation), and from the one-observation-ahead residuals
# (empirical correlation). They should be alike if the correlation
# structure of the configuration fits the data
save_png(corplot(fit), "model_observation_correlation")
save_png(corplot(res), "model_residual_correlation")

# Retrospective analysis and leave-one-out runs
save_png(plot(retro_fit), "model_retro", height = 9)
save_png(plot(leaveoneout), "model_leaveout", height = 9)

# Parameters of the retrospective peels and the fit, labelled with the last
# data year of each run: the parameters should be stable when years are
# removed
peels <- c(unclass(retro_fit), list(fit))
names(peels) <- paste("data to", sapply(peels, function(x) max(x$data$years)))
save_png(plot_sam_parameters(peels), "model_parameters_retro", width = 11)
