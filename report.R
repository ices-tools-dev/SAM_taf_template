# ====================================================================
# Prepare plots and tables for the report, and the presentation
# ====================================================================

# Before: model/assessment, model/forecast, output/assessment,
#         output/diagnostic_std, output/diagnostic_ext, output/qc
# After:  report/assessment, report/forecast, report/change_in_advice:
#         tables (csv) and figures (png); report/tests/tests.csv;
#         report/presentation/report_presentation_example.pptx

library(TAF)

mkdir("report")

# Main report scripts: tables and figures for the report
source("report_assessment_SAM.R")
source("report_forecast_SAM.R")
source("report_change_in_advice_SAM.R")

# Tests of the model and the upload files, shown on the second
# slide of the presentation
source("report_tests_SAM.R")

# Example presentation of the figures and tables (PowerPoint). Change the
# slides in report_presentation_example.R for the stock
source("report_presentation_example.R")
