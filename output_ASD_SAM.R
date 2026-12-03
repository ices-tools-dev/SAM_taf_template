# ====================================================================
# ASD upload file
#
# Write the catch scenario table for the Advice and Scenarios Database
# (ASD), from the catch options of the forecast
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: output/assessment/forecast_catch_options.csv, model/forecast/forecast.RData,
#         advice_config/ or advice_config_example/ (boot/data): stock_info.csv
# After:  <stock>_asd_upload.xml (output/asd)

# The file is written, not uploaded. Check it, and complete the scenario
# labels and notes, before uploading it to the ICES ASD (asd.ices.dk)

library(TAF)
library(icesASD)

mkdir("output/asd")

# Input folder, as in model_forecast_SAM.R (run_example in config.R)
source("config.R")
input_folder <- if (run_example) "advice_config_example" else "advice_config"

# Stock information
stock_info <- read.taf(taf.data.path(input_folder, "stock_info.csv"))
info <- list(stockCode = stock_info$StockCode,
             AssessmentYear = stock_info$AssessmentYear,
             Purpose = stock_info$Purpose,
             contact = stock_info$ContactPerson)

# Catch options, from output_forecast_SAM.R, and the years of the forecast
catch_options <- read.taf("output/assessment/forecast_catch_options.csv")
load("model/forecast/forecast.RData")
int.yr <- ls.forecast[[1]][[2]]$year
advice.yr <- int.yr + 1

# Columns of the catch scenario table, one per column of the catch options.
# createASDxml does not escape text, so no < > or & in labels and notes
scenarioColumns <- data.frame(
  AK_ID = 1:8,
  AK_Label = c("Total catch", "Projected landings", "Projected discards",
               "Ftotal", paste("SSB", advice.yr + 1), "% SSB change",
               "% TAC change", paste("Probability SSB", advice.yr + 1, "below Blim")),
  YearLabel = c(rep(advice.yr, 4), advice.yr + 1, advice.yr + 1, advice.yr,
                advice.yr + 1),
  Unit = c("t", "t", "t", "ratio", "t", "%", "%", "%")
)

# Rows, one per forecast scenario. The MSY approach is the basis of the
# advice; change the labels and the basis for the stock
labels <- c(
  MSY_approach = "MSY approach",
  Fmsy = "F = FMSY",
  MSY_approach_lw = "MSY approach: FMSY lower",
  Fmsy_lower = "F = FMSY lower",
  Fmsy_upper = "F = FMSY upper",
  "F=0" = "F = 0",
  Fpa = "F = Fpa",
  Flim = "F = Flim",
  "F=Fint" = paste0("F = F", int.yr),
  "SSBintplus2=Blim" = paste0("SSB", advice.yr + 1, " = Blim"),
  "SSBintplus2=Bpa" = paste0("SSB", advice.yr + 1, " = Bpa"),
  "SSBintplus2=MSYBtrigger" = paste0("SSB", advice.yr + 1, " = MSY Btrigger")
)
scenarioRows <- data.frame(
  AR_ID = seq_len(nrow(catch_options)),
  CS_Purpose = ifelse(catch_options$scenario == "MSY_approach",
                      "BasisAdvice", "OtherScenarios"),
  CS_Basis = ifelse(catch_options$scenario == "MSY_approach", "MSY", "Other"),
  CS_Label = ifelse(catch_options$scenario %in% names(labels),
                    labels[catch_options$scenario], catch_options$scenario)
)

# Values, one per row and column, in the order of scenarioColumns. The
# probability is given in %
values <- as.matrix(catch_options[-1])
values[, ncol(values)] <- 100 * values[, ncol(values)]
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
