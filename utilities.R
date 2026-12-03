# ====================================================================
# Utilities
#
# Functions used by the model, output and report scripts. Sourced at the top of each script
# that uses them
#
# Distributed under the terms of the MIT
# ====================================================================


# ====================================================================
# Figures
# ====================================================================

# Save a figure as png: the plot is drawn after the file is opened. A
# ggplot is printed, a base plot is drawn by the call itself
save_png <- function(plot, name, dir = "output/assessment", width = 8,
                     height = 6) {
  png(file.path(dir, paste0(name, ".png")), width = width, height = height,
      units = "in", res = 150)
  on.exit(dev.off())
  if (inherits(plot, "ggplot")) print(plot) else plot
}

# A table by age over the years: a Year column, then one column per age
plot_at_age <- function(x, ylab, main = ylab) {
  matplot(x$Year, x[-1], type = "l", lty = 1, col = seq_along(x[-1]),
          xlab = "Year", ylab = ylab, main = main)
  legend("topright", legend = names(x)[-1], col = seq_along(x[-1]), lty = 1,
         title = "Age", bty = "n", cex = 0.7)
}

# One of the tables of data_SAM.R by age over the years
plot_by_age <- function(file, ylab, main = ylab) {
  plot_at_age(read.taf(file.path("data", file)), ylab, main)
}

# Catch numbers at age as bubbles, the area proportional to the catch, with
# a line and a colour for each cohort (year class), so strong year classes
# can be followed through the ages
plot_catch_bubbles <- function(file = "catage.csv") {
  x <- read.taf(file.path("data", file))
  ages <- as.numeric(names(x)[-1])
  ca <- data.frame(Year = rep(x$Year, length(ages)),
                   Age = rep(ages, each = nrow(x)),
                   Catch = unlist(x[-1], use.names = FALSE))
  ca$Cohort <- ca$Year - ca$Age
  ggplot2::ggplot(ca, ggplot2::aes(Year, Age)) +
    ggplot2::geom_line(ggplot2::aes(group = factor(Cohort)), colour = "grey65",
                       linewidth = 0.5) +
    ggplot2::geom_point(ggplot2::aes(size = Catch, colour = factor(Cohort)),
                        alpha = 0.85) +
    ggplot2::scale_size_area(max_size = 8) +
    ggplot2::scale_colour_viridis_d(option = "turbo") +
    ggplot2::scale_y_continuous(breaks = ages) +
    ggplot2::labs(title = "Catch numbers at age") +
    ggplot2::theme_bw() + ggplot2::theme(legend.position = "none")
}

# Internal consistency of a survey: the log index of each cohort at one age
# against the next, one panel per pair of ages, with a regression line. A
# survey that follows the cohorts well gives points close to the line
plot_internal_consistency <- function(file, main = NULL) {
  x <- read.taf(file.path("data", file))
  idx <- as.matrix(x[-1])
  idx[idx <= 0] <- NA
  ages <- as.numeric(colnames(idx))
  if (length(ages) < 2) return(invisible())
  cohort <- outer(x$Year, ages, "-")
  by_cohort <- tapply(log(as.vector(idx)),
                      list(as.vector(cohort), rep(ages, each = nrow(idx))), mean)
  pairs(by_cohort, labels = paste("Age", ages), gap = 0.3, main = main,
        panel = function(x, y) {
          points(x, y, pch = 16, col = adjustcolor("steelblue", 0.6))
          ok <- is.finite(x) & is.finite(y)
          if (sum(ok) > 2) abline(lm(y[ok] ~ x[ok]), col = "darkred", lwd = 2)
        })
}


# ====================================================================
# Model figures
# ====================================================================

# Standard deviation by year of an estimate on the log scale, e.g. "logR"
# (recruitment), "logssb" or "logfbar": the uncertainty of the estimates,
# which increases in the last years
plot_sd_log <- function(fit, name, ylab) {
  sd <- fit$sdrep$sd[names(fit$sdrep$value) == name][seq_len(fit$data$noYears)]
  plot(fit$data$years, sd, type = "b", pch = 16, ylim = c(0, max(sd, na.rm = TRUE)),
       xlab = "Year", ylab = ylab)
}

# Recruits per spawner, ln(R/SSB), by year
plot_rec_per_ssb <- function(fit) {
  rec <- rectable(fit)[, "Estimate"]
  ssb <- ssbtable(fit)[, "Estimate"]
  plot(as.numeric(names(rec)), log(rec / ssb), type = "b", xlab = "Year",
       ylab = paste0("ln(R/SSB), R at age ", fit$conf$minAge))
}

