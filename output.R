## Extract results of interest, write TAF output tables

## Before: model/assessment, model/forecast
## After:  output/assessment: diagnostic tables and plots,
##         output/forecast: forecast tables,
##         output/FLStock: FLStock objects,
##         output/sag: SAG upload file, output/asd: ASD upload file,
##         output/qc: DATSU checks of the upload files,
##         output/change_in_advice: tables comparing with last year

library(TAF)

mkdir("output")

source("output_assessment_SAM.R")
source("output_forecast_SAM.R")
source("output_FLStock_SAM.R")
source("output_SAG_SAM.R")
source("output_ASD_SAM.R")
source("output_qc.R")
source("output_change_in_advice_SAM.R")
