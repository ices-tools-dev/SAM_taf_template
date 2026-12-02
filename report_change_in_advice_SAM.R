# ====================================================================
# Report: change in advice
#
# Figures of the change from last year's forecast of the basis of the
# advice to this year's: the forecast assumptions, and the stock weights,
# selectivity, numbers and biomass at age in the years of the forecasts
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: model/forecast/forecast.RData,
#         previous_assessment/ or previous_assessment_example/ (boot/data):
#         forecast_old.rds
# After:  forecast_assumptions.png, stock_weights.png, selectivity.png,
#         natage.png, natage_ratio.png, biomass_at_age.png,
#         biomass_at_age_ratio.png (report/change_in_advice)

library(TAF)
library(stockassessment)
library(ggplot2)

# Functions: save_png(), forecast_table(), forecast_at_age()
source("utilities.R")

mkdir("report/change_in_advice")
dir <- "report/change_in_advice"

# Input folder of last year's assessment, as in
# output_change_in_advice_SAM.R
run_example <- TRUE
previous_folder <- if (run_example) "previous_assessment_example" else "previous_assessment"

# This year's and last year's forecast of the basis of the advice
load("model/forecast/forecast.RData")
forecast <- ls.forecast[[1]]
forecast_old <- readRDS(taf.data.path(previous_folder, "forecast_old.rds"))

# The year of each forecast year: last data year, intermediate year,
# advice year and the year after
year_type <- function(forecast) {
  years <- sapply(forecast, function(x) x$year)
  setNames(c("Data year", "Intermediate year", "Advice year", "Year after"),
           years)
}


# ====================================================================
# Forecast assumptions
# ====================================================================

# SSB, Fbar, catch and recruitment in the years of each forecast
assumptions <- function(forecast, label) {
  x <- forecast_table(forecast)
  type <- year_type(forecast)
  data.frame(assessment = label, Year = rep(x$Year, 4),
             Type = factor(unname(type[as.character(x$Year)]),
                           levels = unname(type)),
             Variable = factor(rep(c("SSB", "Fbar", "Catch", "Recruitment"),
                                   each = nrow(x)),
                               levels = c("SSB", "Fbar", "Catch", "Recruitment")),
             Value = c(x$ssb, x$fbar, x$catch, x$rec))
}
dat <- rbind(assumptions(forecast_old, "previous"),
             assumptions(forecast, "current"))
p <- ggplot(dat, aes(Year, Value, colour = assessment, shape = Type)) +
  geom_point(size = 3) + facet_wrap(~ Variable, scales = "free_y") +
  ylim(0, NA) + theme_bw(base_size = 14) +
  labs(x = NULL, y = NULL, colour = NULL, shape = NULL)
save_png(p, "forecast_assumptions", dir = dir, width = 11, height = 7)


# ====================================================================
# At age
# ====================================================================

at_age <- rbind(forecast_at_age(forecast_old, "previous"),
                forecast_at_age(forecast, "current"))

# One panel per year, previous and current
plot_change_at_age <- function(var, ylab) {
  ggplot(at_age, aes(Age, .data[[var]], colour = assessment)) +
    geom_point() + geom_line() + facet_wrap(~ Year, nrow = 2) + ylim(0, NA) +
    theme_bw(base_size = 14) + labs(colour = NULL, y = ylab)
}
save_png(plot_change_at_age("stock_weight", "Stock mean weight"),
         "stock_weights", dir = dir, width = 11, height = 7)
save_png(plot_change_at_age("selectivity", "Selectivity (F/Fbar)"),
         "selectivity", dir = dir, width = 11, height = 7)
save_png(plot_change_at_age("N", "Stock numbers"), "natage", dir = dir,
         width = 11, height = 7)
save_png(plot_change_at_age("biomass", "Stock biomass"), "biomass_at_age",
         dir = dir, width = 11, height = 7)

# Ratio current / previous in the years of both forecasts: blue when this
# year's estimate is higher, red when lower
plot_ratio <- function(var) {
  x <- merge(at_age[at_age$assessment == "current", c("Year", "Age", var)],
             at_age[at_age$assessment == "previous", c("Year", "Age", var)],
             by = c("Year", "Age"), suffixes = c("_current", "_previous"))
  x$ratio <- x[[paste0(var, "_current")]] / x[[paste0(var, "_previous")]]
  ggplot(x, aes(factor(Age), factor(Year))) +
    geom_tile(aes(fill = ratio), alpha = 0.7, show.legend = FALSE) +
    scale_fill_gradient2(low = "darkred", mid = "white", high = "darkblue",
                         midpoint = 1, na.value = "grey") +
    geom_text(aes(label = sprintf("%.2f", ratio)), size = 4) +
    theme_bw(base_size = 14) + labs(x = "Age", y = "Year")
}
save_png(plot_ratio("N"), "natage_ratio", dir = dir, width = 8, height = 5)
save_png(plot_ratio("biomass"), "biomass_at_age_ratio", dir = dir, width = 8,
         height = 5)
