## Prepare plots and tables for report

## Before: model/assessment, model/forecast, output/forecast, data
## After:  report/assessment, report/forecast: plots (png) and tables

library(TAF)

mkdir("report")

source("report_assessment_SAM.R")
source("report_forecast_SAM.R")
