# ====================================================================
# Pages: example figures with a description
#
# Three Markdown pages in misc that show the figures with a description of
# what each one means and how to read it:
#   - stock_summary.md: the stock summary from report_assessment_SAM.R
#   - diagnostic_std.md: the standard diagnostics (output_diagnostic_std.R)
#   - diagnostic_ext.md: the extra diagnostics (output_diagnostic_ext.R)
#   - change_in_advice.md: the change in advice from last year
#     (output_change_in_advice_SAM.R, report_change_in_advice_SAM.R)
# The pages are static documentation of the template: the figures are
# copied to misc/figures from a local run, and committed with the pages.
# This script is not part of the TAF analysis. To update the pages, run the
# whole analysis locally (e.g. TAF::source.all()), then run this script
# from the root folder: source("misc/make_pages.R")
#
# Each figure lists the stocks at the workshop that look at the same data
# or results, in this or another layout (a figure or a table)
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: report/assessment, report/change_in_advice, output/assessment,
#         output/diagnostic_std, output/diagnostic_ext,
#         model/assessment/jitter.rds (when run)
# After:  stock_summary.md, diagnostic_std.md, diagnostic_ext.md,
#         change_in_advice.md (misc),
#         figures/ (misc)

library(TAF)

dir <- "misc"
unlink(file.path(dir, "figures"), recursive = TRUE)
mkdir(file.path(dir, "figures"))

std <- "output/diagnostic_std"
ext <- "output/diagnostic_ext"
cia <- "report/change_in_advice"

# Number of jitter refits, when the jitter was run
jitter_file <- "model/assessment/jitter.rds"
jitter_runs <- if (file.exists(jitter_file)) length(readRDS(jitter_file)) else NA

# Stocks at the workshop
her <- "NSS herring (her.27.1-24a514a)"
mac <- "NEA mackerel (mac.27.nea)"
had <- "North Sea haddock (had.27.46a20)"


# ====================================================================
# Functions
# ====================================================================

# The stocks that use a figure, as a line under it
# (character(0): none of them, NULL: no line)
used_by <- function(used) {
  if (is.null(used)) return(character(0))
  if (length(used) == 0) return(c("*Used by: none of the stocks at the workshop*", ""))
  c(paste0("*Used by: ", paste(used, collapse = ", "), "*"), "")
}

# A figure with a title and a description, when the file exists. The
# figure is copied to misc/figures/<folder>, and the path is relative to
# the page in misc
figure <- function(file, title, text, used = NULL) {
  if (!file.exists(file)) return(character(0))
  folder <- file.path(dir, "figures", basename(dirname(file)))
  mkdir(folder)
  file.copy(file, folder, overwrite = TRUE)
  link <- file.path("figures", basename(dirname(file)), basename(file))
  c(paste("###", title), "", paste0("![", title, "](", link, ")"), "",
    text, "", used_by(used))
}

# All figures in a folder that match a pattern (and not the exclude
# pattern), one after the other with the same description, titled with the
# part of the file name that varies
figures <- function(folder, pattern, title, text, exclude = NULL,
                    used = NULL) {
  files <- dir(folder, pattern = pattern, full.names = TRUE)
  if (!is.null(exclude)) files <- files[!grepl(exclude, basename(files))]
  unlist(lapply(files, function(f) {
    name <- sub(pattern, "\\1", basename(f))
    figure(f, paste0(title, ": ", name), text, used)
  }))
}

# A csv file as a Markdown table, with a title and a description, when the
# file exists. Numbers that are not whole numbers (e.g. years) are rounded
# to 3 significant digits
md_table <- function(file, title, text, rows = NULL, used = NULL) {
  if (!file.exists(file)) return(character(0))
  x <- read.taf(file, check.names = FALSE)
  if (!is.null(rows)) x <- x[rows(x), , drop = FALSE]
  decimal <- sapply(x, function(v) is.numeric(v) && any(v != round(v), na.rm = TRUE))
  x[decimal] <- lapply(x[decimal], signif, digits = 3)
  lines <- c(paste("|", paste(names(x), collapse = " | "), "|"),
             paste("|", paste(rep("---", ncol(x)), collapse = " | "), "|"),
             apply(x, 1, function(r) paste("|", paste(trimws(r), collapse = " | "), "|")))
  c(paste("###", title), "", lines, "", text, "", used_by(used))
}