# Selectivity: F at age divided by Fbar, by year. The years are split in
# up to 9 panels, one line per year
plot_selectivity <- function(fit) {
  sel <- faytable(fit) / fbartable(fit)[, "Estimate"]
  sel[is.na(sel)] <- 0
  ages <- as.numeric(colnames(sel))
  years <- rownames(sel)
  groups <- split(years, ceiling(seq_along(years) / ceiling(length(years) / 9)))
  par(mfrow = c(3, 3), mar = c(2, 2, 1, 1), oma = c(3, 3, 0, 0))
  for (g in groups) {
    matplot(ages, t(sel[g, , drop = FALSE]), type = "l", lty = 1,
            col = seq_along(g), ylim = c(0, max(sel)), xlab = "", ylab = "")
    legend("topleft", legend = g, col = seq_along(g), lty = 1, bty = "n",
           cex = 0.7)
  }
  mtext("Age", 1, outer = TRUE, line = 1)
  mtext("F/Fbar", 2, outer = TRUE, line = 1)
}

# Correlation between the ages of each fleet as estimated by the model,
# from the covariance of the observations (fit$rep$obsCov). One matrix per
# fleet with more than one age, named by the fleet, with the ages as names
obs_correlation <- function(fit) {
  out <- lapply(seq_along(fit$rep$obsCov), function(f) {
    x <- fit$rep$obsCov[[f]]
    if (is.null(dim(x)) || nrow(x) < 2) return(NULL)
    r <- cov2cor(x)
    ages <- fit$data$minAgePerFleet[f]:fit$data$maxAgePerFleet[f]
    if (length(ages) == nrow(r)) dimnames(r) <- list(ages, ages)
    r
  })
  names(out) <- attr(fit$data, "fleetNames")[seq_along(out)]
  Filter(Negate(is.null), out)
}

# Empirical correlation between the ages of each fleet, from the
# one-observation-ahead residuals (residuals(fit)). Same form as
# obs_correlation()
res_correlation <- function(res) {
  x <- data.frame(year = res$year, fleet = res$fleet, age = res$age,
                  residual = res$residual)
  out <- lapply(split(x, x$fleet), function(d) {
    wide <- tapply(d$residual, list(d$year, d$age), mean)
    if (ncol(wide) < 2) return(NULL)
    cor(wide, use = "pairwise.complete.obs")
  })
  names(out) <- attr(res, "fleetNames")[as.numeric(names(out))]
  Filter(Negate(is.null), out)
}

# Correlation matrices (from obs_correlation() or res_correlation()), one
# panel per fleet, coloured from -1 (blue) to 1 (red) with the
# correlation written in each cell
plot_correlation <- function(cors) {
  n <- length(cors)
  par(mfrow = c(ceiling(n / 2), min(n, 2)), mar = c(4, 4, 2, 1))
  col <- colorRampPalette(c("#2166ac", "white", "#b2182b"))(41)
  for (fleet in names(cors)) {
    r <- cors[[fleet]]
    k <- nrow(r)
    ages <- rownames(r)
    image(1:k, 1:k, r[, k:1], zlim = c(-1, 1), col = col, axes = FALSE,
          xlab = "Age", ylab = "Age", main = fleet)
    axis(1, at = 1:k, labels = ages)
    axis(2, at = 1:k, labels = rev(ages), las = 1)
    text(rep(1:k, each = k), rep(k:1, k), sprintf("%.2f", t(r)), cex = 0.8)
    box()
  }
}


# ====================================================================
# Model parameters
# ====================================================================

# Labels of the parameters set by a key of the configuration (e.g.
# keyLogFpar, keyVarObs): one label per parameter, with the fleet and the
# ages it applies to (e.g. "IBTS_Q1_gam 3-5"). A key by age only (e.g.
# keyVarLogN) gives the ages
key_labels <- function(key, fit, prefix = "") {
  ages <- fit$conf$minAge:fit$conf$maxAge
  fleets <- trimws(attr(fit$data, "fleetNames"))
  key <- as.matrix(key)
  if (ncol(key) == 1) key <- t(key)
  sapply(sort(unique(key[key >= 0])), function(k) {
    where <- which(key == k, arr.ind = TRUE)
    a <- range(ages[where[, "col"]])
    a <- if (a[1] == a[2]) a[1] else paste(a, collapse = "-")
    f <- if (nrow(key) > 1) paste(unique(fleets[where[, "row"]]), "") else ""
    paste0(prefix, f, "age ", a)
  })
}

