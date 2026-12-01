## Write the SAG upload file

## Before: model/assessment/fit.Rda, model/forecast/forecast.Rda (optional),
##         data/cn.txt, cw.txt, lw.txt, lf.txt,
##         boot/data/stock_info.csv, boot/data/reference_points.csv
## After: output/sag/<stock>_sag_upload.csv

# The file is written, not uploaded. To upload, after checking it:
# icesSAG::uploadStock("output/sag/<stock>_sag_upload.csv", upload = TRUE)

library(TAF)
library(stockassessment)
library(icesSAG)

mkdir("output/sag")

load("model/assessment/fit.Rda")
info <- as.list(read.taf(taf.data.path("stock_info.csv")))
refpts <- read.taf(taf.data.path("reference_points.csv"))

# The model is in thousand tonnes; SAG gets tonnes. Recruitment stays in
# millions (RecruitmentUnits NE6 in stock_info.csv)
to_t <- 1000

info$RecruitmentAge <- fit$conf$minAge
info$Fage <- paste(fit$conf$fbarRange, collapse = "-")
info$Blim <- refpts$Blim * to_t
info$Bpa <- refpts$Bpa * to_t
info$MSYBtrigger <- refpts$MSYBtrigger * to_t
info$Flim <- refpts$Flim
info$Fpa <- refpts$Fpa
info$FMSY <- refpts$Fmsy

# Model estimates
est <- function(x) as.data.frame(x)[c("Low", "Estimate", "High")]
rec <- est(rectable(fit))
ssb <- est(ssbtable(fit)) * to_t
tsb <- est(tsbtable(fit)) * to_t
fbar <- est(fbartable(fit))
years <- as.integer(rownames(ssbtable(fit)))

fishdata <- data.frame(
  Year = years,
  Low_Recruitment = rec$Low, Recruitment = rec$Estimate, High_Recruitment = rec$High,
  Low_StockSize = ssb$Low, StockSize = ssb$Estimate, High_StockSize = ssb$High,
  Low_TBiomass = tsb$Low, TBiomass = tsb$Estimate, High_TBiomass = tsb$High,
  Low_FishingPressure = fbar$Low, FishingPressure = fbar$Estimate,
  High_FishingPressure = fbar$High
)

# Observed catches in tonnes: numbers in millions times weights in kg give
# thousand tonnes. -999 marks missing values
read_tab <- function(file) {
  x <- as.matrix(read.csv(file.path("data", file), row.names = 1,
                          check.names = FALSE))
  x[x == -999] <- NA
  x
}
cn <- read_tab("cn.txt")
cw <- read_tab("cw.txt")[rownames(cn), ]
lw <- read_tab("lw.txt")[rownames(cn), ]
lf <- read_tab("lf.txt")[rownames(cn), ]
obs <- data.frame(Year = as.integer(rownames(cn)),
                  Catches = rowSums(cn * cw, na.rm = TRUE) * to_t,
                  Landings = rowSums(cn * lf * lw, na.rm = TRUE) * to_t)
obs$Discards <- obs$Catches - obs$Landings
fishdata <- merge(fishdata, obs, all.x = TRUE)

# Intermediate year: recruitment and SSB from the forecast of the management
# strategy (the basis of the advice), when it was run. For herring the surveys
# run into the intermediate year, so the fit already estimates it and the
# fit's values are kept
if (file.exists("model/forecast/forecast.Rda")) {
  load("model/forecast/forecast.Rda")
  tab <- attr(tt_stochastic, "tab")
  int.yr <- as.character(max(as.integer(rownames(catchtable(fit)))) + 1)
  if (int.yr %in% rownames(tab) && !int.yr %in% fishdata$Year) {
    fishdata <- merge(fishdata, data.frame(
      Year = as.integer(int.yr),
      Low_Recruitment = tab[int.yr, "rec:low"],
      Recruitment = tab[int.yr, "rec:median"],
      High_Recruitment = tab[int.yr, "rec:high"],
      Low_StockSize = tab[int.yr, "ssb:low"] * to_t,
      StockSize = tab[int.yr, "ssb:median"] * to_t,
      High_StockSize = tab[int.yr, "ssb:high"] * to_t), all = TRUE)
  }
}

file <- file.path("output/sag", paste0(info$StockCode, "_sag_upload.csv"))
writeSAG(info, fishdata, file = file)