# Note at the top of each page
note <- c(
  paste("> These pages are a suggestion from the workshop: an ensemble",
        "of figures and diagnostics used in several assessments."),
  ">",
  paste("> The figures are examples from a local run of the template on the",
        "example data (North Sea cod). They show what the assessors look at,",
        "even if the layout of their own figures differs. \"Used by\" lists",
        "the stocks at the workshop that look at the same data or results, in",
        "this or another layout (a figure or a table)."))

# Write a page: a title, the note, an introduction and the sections. A
# page without "Used by" lines gets only the first line of the note
write_page <- function(name, title, intro, ...) {
  sections <- c(...)
  page_note <- if (any(grepl("^\\*Used by", sections))) note else note[1]
  writeLines(c(paste("#", title), "", page_note, "", intro, "", sections),
             file.path(dir, paste0(name, ".md")))
}


# ====================================================================
# Stock summary
# ====================================================================

write_page(
  "stock_summary", "Stock summary",
  "The results of the SAM assessment, from report_assessment_SAM.R.",

  figure("report/assessment/stock_summary.png", "Catch, recruitment, Fbar and SSB",
         paste("The estimates by year with 95% confidence intervals. In the",
               "catch panel the points are the observed catch, and they should",
               "be within the confidence interval of the model catch. Look at",
               "the trends, and at how wide the confidence intervals are in the",
               "last years: the last years are the least certain."),
         used = c(her, mac, had)),

  md_table("report/assessment/summary.csv", "Summary of the last 10 years",
        paste("Recruitment, SSB, Fbar, total biomass and catch with 95%",
              "confidence intervals. The full table is in",
              "report/assessment/summary.csv."),
        rows = function(x) x$Year > max(x$Year) - 10,
         used = c(her, mac, had)),

  figure("report/assessment/prop_biomass_at_age.png", "Proportion of total biomass at age",
         paste("How the total biomass is spread over the ages. Strong year",
               "classes show as bands that move one age up each year. A stock",
               "that depends on few ages is more sensitive to a poor year class."),
         used = c(mac, had)),

  figure("report/assessment/prop_ssb_at_age.png", "Proportion of SSB at age",
         paste("How SSB is spread over the ages, corrected for the natural and",
               "fishing mortality before spawning. Look for whether SSB depends",
               "on young, newly mature fish or on many ages."),
         used = c(mac, had))
)


# ====================================================================
# Standard diagnostics
# ====================================================================

