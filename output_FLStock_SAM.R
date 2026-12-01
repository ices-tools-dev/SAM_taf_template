## Make FLStock objects from the SAM fit

## Before: model/assessment/fit.Rda, boot/data/stock_info.csv
## After: output/FLStock/<stock>_FLStock_object_model_estimates.Rdata,
##        output/FLStock/<stock>_FLStock_object_input_data.Rdata

library(TAF)
library(stockassessment)
library(FLCore)
library(FLfse)

mkdir("output/FLStock")

# load fit
load("model/assessment/fit.Rda")

stock_code <- read.taf(taf.data.path("stock_info.csv"))$StockCode
file_code <- gsub(".", "_", stock_code, fixed = TRUE)

# Units of the herring assessment: numbers in millions, weights in kg,
# biomass in thousand tonnes
un.lst <- as.list(c(rep(c("1000 t", "millions", "kg"), 4), rep("NA", 2), "f",
                    rep("NA", 2)))

# ====================================================================
# make model estimate object
# ====================================================================

stock <- SAM2FLStock(fit, catch_estimate = TRUE)
# if assessment uses GMRF for any biologicals then use:
# stock <- SAM2FLStock(fit,catch_estimate=TRUE, mat_est=TRUE,stock.wt_est=TRUE,
#                      catch.wt_est=TRUE,m_est=TRUE)

stock@desc <- paste(stock_code, "- FLStock created from SAM model fit. catches = model estimates")
stock@name <- stock_code
names(un.lst) <- names(units(stock))
units(stock) <- un.lst

save(stock, file = file.path("output/FLStock",
                             paste0(file_code, "_FLStock_object_model_estimates.Rdata")))

# ====================================================================
# make stock data object
# ====================================================================

stock.data <- SAM2FLStock(fit, catch_estimate = FALSE)

# empty assessment estimate slots
stock.data@stock.n[] <- NA
stock.data@stock[] <- NA
stock.data@harvest[] <- NA

stock.data@desc <- paste(stock_code, "- FLStock created from input data. catches = observations")
stock.data@name <- stock_code
units(stock.data) <- un.lst

save(stock.data, file = file.path("output/FLStock",
                                  paste0(file_code, "_FLStock_object_input_data.Rdata")))