# Table of the fixed-effect parameters of a SAM fit: estimate and
# approximate 95% confidence interval (estimate +/- 2 sd), on the natural
# scale for parameters estimated on the log scale. The parameters are
# grouped by type and labelled from the configuration
sam_parameters <- function(fit) {
  types <- c(logFpar = "Catchability", logSdLogObs = "Observation SD",
             logSdLogFsta = "Process SD", logSdLogN = "Process SD",
             logScale = "Catch scaling")
  keys <- list(logFpar = fit$conf$keyLogFpar, logSdLogObs = fit$conf$keyVarObs,
               logSdLogFsta = fit$conf$keyVarF, logSdLogN = fit$conf$keyVarLogN)
  prefixes <- c(logFpar = "", logSdLogObs = "", logSdLogFsta = "F ",
                logSdLogN = "N ")
  do.call(rbind, lapply(unique(names(fit$opt$par)), function(name) {
    est <- fit$pl[[name]]
    sd <- fit$plsd[[name]]
    label <- if (name %in% names(keys)) key_labels(keys[[name]], fit, prefixes[name])
    if (length(label) != length(est)) {
      label <- paste(sub("^log", "", name), seq_along(est))
    }
    trans <- if (grepl("^log", name)) exp else identity
    data.frame(parameter = name,
               type = if (name %in% names(types)) types[[name]] else "Other",
               label = label,
               estimate = trans(est), low = trans(est - 2 * sd),
               high = trans(est + 2 * sd))
  }))
}

# Figure of the parameters, one panel per type, with confidence intervals.
# Give one fit, or a named list of fits to compare them (e.g. this year's
# and last year's assessment)
plot_sam_parameters <- function(fits) {
  if (inherits(fits, "sam")) fits <- list(fit = fits)
  pars <- do.call(rbind, lapply(names(fits), function(n) {
    cbind(assessment = n, sam_parameters(fits[[n]]))
  }))
  # The same label can be used in two panels (e.g. a fleet and age in
  # catchability and observation SD), so the type is added to keep the order
  # within each panel, and removed again from the axis labels
  pars$x <- paste(pars$type, pars$label, sep = "|")
  pars$x <- factor(pars$x, levels = unique(pars$x))
  dodge <- ggplot2::position_dodge(width = 0.8)
  g <- ggplot2::ggplot(pars, ggplot2::aes(x, estimate, fill = assessment)) +
    ggplot2::geom_col(position = dodge, width = 0.8) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = low, ymax = high),
                           position = dodge, width = 0.3) +
    ggplot2::facet_wrap(~ type, scales = "free") +
    ggplot2::scale_x_discrete(labels = function(x) sub("^[^|]*\\|", "", x)) +
    ggplot2::labs(x = NULL, y = "Estimate") +
    ggplot2::theme_bw() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 90, hjust = 1,
                                                       vjust = 0.5))
  if (length(fits) == 1) g <- g + ggplot2::theme(legend.position = "none")
  g
}


# ====================================================================
# Change in advice
# ====================================================================

# Recruitment, SSB and Fbar by year from a SAM fit
summary_table <- function(fit) {
  data.frame(Year = as.numeric(rownames(ssbtable(fit))),
             rec = rectable(fit)[, "Estimate"],
             ssb = ssbtable(fit)[, "Estimate"],
             fbar = fbartable(fit)[, "Estimate"])
}

# Median recruitment, SSB, Fbar and catch by year from a forecast
forecast_table <- function(forecast) {
  tab <- attr(forecast, "tab")
  data.frame(Year = as.numeric(rownames(tab)),
             rec = tab[, "rec:median"], ssb = tab[, "ssb:median"],
             fbar = tab[, "fbar:median"], catch = tab[, "catch:median"])
}

# Catch and F in the advice year and SSB the year after, from a forecast.
# The advice year is the third year of the forecast (last catch year,
# intermediate year, advice year, year after)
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

# Numbers, F, selectivity, stock weights and biomass at age in each year of
# a forecast (median of the simulations). The stock weights are those of
# the year when there are data, else the average over the years of the
# forecast (ave.years)
forecast_at_age <- function(forecast, label) {
  fit <- attr(forecast, "fit")
  args <- attr(forecast, "forecast_arguments")
  ages <- fit$conf$minAge:fit$conf$maxAge
  n_ages <- length(ages)
  sw <- fit$data$stockMeanWeight
  sw_ave <- colMeans(sw[rownames(sw) %in% args$ave.years, , drop = FALSE])
  # F states of the catch fleet: the F at age is the state given by the key
  key_f <- fit$conf$keyLogFsta[which(fit$data$fleetTypes == 0)[1], ]
  fbar_ages <- ages >= fit$conf$fbarRange[1] & ages <= fit$conf$fbarRange[2]
  do.call(rbind, lapply(forecast, function(x) {
    N <- exp(apply(x$sim[, 1:n_ages, drop = FALSE], 2, median))
    logF <- x$sim[, n_ages + key_f + 1, drop = FALSE]
    F <- ifelse(key_f < 0, 0, apply(exp(logF), 2, median))
    year <- as.character(x$year)
    w <- if (year %in% rownames(sw)) sw[year, ] else sw_ave
    data.frame(assessment = label, Year = x$year, Age = ages, N = N, F = F,
               selectivity = F / mean(F[fbar_ages]), stock_weight = w,
               biomass = N * w)
  }))
}