write_page(
  "diagnostic_std", "Standard diagnostics",
  paste("The diagnostics every assessment must have, from",
        "output_diagnostic_std.R, in four parts: convergence and model",
        "stability, plausibility, goodness of fit, and retrospective pattern."),

  "## 1. Convergence and model stability", "",

  md_table(file.path(std, "convergence.csv"), "Convergence",
        paste("The optimiser should have converged (converged TRUE, message",
              "'relative convergence'), the largest gradient of the parameters",
              "should be close to zero (below 1e-3), and the Hessian should be",
              "positive definite (pd_hessian TRUE). If not, the estimates and",
              "their uncertainty cannot be trusted. log(L), #par and AIC are",
              "used to compare configurations fitted to the same data."),
         used = c(her, mac, had)),

  md_table(file.path(std, "convergence_jitter.csv"),
           "Jitter: refits from random starting values",
           paste0("The model refitted ", jitter_runs, " times from starting ",
                  "values changed at random (jitter_runs and jitter_sd in ",
                  "model_assessment_SAM.R). The table is SAM's summary of the ",
                  "jitter, print(jit(fit)): for each parameter group, SSB, Fbar, ",
                  "recruitment, catch and the log-likelihood, the largest ",
                  "absolute difference between the refits and the fit. Small ",
                  "differences mean the refits reach the same optimum. ",
                  "Parameters that are not estimated in the configuration ",
                  "(e.g. logFScaleMSY, splinePenalty) are changed by the jitter ",
                  "but not used, and can be ignored."),
           used = c(her, had)),

  "## 2. Plausibility", "",

  figure(file.path(std, "plausibility_parameters.png"),
         "Parameters of this year's and last year's assessment",
         paste("The parameter estimates with 95% confidence intervals, by type,",
               "for this year's (current) and last year's (previous)",
               "assessment. Look for parameters with very wide intervals",
               "(poorly estimated; the configuration may have too many",
               "parameters), observation SDs that are very small (a fleet that",
               "dominates the fit) or very large (a fleet with little",
               "information), and catchabilities that do not change with age in",
               "a sensible way. Large changes from last year should be explained,",
               "e.g. by new data, revised data or a change in the configuration."),
         used = c(her, mac)),

  md_table(file.path(std, "plausibility_parameters.csv"), "All parameters",
           paste("This year's estimate of each parameter with its 95% confidence",
                 "interval, and last year's estimate. Parameters estimated on",
                 "the log scale are shown on the natural scale."),
         used = c(her, mac, had)),

  figure(file.path(std, "plausibility_selectivity.png"), "Selectivity",
         paste("F/Fbar at age by year. The pattern should be smooth and make",
               "sense for the fishery (e.g. increasing with age to a plateau).",
               "Abrupt changes from one year to the next can point to problems in",
               "the catch data or the configuration of F."),
         used = c(her, mac, had)),

  "## 3. Goodness of fit: residual analysis", "",

  figures(std, "^fit_fleet_(.*)\\.png$", "Fit to the data",
          paste("Observations (points) and the model predictions (lines) by",
                "age. The predictions should follow the observations without",
                "long runs above or below them. A systematic misfit in some",
                "years or ages means the model and the data do not agree."),
         used = c(her, mac, had)),

  figure(file.path(std, "fit_residuals.png"), "One-observation-ahead residuals",
         paste("The residuals by year and age for each fleet: the size of a",
               "bubble is the size of the residual, the colour its sign. They",
               "should look random: no trends, and no blocks of the same sign by",
               "year (year effects), by age, or along a cohort. Most should be",
               "between -2 and 2. One-observation-ahead residuals are used",
               "because ordinary residuals are not independent in a state-space",
               "model."),
         used = c(her, mac, had)),

  figure(file.path(std, "fit_process_residuals.png"), "Process residuals",
         paste("The residuals of the processes of N (survival) and F. Patterns",
               "mean the model needs large deviations in the processes to fit the",
               "data, e.g. unexplained mortality or a change in selectivity."),
         used = c(her, mac, had)),

  "## 4. Retrospective pattern analysis", "",

  figure("report/assessment/retro.png", "Retrospective analysis",
         paste("The assessment refitted with the last 1 to 5 years of data",
               "removed (peels). The peels should be close to the full run.",
               "When they consistently over- or underestimate the last year, the",
               "assessment has a retrospective pattern, measured by Mohn's rho",
               "(in the legends)."),
         used = c(her, mac, had)),

  md_table(file.path(std, "retro_mohns_rho.csv"), "Mohn's rho",
        paste("The mean relative difference between the last year of each peel",
              "and the full run (lag 0), or the year before (lag 1). As a rule",
              "of thumb (Hurtado-Ferro et al. 2015), values outside -0.15 to 0.20",
              "for long-lived species, or -0.22 to 0.30 for short-lived species,",
              "indicate a retrospective pattern."),
         used = c(her, mac, had)),

  figure(file.path(std, "retro_parameters.png"), "Parameters of the peels",
         paste("The parameters of the peels and the full run, labelled with the",
               "last data year. They should be stable when years are removed. A",
               "parameter that drifts with the peels is often the cause of a",
               "retrospective pattern."),
         used = c(mac))
)


# ====================================================================
# Extra diagnostics
# ====================================================================

