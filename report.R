## Prepare plots and tables for report

## Before: model/assessment, model/forecast, output/forecast,
##         output/change_in_advice, data
## After:  report/assessment, report/forecast, report/change_in_advice:
##         plots (png) and tables

library(TAF)

mkdir("report")

source("report_assessment_SAM.R")
source("report_forecast_SAM.R")
source("report_change_in_advice_SAM.R")
