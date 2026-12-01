## Tables comparing this year's and last year's assessment and forecast

## Before: model/assessment/fit.Rda, model/forecast/forecast.Rda,
##         boot/data/previous_assessment/WGWIDE2025.Rda, forecast_2025.Rda
## After: output/change_in_advice/change_in_advice.RData

library(TAF)
library(stockassessment)

source("utilities_get_advice_change_tables_SAM.R")

mkdir("output/change_in_advice")

#==================================================================
# load assessments and forecasts
#==================================================================

# this year's assessment and forecast (management strategy, the basis of the
# advice)
load("model/assessment/fit.Rda")
load("model/forecast/forecast.Rda")
fit_new <- fit
fc_new <- tt_stochastic

# last year's assessment and forecast
load(taf.data.path("previous_assessment", "WGWIDE2025.Rda"))
load(taf.data.path("previous_assessment", "forecast_2025.Rda"))
fit_old <- fit
fc_old <- tt_stochastic

# this year's assessment/intermediate year: the year after the last catch data
# (the surveys run into this year)
ay <- max(as.integer(rownames(catchtable(fit_new)))) + 1

#==================================================================
# Get change in advice tables
#==================================================================

# Averages over the last three data years, as in model_forecast_SAM.R
res_new <- get_advice_change_tables_SAM(WG = paste("WGWIDE", ay), fit = fit_new,
                                        fc = fc_new, data.yr = ay - 1,
                                        assess.yr = ay, advice.yr = ay + 1,
                                        Ry = fit_new$data$years,
                                        By = (ay - 3):(ay - 1))

res_old <- get_advice_change_tables_SAM(WG = paste("WGWIDE", ay - 1), fit = fit_old,
                                        fc = fc_old, data.yr = ay - 2,
                                        assess.yr = ay - 1, advice.yr = ay,
                                        Ry = fit_old$data$years,
                                        By = (ay - 4):(ay - 2))

save(res_new, res_old, ay,
     file = "output/change_in_advice/change_in_advice.RData")
