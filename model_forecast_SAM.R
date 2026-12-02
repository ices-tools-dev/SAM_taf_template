# ====================================================================
# Run the SAM short-term forecast
#
# Intermediate year and catch scenarios for the advice year
#
# EXAMPLE: this script is an example of a forecast, set up for the example
# data (North Sea cod, run_example <- TRUE). The forecast is specific to
# each stock, so all of it must be checked and changed for the stock: the
# settings, the intermediate year assumption, the advice rule and the catch
# scenarios.
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: model/assessment/fit.rds,
#         advice_config/ or advice_config_example/ (boot/data):
#         reference_points.csv, tac.csv, forecast_settings.csv
# After:  forecast.RData, forecast_F_range.RData (model/forecast)

# The forecast follows the ICES MSY approach. The years are counted from the
# last year of catch data:
# - intermediate year: the year after the last catch year. F is the status
#   quo F (Fsq), or the F that gives the TAC if the catch at Fsq is higher
#   than the TAC
# - advice year: the year after the intermediate year. One forecast per catch
#   scenario (MSY approach, F = 0, Fpa, Flim, SSB targets, ...)
# The settings are read from forecast_settings.csv. Change them there, and
# the catch scenarios below, for the stock; see help(forecast) for the
# forecast options.

library(TAF)
library(stockassessment)

mkdir("model/forecast")

# Input folder. TRUE uses the reference points and TACs for the example data
# (North Sea cod) in boot/data/advice_config_example. FALSE uses the stock's
# own in boot/data/advice_config. Use the same value as run_example in
# data_SAM.R and model_assessment_SAM.R.
run_example <- TRUE
input_folder <- if (run_example) "advice_config_example" else "advice_config"

