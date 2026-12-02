# ====================================================================
# Change in advice
#
# Compare this year's assessment and advice with last year's: the stock
# summary of the two fits, the forecasts in the years they share, and the
# catch advice
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: model/assessment/fit.rds, model/forecast/forecast.RData,
#         previous_assessment/ or previous_assessment_example/ (boot/data):
#         fit_old.rds, forecast_old.rds
# After:  change_stock_summary.csv, change_forecast.csv,
#         change_in_advice.csv, change_*.png (output/change_in_advice)

library(TAF)
library(stockassessment)

mkdir("output/change_in_advice")

# Input folder of last year's assessment
run_example <- TRUE
previous_folder <- if (run_example) "previous_assessment_example" else "previous_assessment"

# Save a figure as png: the plot is drawn after the file is opened
save_png <- function(plot, name, width = 8, height = 6) {
  png(file.path("output/change_in_advice", paste0(name, ".png")),
      width = width, height = height, units = "in", res = 150)
  on.exit(dev.off())
  plot
}

# This year's fit and forecast (the first scenario is the basis of the
# advice), and last year's
fit <- readRDS("model/assessment/fit.rds")
load("model/forecast/forecast.RData")
forecast <- ls.forecast[[1]]
fit_old <- readRDS(taf.data.path(previous_folder, "fit_old.rds"))
forecast_old <- readRDS(taf.data.path(previous_folder, "forecast_old.rds"))


# ====================================================================
# Stock summary
# ====================================================================

# Recruitment, SSB and Fbar by year in both assessments, and the change in
# % in the years they share
summary_table <- function(fit) {
  data.frame(Year = as.numeric(rownames(ssbtable(fit))),
             rec = rectable(fit)[, "Estimate"],
             ssb = ssbtable(fit)[, "Estimate"],
             fbar = fbartable(fit)[, "Estimate"])
}
change_stock_summary <- merge(summary_table(fit_old), summary_table(fit),
                              by = "Year", all = TRUE,
                              suffixes = c("_previous", "_current"))
for (x in c("rec", "ssb", "fbar")) {
  change_stock_summary[[paste0(x, "_change_pct")]] <-
    100 * (change_stock_summary[[paste0(x, "_current")]] /
           change_stock_summary[[paste0(x, "_previous")]] - 1)
}

# Figures: both fits, with the confidence interval of this year's
fits <- c(current = fit, previous = fit_old)
save_png(ssbplot(fits), "change_ssb")
save_png(fbarplot(fits), "change_fbar")
save_png(recplot(fits), "change_recruitment")


# ====================================================================
# Forecast
# ====================================================================

# Median recruitment, SSB, Fbar and catch in the years of both forecasts.
# Last year's advice year is this year's intermediate year, so this shows
# how the assumptions for that year have changed
forecast_table <- function(forecast) {
  tab <- attr(forecast, "tab")
  data.frame(Year = as.numeric(rownames(tab)),
             rec = tab[, "rec:median"], ssb = tab[, "ssb:median"],
             fbar = tab[, "fbar:median"], catch = tab[, "catch:median"])
}
change_forecast <- merge(forecast_table(forecast_old), forecast_table(forecast),
                         by = "Year", suffixes = c("_previous", "_current"))
for (x in c("rec", "ssb", "fbar", "catch")) {
  change_forecast[[paste0(x, "_change_pct")]] <-
    100 * (change_forecast[[paste0(x, "_current")]] /
           change_forecast[[paste0(x, "_previous")]] - 1)
}


# ====================================================================
# Advice
# ====================================================================

# Catch and F in the advice year and SSB the year after, from the basis of
# the advice of each year. The advice year is the third year of the
# forecast (last catch year, intermediate year, advice year, year after)
advice_values <- function(forecast) {
  tab <- attr(forecast, "tab")
  years <- sapply(forecast, function(x) x$year)
  advice.yr <- as.character(years[3])
  advice.yrp1 <- as.character(years[4])
  data.frame(quantity = c("catch", "fbar", "ssb"),
             year = as.numeric(c(advice.yr, advice.yr, advice.yrp1)),
             value = c(tab[advice.yr, "catch:median"],
                       tab[advice.yr, "fbar:median"],
                       tab[advice.yrp1, "ssb:median"]))
}
previous <- advice_values(forecast_old)
current <- advice_values(forecast)
change_in_advice <- data.frame(
  quantity = current$quantity,
  basis_previous = attr(forecast_old, "label"),
  year_previous = previous$year, value_previous = previous$value,
  basis_current = names(ls.forecast)[1],
  year_current = current$year, value_current = current$value,
  change_pct = 100 * (current$value / previous$value - 1)
)

write.taf(c("change_stock_summary", "change_forecast", "change_in_advice"),
          dir = "output/change_in_advice", quote = TRUE)

# Figure: last year's and this year's forecast of the basis of the advice
save_png({
  old <- forecast_table(forecast_old)
  new <- forecast_table(forecast)
  par(mfrow = c(2, 2))
  for (x in c("catch", "ssb", "fbar", "rec")) {
    plot(range(old$Year, new$Year), range(old[[x]], new[[x]], 0), type = "n",
         xlab = "Year", ylab = x)
    lines(old$Year, old[[x]], type = "b", lty = 2, col = "grey40")
    lines(new$Year, new[[x]], type = "b")
  }
  legend("bottomleft", c("current", "previous"), lty = 1:2,
         col = c("black", "grey40"), bty = "n")
}, "change_forecast", height = 7)
