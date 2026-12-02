# Extract results of interest, write TAF output tables

# Before: model/assessment, model/forecast, advice_config/ or
#         advice_config_example/, previous_assessment/ or
#         previous_assessment_example/ (boot/data)
# After:  output/assessment: data_, model_, forecast_ and change_ tables
#         (csv) and figures (png); output/FLStock: FLStock objects;
#         output/sag: SAG upload file; output/asd: ASD upload file;
#         output/qc: DATSU checks of the upload files

library(TAF)

mkdir("output")

# Tables and figures of the data, the SAM fit with its diagnostics, the
# forecast and the change from last year's assessment and advice
source("output_assessment_SAM.R")
source("output_forecast_SAM.R")
source("output_change_in_advice_SAM.R")

# FLStock objects of the fit and the input data
source("output_FLStock_SAM.R")

# Upload files for SAG (summary) and ASD (catch scenarios)
source("output_SAG_SAM.R")
source("output_ASD_SAM.R")

# DATSU checks of the upload files
source("output_qc.R")