write_page(
  "diagnostic_ext", "Extra diagnostics",
  paste("Figures of the input data and the SAM fit that are not part of the",
        "standard diagnostics, from output_diagnostic_ext.R."),

  "## Data", "",

  figure(file.path(ext, "data_overview.png"), "Data overview",
         paste("The years with data for each fleet. Look for gaps, fleets that",
               "start or end, and whether the catch and the surveys cover the",
               "same years. A survey in the assessment year shows as one year",
               "more than the catch."),
         used = c(had)),

  figure(file.path(ext, "data_catch_numbers.png"), "Catch numbers at age",
         paste("One line per age. Strong year classes show as peaks that move",
               "one age up each year. A sudden change in all ages at once is",
               "often a change in sampling or reporting rather than in the",
               "stock."),
         used = c(her, mac, had)),

  figure(file.path(ext, "data_catch_numbers_bubbles.png"), "Catch numbers at age, by cohort",
         paste("Bubbles with lines along the cohorts. Large bubbles that follow a",
               "cohort line are a strong year class tracked through the ages.",
               "Bubbles that are out of line with their cohort can be ageing or",
               "sampling errors."),
         used = c(her, mac, had)),

  figure(file.path(ext, "data_catch_weight.png"), "Catch mean weight at age",
         paste("Look for trends (e.g. lower growth), single years that stand out",
               "(often few samples), and ages where the weights cross."),
         used = c(mac, had)),
  figure(file.path(ext, "data_landings_weight.png"), "Landings mean weight at age",
         "As for the catch weights.",
         used = c(mac, had)),
  figure(file.path(ext, "data_discards_weight.png"), "Discards mean weight at age",
         "As for the catch weights.",
         used = c(mac, had)),
  figure(file.path(ext, "data_stock_weight.png"), "Stock mean weight at age",
         paste("As for the catch weights. The stock weights go into SSB, so a",
               "change in them changes SSB directly."),
         used = c(mac, had)),

  figure(file.path(ext, "data_landings_fraction.png"), "Landings fraction at age",
         paste("Landings / catch. Look for changes in discarding over time, e.g.",
               "after a change in regulations or minimum size. Values should be",
               "between 0 and 1."),
         used = c(mac, had)),

  figure(file.path(ext, "data_maturity.png"), "Proportion mature at age",
         paste("Whether maturity is constant or varies by year. A new maturity",
               "ogive changes SSB and the reference points."),
         used = c(her, mac, had)),
  figure(file.path(ext, "data_natural_mortality.png"), "Natural mortality at age",
         paste("Whether M is constant or varies by year. A change in M changes",
               "the scale of the stock."),
         used = c(mac, had)),
  figure(file.path(ext, "data_prop_f.png"), "Proportion of F before spawning",
         "The part of the fishing mortality before spawning, used in SSB.",
         used = c(mac)),
  figure(file.path(ext, "data_prop_m.png"), "Proportion of M before spawning",
         "The part of the natural mortality before spawning, used in SSB.",
         used = c(mac)),

  figures(ext, "^data_survey_(.*)\\.png$", "Survey index", exclude = "consistency",
          paste("The index by age over the years. Look for year classes that can",
                "be followed through the ages, and years where all ages are high",
                "or low (year effects)."),
         used = c(her, mac, had)),

  figures(ext, "^data_survey_consistency_(.*)\\.png$", "Survey internal consistency",
          paste("The log index of each age against the other ages of the same",
                "cohort. The relations between neighbouring ages should be",
                "positive and tight. A survey with weak or no relation between",
                "ages tracks the cohorts poorly, and gives little information on",
                "the year class strength."),
         used = c(mac, had)),

  "## Model", "",

  figure(file.path(ext, "model_ssb.png"), "SSB, this year's and last year's assessment",
         paste("SSB of both assessments, with the 95% confidence interval of",
               "this year's. Look at how much the estimates have changed from",
               "last year (revision), especially in the last years, and whether",
               "last year's estimates are within this year's confidence",
               "interval. Large revisions should be explained, e.g. by new data,",
               "revised data or a change in the configuration."),
         used = c(her)),
  figure(file.path(ext, "model_fbar.png"), "Fbar, this year's and last year's assessment",
         "As for SSB, for Fbar.",
         used = c(her)),
  figure(file.path(ext, "model_recruitment.png"),
         "Recruitment, this year's and last year's assessment",
         paste("As for SSB, for recruitment. The last years of recruitment are",
               "often revised the most, as they are estimated from few data."),
         used = c(her)),
  figure(file.path(ext, "model_catch.png"), "Catch, this year's and last year's assessment",
         paste("As for SSB, for the model catch. The points are the observed",
               "catch, which should be within the confidence interval."),
         used = character(0)),
  figure(file.path(ext, "model_tsb.png"),
         "Total biomass, this year's and last year's assessment",
         "As for SSB, for the total biomass.",
         used = character(0)),

  figure(file.path(ext, "model_sd_log_recruitment.png"), "SD of log(recruitment)",
         paste("The uncertainty of the estimates by year (on the log scale, about",
               "the CV). It is usually highest in the first and the last years.",
               "A sharp increase in the last years means the recent estimates",
               "are poorly determined by the data."),
         used = c(mac, had)),
  figure(file.path(ext, "model_sd_log_ssb.png"), "SD of log(SSB)",
         "As for recruitment, for SSB.",
         used = c(mac)),
  figure(file.path(ext, "model_sd_log_fbar.png"), "SD of log(Fbar)",
         "As for recruitment, for Fbar.",
         used = c(mac)),

  figure(file.path(ext, "model_stock_recruitment.png"), "Stock-recruitment",
         paste("Recruitment against SSB, labelled by year. Look for whether",
               "recruitment is lower at low SSB (impaired recruitment, relevant",
               "for Blim), and for periods with different productivity."),
         used = c(mac, had)),

  figure(file.path(ext, "model_partial_f.png"), "F at age",
         paste("F at age over the years. Which ages are fished hardest, and",
               "changes in the pattern over time (e.g. a change in the fishery or",
               "gear)."),
         used = c(her, mac, had)),

  figure(file.path(ext, "model_recruits_per_ssb.png"), "Recruits per spawner",
         paste("ln(R/SSB) by year. A trend in recruitment success that is not",
               "explained by SSB, e.g. a change in productivity, can mean the",
               "reference points no longer fit the stock."),
         used = c(mac, had)),

  figure(file.path(ext, "model_observation_correlation.png"),
         "Correlation between ages: model",
         paste("The correlation between the observations of the ages of each",
               "fleet, as estimated by the model, written in each cell (blue",
               "negative, red positive). With independent observations",
               "(obsCorStruct \"ID\") all correlations between ages are 0."),
         used = c(mac, had)),
  figure(file.path(ext, "model_residual_correlation.png"),
         "Correlation between ages: residuals",
         paste("The empirical correlation between the one-observation-ahead",
               "residuals of the ages of each fleet, from SAM's corplot(). It",
               "should look like the model correlation above. If the residuals are correlated where",
               "the model is not, consider another correlation structure of the",
               "observations (obsCorStruct in the configuration)."),
         used = c(mac)),

  figure(file.path(ext, "model_leaveout.png"), "Leave-one-out",
         paste("The model refitted with one survey left out at a time. A run that",
               "differs a lot from the others means the assessment depends",
               "strongly on that survey, or that the survey conflicts with the",
               "other data."),
         used = c(her, mac, had))
)


