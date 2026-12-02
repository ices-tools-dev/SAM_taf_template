# ====================================================================
# Report: forecast
#
# The catch options table and the assumptions of the intermediate year,
# rounded for the report
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: output/assessment/forecast_catch_options.csv,
#         model/forecast/forecast.RData
# After:  catch_options.csv, intermediate_year.csv (report/forecast)

library(TAF)

mkdir("report/forecast")

# Catch options: catches and SSB rounded to tonnes, F to 3 decimals and the
# changes in % to 1 decimal
catch_options <- read.taf("output/assessment/forecast_catch_options.csv")
tonnes <- grepl("^(catch|landings|discards|ssb)_", names(catch_options))
catch_options[tonnes] <- round(catch_options[tonnes])
catch_options[grepl("^fbar_", names(catch_options))] <-
  round(catch_options[grepl("^fbar_", names(catch_options))], 3)
catch_options[grepl("_pct$", names(catch_options))] <-
  round(catch_options[grepl("_pct$", names(catch_options))], 1)
catch_options$prob_ssb_below_blim <- round(100 * catch_options$prob_ssb_below_blim, 1)
names(catch_options)[names(catch_options) == "prob_ssb_below_blim"] <-
  "prob_ssb_below_blim_pct"

# Assumptions of the intermediate year, from the basis of the advice (the
# first scenario): F, SSB, recruitment and catch
load("model/forecast/forecast.RData")
tab <- attr(ls.forecast[[1]], "tab")
int.yr <- as.character(ls.forecast[[1]][[2]]$year)
intermediate_year <- data.frame(
  Variable = c("Fbar", "SSB", "Recruitment", "Catch", "Landings", "Discards"),
  Year = as.numeric(int.yr),
  Value = c(round(tab[int.yr, "fbar:median"], 3), round(tab[int.yr, "ssb:median"]),
            round(tab[int.yr, "rec:median"]), round(tab[int.yr, "catch:median"]),
            round(tab[int.yr, "Land:median"]), round(tab[int.yr, "Discard:median"]))
)

write.taf(c("catch_options", "intermediate_year"), dir = "report/forecast",
          quote = TRUE)
