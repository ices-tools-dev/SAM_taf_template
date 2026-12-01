## Run analysis, write model results

## Before: data/dat.Rda
## After:  model/assessment/fit.Rda, diag.Rda,
##         model/forecast/forecast*.Rda, forecast_settings.Rda

library(TAF)

mkdir("model")

source("model_assessment_SAM.R")
source("model_forecast_SAM.R")