if (run_example) {

  # EXAMPLE forecast for the example data (North Sea cod). Runs only with
  # run_example <- TRUE

  # Settings, from forecast_settings.csv:
  # - nosim: simulations per forecast (few for a test run, 1000+ for advice)
  # - ave_years: years averaged for weights, maturity, M and selectivity
  # - rec_years: years that recruitment is resampled from
  # - F_min, F_max, F_step: F values in the advice year for the F range
  # - seed: the same random numbers in each forecast
  settings <- read.taf(taf.data.path(input_folder, "forecast_settings.csv"))
  nosim <- settings$nosim
  ave_years <- settings$ave_years
  rec_years <- settings$rec_years
  F_range <- seq(settings$F_min, settings$F_max, settings$F_step)
  seed <- settings$seed

  # SAM fit, from model_assessment_SAM.R
  fit <- readRDS("model/assessment/fit.rds")

  # Reference points (Fmsy, Fmsy_lw, Fmsy_up, Fpa, Flim, Blim, Bpa,
  # MSYBtrigger) and TACs by year
  refpts <- read.taf(taf.data.path(input_folder, "reference_points.csv"))
  tac <- read.taf(taf.data.path(input_folder, "tac.csv"))

  # Years
  catch_fleets <- which(fit$data$fleetTypes == 0)
  last_catch_year <- max(fit$data$aux[fit$data$aux[, "fleet"] %in% catch_fleets, "year"])
  base.yr <- as.character(last_catch_year)
  int.yr <- as.character(last_catch_year + 1)
  advice.yr <- as.character(last_catch_year + 2)
  advice.yrp1 <- as.character(last_catch_year + 3)

  # Forecast arguments, one value per year from the last catch year to the
  # year after the advice year (NA means not set)
  NA_vec <- setNames(rep(NA, 4), c(base.yr, int.yr, advice.yr, advice.yrp1))
  forecast_args <- list(
    fit = fit,
    fscale = NA_vec,
    fval = NA_vec,
    catchval.exact = NA_vec,
    nextssb = NA_vec,
    nosim = nosim,
    year.base = last_catch_year,
    ave.years = last_catch_year - (ave_years - 1):0,
    rec.years = last_catch_year - (rec_years - 1):0,
    label = NULL,
    splitLD = TRUE,
    useSWmodel = (fit$conf$stockWeightModel >= 1),
    useCWmodel = (fit$conf$catchWeightModel >= 1),
    useMOmodel = (fit$conf$matureModel >= 1),
    useNMmodel = (fit$conf$mortalityModel >= 1),
    savesim = TRUE
  )

  # Run the forecast with the same random numbers each time
  do_forecast <- function(args) {
    set.seed(seed)
    do.call(forecast, args)
  }

  # Intermediate year

  # Status quo F: the F of the last catch year if F has gone steadily up or
  # down over the last three years, otherwise the mean of the three years
  F_last3 <- fbartable(fit)[as.character(last_catch_year - 2:0), "Estimate"]
  Fsq <- if (all(diff(F_last3) < 0) || all(diff(F_last3) > 0)) F_last3[3] else mean(F_last3)

  # F in the last catch year as estimated, then Fsq
  forecast_args$fscale[base.yr] <- 1
  forecast_args$fval[c(int.yr, advice.yr, advice.yrp1)] <- Fsq

  # Use the TAC in the intermediate year when the catch at Fsq is higher
  TAC <- tac$TAC[tac$Year == int.yr]
  if (length(TAC) == 0) stop("no TAC for the intermediate year ", int.yr, " in tac.csv")
  catch_Fsq <- attr(do_forecast(forecast_args), "shorttab")["catch", int.yr]
  if (catch_Fsq > TAC) {
    forecast_args$fval[int.yr] <- NA
    forecast_args$catchval.exact[int.yr] <- TAC
  }
  forecast_baseline <- forecast_args

  # SSB at the start of the advice year and F in the intermediate year
  baseline <- attr(do_forecast(forecast_baseline), "shorttab")
  ssb_advice_yr <- baseline["ssb", advice.yr]
  F_int_yr <- baseline["fbar", int.yr]

  # Advice year

  # One catch scenario in the advice year: an F (fval), a scaling of F
  # (fscale), or the SSB at the start of the next year (nextssb)
  run_scenario <- function(label, fval = NA, fscale = NA, nextssb = NA,
                           savesim = TRUE) {
    args <- forecast_baseline
    args$fval[advice.yr] <- fval
    args$fscale[advice.yr] <- fscale
    args$nextssb[advice.yr] <- nextssb
    args$label <- label
    args$savesim <- savesim
    do_forecast(args)
  }

  # ICES advice rule: F is reduced in proportion to SSB below MSY Btrigger
  hcr <- function(F) F * min(1, ssb_advice_yr / refpts$MSYBtrigger)

  # Catch scenarios; add or remove scenarios for the stock
  ls.forecast <- list()
  ls.forecast[["MSY_approach"]] <- run_scenario("MSY_approach", fval = hcr(refpts$Fmsy))
  ls.forecast[["Fmsy"]] <- run_scenario("Fmsy", fval = refpts$Fmsy)
  if (!is.na(refpts$Fmsy_lw)) {
    ls.forecast[["MSY_approach_lw"]] <- run_scenario("MSY_approach_lw", fval = hcr(refpts$Fmsy_lw))
    ls.forecast[["Fmsy_lower"]] <- run_scenario("Fmsy_lower", fval = refpts$Fmsy_lw)
  }
  if (!is.na(refpts$Fmsy_up)) {
    ls.forecast[["Fmsy_upper"]] <- run_scenario("Fmsy_upper", fval = refpts$Fmsy_up)
  }
  ls.forecast[["F=0"]] <- run_scenario("F=0", fscale = 0)
  ls.forecast[["Fpa"]] <- run_scenario("Fpa", fval = refpts$Fpa)
  ls.forecast[["Flim"]] <- run_scenario("Flim", fval = refpts$Flim)
  ls.forecast[["F=Fint"]] <- run_scenario("F=Fint", fval = F_int_yr)

  # SSB targets in the year after the advice year; only when they can be
  # reached, i.e. below the SSB at F = 0
  # (with a label, the rows of shorttab are named "<label>:ssb" and so on)
  tab_F0 <- attr(ls.forecast[["F=0"]], "shorttab")
  ssb_F0 <- tab_F0[grepl("(^|:)ssb$", rownames(tab_F0)), advice.yrp1]
  for (rp in c("Blim", "Bpa", "MSYBtrigger")) {
    if (!is.na(refpts[[rp]]) && refpts[[rp]] < ssb_F0) {
      label <- paste0("SSBintplus2=", rp)
      ls.forecast[[label]] <- run_scenario(label, nextssb = refpts[[rp]])
    }
  }

  save(ls.forecast, file = "model/forecast/forecast.RData")

  # F range: one forecast per F value in the advice year, e.g. for plots of
  # catch and SSB against F
  ls.forecast_F_range <- lapply(F_range, function(F) {
    run_scenario(paste0("F=", F), fval = F, savesim = FALSE)
  })
  save(ls.forecast_F_range, file = "model/forecast/forecast_F_range.RData")

} else {

  # The stock's own forecast: write it here, using the example above as a
  # starting point. Read the reference points and TACs from
  # taf.data.path(input_folder, ...) and save the results in model/forecast
  stop("no forecast for the stock: write it in model_forecast_SAM.R",
       call. = FALSE)

}
