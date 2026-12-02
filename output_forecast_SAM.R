# ====================================================================
# Forecast output
#
# Tables and figures of the short-term forecast: one table per scenario,
# the catch options, the probability of SSB below Blim and the F range.
# The file names start with forecast_
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: forecast.RData, forecast_F_range.RData (model/forecast),
#         advice_config/ or advice_config_example/ (boot/data):
#         reference_points.csv, tac.csv
# After:  forecast_*.csv, forecast_*.png (output/assessment)

library(TAF)
library(stockassessment)

# Functions: save_png()
source("utilities.R")

mkdir("output/assessment")

# Input folder, as in model_forecast_SAM.R (run_example in config.R)
source("config.R")
input_folder <- if (run_example) "advice_config_example" else "advice_config"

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
  write.taf(tab, file, dir = "output/assessment")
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
            "forecast_F_range"), dir = "output/assessment", quote = TRUE)

# Figures: the first scenario (the basis of the advice) over the years, and
# the catch in the advice year and SSB the year after against F
save_png(plot(ls.forecast[[1]]), paste0("forecast_", gsub("[^A-Za-z0-9]+", "_",
                                        names(ls.forecast)[1])), height = 9)
ssb_next <- sapply(ls.forecast_F_range, function(f) attr(f, "tab")[advice.yrp1, "ssb:median"])
save_png({
  par(mfrow = c(1, 2))
  plot(forecast_F_range$`fbar:median`, forecast_F_range$`catch:median`,
       type = "l", xlab = paste("F", advice.yr), ylab = paste("Catch", advice.yr))
  plot(forecast_F_range$`fbar:median`, ssb_next, type = "l",
       xlab = paste("F", advice.yr), ylab = paste("SSB", advice.yrp1))
  abline(h = Blim, lty = 2)
}, "forecast_F_range", width = 10, height = 5)
