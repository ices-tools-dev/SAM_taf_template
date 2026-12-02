# Prepare plots and tables for the report, and the presentation

# Before: model/assessment, model/forecast, output/assessment, output/sag,
#         output/asd, data/data_qc.csv
# After:  report/assessment, report/forecast, report/change_in_advice:
#         tables (csv) and figures (png); report/tests/tests.csv;
#         report/tests/github_comparison.csv;
#         report/presentation/report_presentation_example.pptx

library(TAF)

mkdir("report")

# Tables and figures for the report
source("report_assessment_SAM.R")
source("report_forecast_SAM.R")
source("report_change_in_advice_SAM.R")

# Compare the files of this run with the last run published on GitHub
# (the taf-docker-results branch written by the ICES workflow)
source("report_compare_github.R")

# Tests of the data, the model, the upload files and the comparison with
# GitHub, shown on the second slide of the presentation
source("report_tests_SAM.R")

# Example presentation of the figures and tables (PowerPoint). Change the
# slides in report_presentation_example.R for the stock
source("report_presentation_example.R")
