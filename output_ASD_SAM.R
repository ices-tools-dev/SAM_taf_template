## Write the ASD upload file (catch scenarios for the Advice and Scenarios
## Database)

## Before: output/forecast/out_table.Rda, model/assessment/fit.Rda,
##         boot/data/stock_info.csv
## After: output/asd/<stock>_asd_upload.xml

# The file is written, not uploaded. Check it, and edit the scenario labels and
# notes, before uploading it to https://asd.ices.dk

library(TAF)
library(icesASD)
library(stockassessment)

mkdir("output/asd")

stock_info <- read.taf(taf.data.path("stock_info.csv"))
info <- list(stockCode = stock_info$StockCode,
             AssessmentYear = stock_info$AssessmentYear,
             Purpose = stock_info$Purpose,
             contact = stock_info$ContactPerson)

# Catch scenarios from output_forecast_SAM.R: catches in tonnes, SSB in
# thousand tonnes, risk as a proportion
load("output/forecast/out_table.Rda")
load("model/assessment/fit.Rda")
# Last year with catch data (the surveys run one year further)
data.yr <- max(as.integer(rownames(catchtable(fit))))
advice.yr <- data.yr + 2

# Columns of the catch scenario table. Text is not escaped by createASDxml, so
# no < > or & in labels and notes
scenarioColumns <- data.frame(
  AK_ID = 1:7,
  AK_Label = c("Total catch", "F", paste("SSB", advice.yr + 1),
               "% SSB change", "% catch change", "% advice change",
               paste("Probability SSB", advice.yr + 1, "below Blim")),
  YearLabel = c(advice.yr, advice.yr, advice.yr + 1, advice.yr + 1, advice.yr,
                advice.yr, advice.yr + 1),
  Unit = c("tonnes", "ratio", "tonnes", "percent", "percent", "percent",
           "percent")
)

# Rows: one per forecast scenario. The management strategy is the basis of the
# advice
scenarioRows <- data.frame(
  AR_ID = seq_len(nrow(out_table)),
  CS_Purpose = ifelse(out_table$Rationale == "management strategy",
                      "BasisAdvice", "OtherScenarios"),
  CS_Basis = ifelse(out_table$Rationale == "management strategy",
                    "Management plan", "Other"),
  CS_Label = out_table$Rationale
)

# Values: one per row and column, in the order of scenarioColumns
values <- cbind(out_table$Catches, out_table$Finn, out_table$ssb_pred * 1000,
                out_table$ssbchange, out_table$Catchchange,
                out_table$TACchange, 100 * out_table$risc)
scenarioValues <- data.frame(
  AR_ID = rep(scenarioRows$AR_ID, times = ncol(values)),
  AK_ID = rep(scenarioColumns$AK_ID, each = nrow(values)),
  Value = as.vector(values)
)

# Footnotes to the table: symbol and text, to be completed for the advice
scenarioNotes <- data.frame(
  Symbol = "*",
  Notes = "PLACEHOLDER: replace with the notes for the catch scenario table."
)

xml <- createASDxml(info, scenarioColumns, scenarioRows, scenarioValues,
                    scenarioNotes)
file <- file.path("output/asd", paste0(info$stockCode, "_asd_upload.xml"))
cat(xml, file = file)
