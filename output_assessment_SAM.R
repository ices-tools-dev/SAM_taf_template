# ====================================================================
# Assessment output
#
# Tables of the SAM fit: the summary by year, numbers and F at age,
# parameters and log-likelihood. The figures of the data and the fit are
# made in output_diagnostic_std.R and output_diagnostic_ext.R
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: fit.rds (model/assessment)
# After:  model_summary.csv, model_natage.csv, model_fatage.csv,
#         model_parameters.csv, model_likelihood.csv (output/assessment)

library(TAF)
library(stockassessment)

mkdir("output/assessment")

# SAM fit, from model_assessment_SAM.R
fit <- readRDS("model/assessment/fit.rds")


# ====================================================================
# Tables
# ====================================================================

# Summary: recruitment, SSB, Fbar and catch by year, with confidence
# intervals. The catch is NA in a year with surveys but no catch data (e.g.
# a survey in the assessment year)
rec <- rectable(fit)
ssb <- ssbtable(fit)
fbar <- fbartable(fit)
catch <- catchtable(fit)
model_summary <- data.frame(Year = as.numeric(rownames(rec)), rec, ssb, fbar,
                            check.names = FALSE)
names(model_summary)[-1] <- c(colnames(summary(fit))[1], "R Low", "R High",
                              "SSB", "SSB Low", "SSB High",
                              colnames(summary(fit))[7], "Fbar Low", "Fbar High")
catch <- data.frame(Year = as.numeric(rownames(catch)), catch)
names(catch) <- c("Year", "Catch", "Catch Low", "Catch High")
model_summary <- merge(model_summary, catch, by = "Year", all.x = TRUE)

# Numbers and fishing mortality at age
model_natage <- data.frame(Year = rownames(ntable(fit)), ntable(fit),
                           check.names = FALSE)
model_fatage <- data.frame(Year = rownames(faytable(fit)), faytable(fit),
                           check.names = FALSE)

# Model parameters, and log-likelihood, number of parameters and AIC
partab <- partable(fit)
model_parameters <- data.frame(Parameter = rownames(partab), partab,
                               check.names = FALSE)
model_likelihood <- as.data.frame(modeltable(fit))

write.taf(c("model_summary", "model_natage", "model_fatage",
            "model_parameters", "model_likelihood"),
          dir = "output/assessment")
