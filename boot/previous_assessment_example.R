# ====================================================================
# Previous assessment for the example data
#
# Simulate last year's assessment of the example data (North Sea cod): the
# last year is removed from each data source, and the model and the basis
# of the advice (MSY approach) are run as last year. Used for the change in
# advice.
#
# Distributed under the terms of the MIT
# ====================================================================

# Run by taf.boot(), in boot/data/previous_assessment_example
# Before: sam_data_example, sam_config_example/model.cfg,
#         advice_config_example/reference_points.csv, tac.csv
#         (boot/initial/data)
# After:  fit_old.rds, forecast_old.rds

library(stockassessment)

initial <- file.path("..", "..", "initial", "data")
read_data <- function(file) {
  read.ices(file.path(initial, "sam_data_example", file))
}

# Remove the last year of a data source, keeping its attributes (e.g. the
# survey timing)
drop_last_year <- function(x) {
  a <- attributes(x)
  y <- x[-nrow(x), , drop = FALSE]
  for (n in setdiff(names(a), c("dim", "dimnames"))) attr(y, n) <- a[[n]]
  y
}

# Data of last year's assessment
surveys <- lapply(read_data("survey.dat"), drop_last_year)
data <- setup.sam.data(
  surveys = surveys,
  residual.fleet = drop_last_year(read_data("cn.dat")),
  prop.mature = drop_last_year(read_data("mo.dat")),
  stock.mean.weight = drop_last_year(read_data("sw.dat")),
  catch.mean.weight = drop_last_year(read_data("cw.dat")),
  dis.mean.weight = drop_last_year(read_data("dw.dat")),
  land.mean.weight = drop_last_year(read_data("lw.dat")),
  prop.f = drop_last_year(read_data("pf.dat")),
  prop.m = drop_last_year(read_data("pm.dat")),
  natural.mortality = drop_last_year(read_data("nm.dat")),
  land.frac = drop_last_year(read_data("lf.dat"))
)

# Fit with the same model configuration
conf <- loadConf(data, file.path(initial, "sam_config_example", "model.cfg"),
                 patch = TRUE)
fit <- sam.fit(data, conf, defpar(data, conf))
if (fit$opt$convergence != 0) stop("SAM did not converge")
saveRDS(fit, "fit_old.rds")

# Forecast of the basis of the advice, with the same settings as
# model_forecast_SAM.R: Fsq or the TAC in the intermediate year, then the
# MSY approach in the advice year
refpts <- read.csv(file.path(initial, "advice_config_example", "reference_points.csv"))
tac <- read.csv(file.path(initial, "advice_config_example", "tac.csv"))
nosim <- 10
seed <- 123

catch_fleets <- which(fit$data$fleetTypes == 0)
last_catch_year <- max(fit$data$aux[fit$data$aux[, "fleet"] %in% catch_fleets, "year"])
years <- as.character(last_catch_year + 0:3)
int.yr <- years[2]
advice.yr <- years[3]

F_last3 <- fbartable(fit)[as.character(last_catch_year - 2:0), "Estimate"]
Fsq <- if (all(diff(F_last3) < 0) || all(diff(F_last3) > 0)) F_last3[3] else mean(F_last3)

NA_vec <- setNames(rep(NA, 4), years)
args <- list(fit = fit, fscale = NA_vec, fval = NA_vec, catchval.exact = NA_vec,
             nextssb = NA_vec, nosim = nosim, year.base = last_catch_year,
             ave.years = last_catch_year - 4:0, rec.years = last_catch_year - 9:0,
             splitLD = TRUE, savesim = TRUE)
args$fscale[years[1]] <- 1
args$fval[years[2:4]] <- Fsq
do_forecast <- function(args) {
  set.seed(seed)
  do.call(forecast, args)
}

# Intermediate year: the TAC when the catch at Fsq is higher
TAC <- tac$TAC[tac$Year == int.yr]
if (attr(do_forecast(args), "shorttab")["catch", int.yr] > TAC) {
  args$fval[int.yr] <- NA
  args$catchval.exact[int.yr] <- TAC
}

# Advice year: MSY approach
ssb_advice_yr <- attr(do_forecast(args), "shorttab")["ssb", advice.yr]
args$fval[advice.yr] <- refpts$Fmsy * min(1, ssb_advice_yr / refpts$MSYBtrigger)
args$label <- "MSY_approach"
forecast_old <- do_forecast(args)
saveRDS(forecast_old, "forecast_old.rds")
