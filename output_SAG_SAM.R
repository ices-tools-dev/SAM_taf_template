# ====================================================================
# SAG upload file
#
# Write the file for the Stock Assessment Graphs database (SAG): stock
# information, reference points and the summary by year
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: model/assessment/fit.rds, model/forecast/forecast.RData,
#         data/catage.csv, wcatch.csv, wlandings.csv, landfrac.csv,
#         advice_config/ or advice_config_example/ (boot/data):
#         stock_info.csv, reference_points.csv
# After:  <stock>_sag_upload.csv (output/sag)

# The file is written, not uploaded. To upload it, after checking it:
# icesSAG::uploadStock("output/sag/<stock>_sag_upload.csv", upload = TRUE)

library(TAF)
library(stockassessment)
library(icesSAG)

mkdir("output/sag")

# Input folder, as in model_forecast_SAM.R (run_example in config.R)
source("config.R")
input_folder <- if (run_example) "advice_config_example" else "advice_config"

# SAM fit, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")

# Stock information and reference points
info <- as.list(read.taf(taf.data.path(input_folder, "stock_info.csv")))
refpts <- read.taf(taf.data.path(input_folder, "reference_points.csv"))
info$RecruitmentAge <- fit$conf$minAge
info$Fage <- paste(fit$conf$fbarRange, collapse = "-")
info$Blim <- refpts$Blim
info$Bpa <- refpts$Bpa
info$MSYBtrigger <- refpts$MSYBtrigger
info$Flim <- refpts$Flim
info$Fpa <- refpts$Fpa
info$FMSY <- refpts$Fmsy

# Model estimates by year: recruitment, SSB, total biomass and Fbar, with
# confidence intervals
est <- function(x) as.data.frame(x)[c("Low", "Estimate", "High")]
rec <- est(rectable(fit))
ssb <- est(ssbtable(fit))
tsb <- est(tsbtable(fit))
fbar <- est(fbartable(fit))
fishdata <- data.frame(
  Year = as.integer(rownames(ssbtable(fit))),
  Low_Recruitment = rec$Low, Recruitment = rec$Estimate, High_Recruitment = rec$High,
  Low_StockSize = ssb$Low, StockSize = ssb$Estimate, High_StockSize = ssb$High,
  Low_TBiomass = tsb$Low, TBiomass = tsb$Estimate, High_TBiomass = tsb$High,
  Low_FishingPressure = fbar$Low, FishingPressure = fbar$Estimate,
  High_FishingPressure = fbar$High
)

# Observed catches, landings and discards in tonnes, from numbers in
# thousands and weights in kg. Change this if the stock's data have other
# units
catage <- read.taf("data/catage.csv")
cn <- as.matrix(catage[-1])
cw <- as.matrix(read.taf("data/wcatch.csv")[-1])
lw <- as.matrix(read.taf("data/wlandings.csv")[-1])
lf <- as.matrix(read.taf("data/landfrac.csv")[-1])
obs <- data.frame(Year = catage$Year,
                  Catches = rowSums(cn * cw),
                  Landings = rowSums(cn * lf * lw))
obs$Discards <- obs$Catches - obs$Landings
fishdata <- merge(fishdata, obs, all.x = TRUE)

# Intermediate year: recruitment and SSB from the forecast (the first
# scenario), when the fit does not include the year already (as it does
# when there is a survey in the intermediate year)
load("model/forecast/forecast.RData")
tab <- attr(ls.forecast[[1]], "tab")
int.yr <- as.character(ls.forecast[[1]][[2]]$year)
if (!int.yr %in% fishdata$Year) {
  fishdata <- merge(fishdata, data.frame(
    Year = as.integer(int.yr),
    Low_Recruitment = tab[int.yr, "rec:low"],
    Recruitment = tab[int.yr, "rec:median"],
    High_Recruitment = tab[int.yr, "rec:high"],
    Low_StockSize = tab[int.yr, "ssb:low"],
    StockSize = tab[int.yr, "ssb:median"],
    High_StockSize = tab[int.yr, "ssb:high"]), all = TRUE)
}

# The upload file: one AA line with the stock information and reference
# points, then one AF line per year. icesSAG::writeSAG() (version 1.6.6)
# overwrites the AA line with the AF lines and adds row numbers, so the
# lines are written here with the same functions it uses
file <- file.path("output/sag", paste0(info$StockCode, "_sag_upload.csv"))
write.table(cbind("AA", as.data.frame(do.call(stockInfo, info))), file = file, sep = ",",
            col.names = FALSE, row.names = FALSE)
write.table(cbind("AF", do.call(stockFishdata, fishdata)), file = file,
            sep = ",", col.names = FALSE, row.names = FALSE, append = TRUE)
