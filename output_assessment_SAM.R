# ====================================================================
# Assessment output
#
# Tables and figures of the input data, the SAM fit with its diagnostics,
# and the forecast. The file names start with data_, model_ or forecast_
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data/*.csv (data_SAM.R),
#         fit.rds, retro_fit.rds, leaveoneout.rds, residuals.rds,
#         procres.rds (model/assessment),
#         forecast.RData, forecast_F_range.RData (model/forecast),
#         advice_config/ or advice_config_example/ (boot/data):
#         reference_points.csv, tac.csv
# After:  data_*.png, model_*.csv, model_*.png (output/assessment);
#         forecast_*.csv, forecast_*.png (output/forecast)

library(TAF)
library(stockassessment)

mkdir("output/assessment")
mkdir("output/forecast")

# Input folder, as in model_forecast_SAM.R
run_example <- TRUE
input_folder <- if (run_example) "advice_config_example" else "advice_config"

# Save a figure as png: the plot is drawn after the file is opened
save_png <- function(plot, name, dir = "output/assessment", width = 8,
                     height = 6) {
  png(file.path(dir, paste0(name, ".png")), width = width, height = height,
      units = "in", res = 150)
  on.exit(dev.off())
  plot
}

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
plot_by_age <- function(file, ylab, main = ylab) {
  x <- read.taf(file.path("data", file))
  matplot(x$Year, x[-1], type = "l", lty = 1, col = seq_along(x[-1]),
          xlab = "Year", ylab = ylab, main = main)
  legend("topright", legend = names(x)[-1], col = seq_along(x[-1]), lty = 1,
         title = "Age", bty = "n", cex = 0.7)
}
save_png(plot_by_age("catage.csv", "Catch numbers"), "data_catch_numbers")
save_png(plot_by_age("wcatch.csv", "Catch mean weight"), "data_catch_weight")
save_png(plot_by_age("wstock.csv", "Stock mean weight"), "data_stock_weight")
save_png(plot_by_age("landfrac.csv", "Landings fraction"), "data_landings_fraction")
save_png(plot_by_age("maturity.csv", "Proportion mature"), "data_maturity")
save_png(plot_by_age("natmort.csv", "Natural mortality"), "data_natural_mortality")
for (file in dir("data", pattern = "^survey_.*\\.csv$")) {
  survey <- sub("^survey_(.*)\\.csv$", "\\1", file)
  save_png(plot_by_age(file, "Index", paste("Survey", survey)),
           paste0("data_survey_", survey))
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

# Fit to the observations, one figure per fleet
for (f in seq_along(attr(fit$data, "fleetNames"))) {
  name <- gsub("[^a-z0-9]+", "_", tolower(trimws(attr(fit$data, "fleetNames")[f])))
  save_png(fitplot(fit, fleets = f), paste0("model_fit_", name))
}

# Parameter estimates and survey catchability
save_png(parplot(fit), "model_parameters")
save_png(qtableplot(qtable(fit)), "model_catchability")


# ====================================================================
# Model: diagnostics
# ====================================================================

# One-observation-ahead residuals and process residuals
save_png(plot(res), "model_residuals")
save_png(plot(pres), "model_process_residuals")

# Retrospective analysis and leave-one-out runs
save_png(plot(retro_fit), "model_retro", height = 9)
save_png(plot(leaveoneout), "model_leaveout", height = 9)


# ====================================================================
# Forecast
# ====================================================================

# Forecast scenarios and F range, from model_forecast_SAM.R, Blim and the
# TACs
load("model/forecast/forecast.RData")
load("model/forecast/forecast_F_range.RData")
Blim <- read.taf(taf.data.path(input_folder, "reference_points.csv"))$Blim
tac <- read.taf(taf.data.path(input_folder, "tac.csv"))

# Years of the forecast: last catch year, intermediate year, advice year and
# the year after
years <- sapply(ls.forecast[[1]], function(x) x$year)
int.yr <- as.character(years[2])
advice.yr <- as.character(years[3])
advice.yrp1 <- as.character(years[4])
TAC <- tac$TAC[tac$Year == int.yr]

# One table per scenario: median and confidence interval of F, recruitment,
# SSB, catch, landings and discards by year. The file name comes from the
# scenario name, with characters other than letters and numbers replaced by
# "_" (e.g. "F=0" -> forecast_F_0.csv)
for (scenario in names(ls.forecast)) {
  tab <- xtab2taf(attr(ls.forecast[[scenario]], "tab"))
  file <- paste0("forecast_", gsub("[^A-Za-z0-9]+", "_", scenario), ".csv")
  write.taf(tab, file, dir = "output/forecast")
}

# Probability that SSB is below Blim at the start of the intermediate year,
# the advice year and the year after, from the simulations
forecast_ssb_blim_prob <- do.call(rbind, lapply(names(ls.forecast), function(scenario) {
  sims <- ls.forecast[[scenario]][-1]
  data.frame(scenario = scenario,
             year = sapply(sims, function(x) x$year),
             prob = sapply(sims, function(x) mean(x$ssb < Blim)))
}))

# Catch options table, as in the advice: catch, landings, discards and F in
# the advice year, SSB the year after, the change in SSB and the change from
# the TAC of the intermediate year, and the probability of SSB below Blim
forecast_catch_options <- do.call(rbind, lapply(names(ls.forecast), function(scenario) {
  tab <- attr(ls.forecast[[scenario]], "tab")
  prob <- forecast_ssb_blim_prob$prob[forecast_ssb_blim_prob$scenario == scenario &
                                      forecast_ssb_blim_prob$year == advice.yrp1]
  data.frame(scenario = scenario,
             catch = tab[advice.yr, "catch:median"],
             landings = tab[advice.yr, "Land:median"],
             discards = tab[advice.yr, "Discard:median"],
             fbar = tab[advice.yr, "fbar:median"],
             ssb = tab[advice.yrp1, "ssb:median"],
             ssb_change_pct = 100 * (tab[advice.yrp1, "ssb:median"] /
                                     tab[advice.yr, "ssb:median"] - 1),
             tac_change_pct = 100 * (tab[advice.yr, "catch:median"] / TAC - 1),
             prob_ssb_below_blim = prob)
}))
names(forecast_catch_options)[2:6] <- paste0(names(forecast_catch_options)[2:6], "_",
                                             c(rep(advice.yr, 4), advice.yrp1))

# F range: catch, SSB and so on in the advice year for each F value
forecast_F_range <- do.call(rbind, lapply(ls.forecast_F_range, function(f) {
  tab <- attr(f, "tab")
  data.frame(scenario = attr(f, "label"), year = advice.yr,
             tab[advice.yr, , drop = FALSE], check.names = FALSE)
}))

write.taf(c("forecast_catch_options", "forecast_ssb_blim_prob",
            "forecast_F_range"), dir = "output/forecast", quote = TRUE)

# Figures: the first scenario (the basis of the advice) over the years, and
# the catch in the advice year and SSB the year after against F
save_png(plot(ls.forecast[[1]]), paste0("forecast_", gsub("[^A-Za-z0-9]+", "_",
                                        names(ls.forecast)[1])),
         dir = "output/forecast", height = 9)
ssb_next <- sapply(ls.forecast_F_range, function(f) attr(f, "tab")[advice.yrp1, "ssb:median"])
save_png({
  par(mfrow = c(1, 2))
  plot(forecast_F_range$`fbar:median`, forecast_F_range$`catch:median`,
       type = "l", xlab = paste("F", advice.yr), ylab = paste("Catch", advice.yr))
  plot(forecast_F_range$`fbar:median`, ssb_next, type = "l",
       xlab = paste("F", advice.yr), ylab = paste("SSB", advice.yrp1))
  abline(h = Blim, lty = 2)
}, "forecast_F_range", dir = "output/forecast", width = 10, height = 5)
