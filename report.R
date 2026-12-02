# Prepare plots and tables for the report, and the presentation

# Before: model/assessment, model/forecast, output/assessment, output/sag,
#         output/asd, data/data_qc.csv
# After:  report/assessment, report/forecast, report/change_in_advice:
#         tables (csv) and figures (png); report/tests/tests.csv;
#         report/presentation/report_presentation.html

library(TAF)

mkdir("report")

# Tables and figures for the report
source("report_assessment_SAM.R")
source("report_forecast_SAM.R")
source("report_change_in_advice_SAM.R")

# Tests of the data, the model, the forecast and the output, shown on the
# second slide of the presentation
source("report_tests_SAM.R")

# Presentation of the figures and tables, rendered with Quarto
# (https://quarto.org). Set to FALSE if Quarto is not installed
render_presentation <- TRUE
if (render_presentation) {
  mkdir("report/presentation")
  quarto::quarto_render("report_presentation.qmd")
  file.copy("report_presentation.html", "report/presentation", overwrite = TRUE)
  unlink("report_presentation.html")
}
