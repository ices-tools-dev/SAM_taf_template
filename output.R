# Extract results of interest, write TAF output tables

# Before: model/assessment, model/forecast, advice_config/ or
#         advice_config_example/ (boot/data)
# After:  output/assessment: data_ and model_ tables (csv) and figures
#         (png); output/forecast: forecast_ tables (csv) and figures (png);
#         output/FLStock: FLStock objects; output/sag: SAG upload
#         file; output/asd: ASD upload file

library(TAF)

mkdir("output")

# Tables and figures of the data, the SAM fit with its diagnostics, and
# the forecast
source("output_assessment_SAM.R")

# FLStock objects of the fit and the input data
source("output_FLStock_SAM.R")

# Upload files for SAG (summary) and ASD (catch scenarios)
source("output_SAG_SAM.R")
source("output_ASD_SAM.R")
