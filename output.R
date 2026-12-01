## Extract results of interest, write TAF output tables

## Before: model/assessment, model/forecast
## After:  output/assessment: diagnostic tables and plots,
##         output/forecast: forecast tables

library(TAF)

mkdir("output")

source("output_assessment_SAM.R")
source("output_forecast_SAM.R")
