# ====================================================================
# Run the analysis, write model results
# ====================================================================

# Before: data/data.stock.rds (data), sam_config/ or sam_config_example/,
#         advice_config/ or advice_config_example/ (boot/data)
# After:  fit.rds, jitter.rds, residuals.rds, procres.rds, retro_fit.rds,
#         leaveoneout.rds (model/assessment); forecast.RData,
#         forecast_F_range.RData (model/forecast)

library(TAF)

mkdir("model")

# Main model script: fit SAM and run the diagnostics
source("model_assessment_SAM.R")

# Other model runs can be added as their own scripts, e.g. an alternative
# configuration or data set to compare with the assessment. Write their
# results to their own folder (e.g. model/assessment_alternative), so they
# do not overwrite the assessment
# source("model_assessment_SAM_alternative.R")

# Short-term forecast: intermediate year and catch scenarios
source("model_forecast_SAM.R")
