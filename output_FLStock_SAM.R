# ====================================================================
# FLStock objects
#
# Convert the SAM fit to FLStock objects (FLR), e.g. for reference point
# estimation and management strategy evaluation
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: model/assessment/fit.rds,
#         advice_config/ or advice_config_example/ (boot/data): stock_info.csv
# After:  <stock>_FLStock_model_estimates.Rdata,
#         <stock>_FLStock_input_data.Rdata (output/FLStock)

library(TAF)
library(stockassessment)
library(FLCore)
library(FLfse)

mkdir("output/FLStock")

# Input folder, as in model_forecast_SAM.R (run_example in config.R)
source("config.R")
input_folder <- if (run_example) "advice_config_example" else "advice_config"

# SAM fit, from model_assessment_SAM.R, and the stock code
fit <- readRDS("model/assessment/fit.rds")
stock_code <- read.taf(taf.data.path(input_folder, "stock_info.csv"))$StockCode
file_code <- gsub(".", "_", stock_code, fixed = TRUE)

# Units of the slots: totals, numbers and weights (catch, landings, discards
# and stock), then M and proportions, F and spawning fractions. Change them
# to the units of the stock's data
units_list <- as.list(c(rep(c("tonnes", "thousands", "kg"), 4),
                        rep("NA", 2), "f", rep("NA", 2)))

# Model estimates: numbers, F and catches as estimated by SAM
stock <- SAM2FLStock(fit, catch_estimate = TRUE)
# If the assessment models any of the biological data (e.g. GMRF for weights
# or maturity), use the estimates:
# stock <- SAM2FLStock(fit, catch_estimate = TRUE, mat_est = TRUE,
#                      stock.wt_est = TRUE, catch.wt_est = TRUE, m_est = TRUE)
stock@name <- stock_code
stock@desc <- paste(stock_code, "- FLStock from the SAM fit, catches are model estimates")
units(stock) <- setNames(units_list, names(units(stock)))
save(stock, file = file.path("output/FLStock",
                             paste0(file_code, "_FLStock_model_estimates.Rdata")))

# Input data: observed catches, with the model estimates (numbers, F) left
# empty
stock.data <- SAM2FLStock(fit, catch_estimate = FALSE)
stock.data@stock.n[] <- NA
stock.data@stock[] <- NA
stock.data@harvest[] <- NA
stock.data@name <- stock_code
stock.data@desc <- paste(stock_code, "- FLStock from the input data, catches are observations")
units(stock.data) <- setNames(units_list, names(units(stock.data)))
save(stock.data, file = file.path("output/FLStock",
                                  paste0(file_code, "_FLStock_input_data.Rdata")))
