# ====================================================================
# Report: assessment
#
# Tables of the SAM fit rounded for the report, and figures that combine
# the model results: the stock summary, the retrospective analysis with
# Mohn's rho, the leave-one-out runs and the proportions at age
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: fit.rds, retro_fit.rds, leaveoneout.rds (model/assessment)
# After:  summary.csv, natage.csv, fatage.csv, parameters.csv,
#         stock_summary.png, retro.png, leaveout.png,
#         prop_biomass_at_age.png, prop_ssb_at_age.png (report/assessment)

library(TAF)
library(stockassessment)

# Functions: save_png()
source("utilities.R")

mkdir("report/assessment")

# SAM fit and diagnostics, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")
retro_fit <- readRDS("model/assessment/retro_fit.rds")
leaveoneout <- readRDS("model/assessment/leaveoneout.rds")


# ====================================================================
# Tables
# ====================================================================

# Summary by year: recruitment, SSB, Fbar, total biomass and catch with
# confidence intervals. Biomass and numbers rounded to whole numbers, F to
# 3 decimals
summary <- data.frame(Year = as.numeric(rownames(ssbtable(fit))),
                      round(rectable(fit)), round(ssbtable(fit)),
                      round(fbartable(fit), 3), round(tsbtable(fit)))
names(summary)[-1] <- paste(rep(c("R", "SSB", "Fbar", "TSB"), each = 3),
                            c("", "Low", "High"))
names(summary) <- trimws(names(summary))
catch <- catchtable(fit)
catch <- data.frame(Year = as.numeric(rownames(catch)), round(catch))
names(catch) <- c("Year", "Catch", "Catch Low", "Catch High")
summary <- merge(summary, catch, by = "Year", all.x = TRUE)

# Numbers (thousands) and F at age
natage <- data.frame(Year = rownames(ntable(fit)), round(ntable(fit)),
                     check.names = FALSE)
fatage <- data.frame(Year = rownames(faytable(fit)), round(faytable(fit), 3),
                     check.names = FALSE)

# Model parameters, with significant digits (some are near zero)
partab <- partable(fit)
parameters <- data.frame(Parameter = rownames(partab), signif(partab, 3),
                         check.names = FALSE)

write.taf(c("summary", "natage", "fatage", "parameters"),
          dir = "report/assessment")


# ====================================================================
# Figures
# ====================================================================

# Stock summary: catch, recruitment, Fbar and SSB
save_png({
  par(mfrow = c(2, 2), mar = c(4, 4, 1, 1))
  catchplot(fit, xlab = "Year", las = 0)
  recplot(fit, xlab = "Year", las = 0, drop = 1, addCI = TRUE)
  fbarplot(fit, xlab = "Year", partial = FALSE, addCI = TRUE)
  ssbplot(fit, xlab = "Year", las = 0, addCI = TRUE)
}, "stock_summary", dir = "report/assessment", width = 11, height = 7.5)

# Retrospective analysis, with Mohn's rho: lag 1 for recruitment and Fbar
# (the last year is uncertain), lag 0 for SSB. Change the lags for the
# stock if needed
rho_lag0 <- mohn(retro_fit, lag = 0)
rho_lag1 <- mohn(retro_fit, lag = 1)
save_png({
  par(mfrow = c(2, 2), mar = c(4, 4, 1, 1))
  catchplot(retro_fit, xlab = "Year", las = 0)
  recplot(retro_fit, xlab = "Year", las = 0, drop = 1)
  legend("topright", legend = paste("rho =", round(rho_lag1[1], 3)), bty = "n")
  fbarplot(retro_fit, xlab = "Year", las = 0, drop = 1)
  legend("topright", legend = paste("rho =", round(rho_lag1[3], 3)), bty = "n")
  ssbplot(retro_fit, xlab = "Year", las = 0, drop = 0)
  legend("topright", legend = paste("rho =", round(rho_lag0[2], 3)), bty = "n")
}, "retro", dir = "report/assessment", width = 11, height = 7.5)

# Leave-one-out runs
save_png({
  par(mfrow = c(2, 2), mar = c(4, 4, 1, 1))
  catchplot(leaveoneout, xlab = "Year")
  recplot(leaveoneout, xlab = "Year", drop = 1)
  fbarplot(leaveoneout, xlab = "Year")
  ssbplot(leaveoneout, xlab = "Year")
}, "leaveout", dir = "report/assessment", width = 11, height = 7.5)

# Proportion at age of the total biomass and of SSB
# SSB at age, as SAM computes SSB: the numbers at the spawning time, after
# the mortality before spawning (propM * M + propF * F; propF of the first
# catch fleet)
years <- rownames(ntable(fit))
biomass <- fit$data$stockMeanWeight[years, ] * ntable(fit)
propF <- fit$data$propF
if (length(dim(propF)) == 3) propF <- propF[, , 1]
Z_before <- fit$data$propM[years, ] * fit$data$natMor[years, ] +
  propF[years, ] * faytable(fit)[years, ]
ssb_at_age <- biomass * fit$data$propMat[years, ] * exp(-Z_before)
cols <- palette.colors(ncol(biomass), palette = "Okabe-Ito", recycle = TRUE)
save_png(barplot(prop.table(t(biomass), margin = 2), space = 0, col = cols,
                 xlab = "Year", ylab = "Proportion of total biomass at age",
                 legend.text = TRUE, args.legend = list(x = "topleft", bg = "white")),
         "prop_biomass_at_age", dir = "report/assessment")
save_png(barplot(prop.table(t(ssb_at_age), margin = 2), space = 0, col = cols,
                 xlab = "Year", ylab = "Proportion of SSB at age",
                 legend.text = TRUE, args.legend = list(x = "topleft", bg = "white")),
         "prop_ssb_at_age", dir = "report/assessment")
