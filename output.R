# ====================================================================
# Extract results of interest, write TAF output tables
# ====================================================================

# Before: model/assessment, model/forecast, advice_config/ or
#         advice_config_example/, previous_assessment/ or
#         previous_assessment_example/ (boot/data)
# After:  output/assessment: model_, forecast_ and change_ tables (csv)
#         and figures (png); output/diagnostic_std,
#         output/diagnostic_ext: diagnostics; output/FLStock: FLStock objects;
#         output/sag: SAG upload file; output/asd: ASD upload file;
#         output/qc: DATSU checks of the upload files

library(TAF)

mkdir("output")

# Main output script: tables of the SAM fit
source("output_assessment_SAM.R")

# Diagnostics: the standard diagnostics every assessment must have
# (convergence and model stability, plausibility, goodness of fit,
# retrospective pattern), and extra diagnostics for the stock
source("output_diagnostic_std.R")
source("output_diagnostic_ext.R")

# The forecast, and the change from last year's assessment and advice
source("output_forecast_SAM.R")
source("output_change_in_advice_SAM.R")

# FLStock objects of the fit and the input data
source("output_FLStock_SAM.R")

# Upload files for SAG (summary) and ASD (catch scenarios)
source("output_SAG_SAM.R")
source("output_ASD_SAM.R")

# DATSU checks of the upload files
source("output_qc.R")