# ====================================================================
# Change in advice
# ====================================================================

write_page(
  "change_in_advice", "Change in advice",
  paste("The change from last year's forecast of the basis of the advice to",
        "this year's, from output_change_in_advice_SAM.R (tables) and",
        "report_change_in_advice_SAM.R (figures). Last year's advice year is",
        "this year's intermediate year, so the figures show how the",
        "assumptions for the same years have changed, and explain the change",
        "in the advice."),

  md_table("output/assessment/change_in_advice.csv", "Change in advice",
           paste("Catch and Fbar in the advice year, and SSB the year after,",
                 "from the basis of the advice of last year (previous) and this",
                 "year (current), with the change in %.")),

  md_table("output/assessment/change_forecast.csv",
           "Forecast of last year and this year",
           paste("Median recruitment, SSB, Fbar and catch in the years of both",
                 "forecasts, with the change in %. A large change in a year",
                 "both forecasts share points to the cause of the change in",
                 "the advice.")),

  figure(file.path(std, "plausibility_parameters.png"),
         "Parameters of this year's and last year's assessment",
         paste("The parameter estimates with 95% confidence intervals of both",
               "assessments (also in the standard diagnostics). A parameter",
               "that has changed, or whose uncertainty has changed, from one",
               "year to the next can explain a change in the assessment and in",
               "the advice.")),

  figure(file.path(cia, "forecast_assumptions.png"), "Forecast assumptions",
         paste("SSB, Fbar, catch and recruitment in the years of last year's",
               "and this year's forecast, by type of year (data year,",
               "intermediate year, advice year, year after). Look at which",
               "quantities have changed in the years both forecasts share, e.g.",
               "a lower SSB in the intermediate year or a different",
               "recruitment assumption.")),

  figure(file.path(cia, "stock_weights.png"), "Stock mean weight at age",
         paste("The stock weights at age used in the years of each forecast.",
               "Lower weights give a lower SSB and catch for the same numbers.")),

  figure(file.path(cia, "selectivity.png"), "Selectivity at age",
         paste("F/Fbar at age in the years of each forecast. A change in",
               "selectivity changes the catch for the same Fbar, and the yield",
               "per recruit.")),

  figure(file.path(cia, "natage.png"), "Stock numbers at age",
         paste("The numbers at age in the years of each forecast. Look for",
               "year classes that are estimated higher or lower than last year,",
               "which often explain most of the change in the advice.")),

  figure(file.path(cia, "natage_ratio.png"), "Stock numbers at age: ratio",
         paste("This year's numbers at age divided by last year's, in the years",
               "both forecasts share. Blue: higher this year, red: lower. A",
               "diagonal of the same colour is a year class that has been",
               "revised.")),

  figure(file.path(cia, "biomass_at_age.png"), "Stock biomass at age",
         paste("The biomass at age (numbers times stock weight) in the years of",
               "each forecast: the combined effect of the numbers and the",
               "weights.")),

  figure(file.path(cia, "biomass_at_age_ratio.png"), "Stock biomass at age: ratio",
         "As for the numbers at age, for the biomass at age.")
)
