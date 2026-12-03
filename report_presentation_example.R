# ====================================================================
# Report: presentation (EXAMPLE)
#
# EXAMPLE presentation of the figures and tables of the template, as a
# PowerPoint file made with officer and flextable. The slides must be
# changed for the stock: add, remove or reorder the add_*() calls below
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: model/assessment/fit.rds, output/assessment, output/qc,
#         output/diagnostic_std, output/diagnostic_ext, report/assessment,
#         report/change_in_advice
# After:  report_presentation_example.pptx (report/presentation)

# officer and flextable only need R, so the presentation is also made in
# the ICES workflow

library(TAF)
library(officer)
library(flextable)

mkdir("report/presentation")

out <- "output/assessment"
std <- "output/diagnostic_std"
ext <- "output/diagnostic_ext"
cia <- "report/change_in_advice"


# ====================================================================
# Functions
# ====================================================================

# Size of a png file in pixels, from its header
png_size <- function(file) {
  con <- file(file, "rb")
  on.exit(close(con))
  header <- readBin(con, "raw", 24)
  to_int <- function(x) sum(as.integer(x) * 256^(3:0))
  c(width = to_int(header[17:20]), height = to_int(header[21:24]))
}

# Image placed in a box (inches), as large as the box allows with the
# aspect ratio of the png, centred
add_image <- function(pres, file, left, top, width, height) {
  size <- png_size(file)
  scale <- min(width / size[["width"]], height / size[["height"]])
  w <- size[["width"]] * scale
  h <- size[["height"]] * scale
  ph_with(pres, external_img(file, width = w, height = h),
          location = ph_location(left = left + (width - w) / 2,
                                 top = top + (height - h) / 2,
                                 width = w, height = h))
}

# Slide with a title only, to put a figure or a table under
add_slide_title <- function(pres, title) {
  pres <- add_slide(pres, layout = "Title Only", master = "Office Theme")
  ph_with(pres, title, location = ph_location_type(type = "title"))
}

# Title slide, and a slide that starts a section
add_title <- function(pres, title, subtitle) {
  pres <- add_slide(pres, layout = "Title Slide", master = "Office Theme")
  pres <- ph_with(pres, title, location = ph_location_type(type = "ctrTitle"))
  ph_with(pres, subtitle, location = ph_location_type(type = "subTitle"))
}
add_section <- function(pres, title) {
  pres <- add_slide(pres, layout = "Section Header", master = "Office Theme")
  ph_with(pres, title, location = ph_location_type(type = "title"))
}

# Slide with one figure, when the file exists
add_figure <- function(pres, title, file) {
  if (!file.exists(file)) return(pres)
  pres <- add_slide_title(pres, title)
  add_image(pres, file, left = 0.4, top = 1.4, width = 9.2, height = 5.9)
}

# Slide with several figures in a grid
add_grid <- function(pres, title, files, ncol = 3) {
  files <- files[file.exists(files)]
  if (length(files) == 0) return(pres)
  ncol <- min(ncol, length(files))
  nrow <- ceiling(length(files) / ncol)
  pres <- add_slide_title(pres, title)
  w <- 9.2 / ncol
  h <- 5.9 / nrow
  for (i in seq_along(files)) {
    pres <- add_image(pres, files[i], left = 0.4 + w * ((i - 1) %% ncol),
                      top = 1.4 + h * ((i - 1) %/% ncol), width = w, height = h)
  }
  pres
}

# Slide with a table: a data frame, or a flextable already formatted
add_table <- function(pres, title, x, fontsize = 10) {
  pres <- add_slide_title(pres, title)
  if (!inherits(x, "flextable")) {
    x <- autofit(fontsize(flextable(x), size = fontsize, part = "all"))
  }
  ph_with(pres, x, location = ph_location(left = 0.4, top = 1.4))
}


# ====================================================================
# Tests
# ====================================================================

# Checks of the model and the upload files, shown on the second slide: one
# row per test with the result and the status (OK, WARNING or NOT CHECKED)

# Limit of the largest absolute gradient of the fixed parameters at the
# optimum
max_gradient <- 1e-3

tests <- data.frame(group = character(), test = character(),
                    result = character(), status = character())
add_test <- function(group, test, result, ok) {
  status <- if (is.na(ok)) "NOT CHECKED" else if (isTRUE(ok)) "OK" else "WARNING"
  tests[nrow(tests) + 1, ] <<- list(group, test, as.character(result), status)
}

# Model: convergence, gradient and Hessian
fit <- readRDS("model/assessment/fit.rds")
add_test("Model", "SAM converged", fit$opt$message, fit$opt$convergence == 0)
grad <- max(abs(fit$sdrep$gradient.fixed))
add_test("Model", paste("Largest gradient below", max_gradient),
         signif(grad, 3), grad < max_gradient)
add_test("Model", "Hessian positive definite", fit$sdrep$pdHess,
         fit$sdrep$pdHess)

# Model stability: the jitter refits reach the same optimum as the fit
# (largest change in log-likelihood below 1e-3, from SAM's jitter summary
# in output_diagnostic_std.R). Not checked when the jitter was not run
# (run_jitter in model_assessment_SAM.R)
jitter_file <- "output/diagnostic_std/convergence_jitter.csv"
if (file.exists(jitter_file)) {
  jitter <- read.taf(jitter_file)
  loglik_delta <- jitter$max_abs_delta[jitter$quantity == "logLik"]
  add_test("Model", "Jitter refits reach the same optimum",
           paste("largest change in log-likelihood", signif(loglik_delta, 3)),
           loglik_delta < 1e-3)
} else {
  add_test("Model", "Jitter refits reach the same optimum",
           "jitter not run (run_jitter = FALSE)", NA)
}

# Upload files: the files pass the checks ICES runs when they are
# uploaded (DATSU, from output_qc.R), so they are ready to be sent. One
# test per record type (SAG: AA stock information, AF summary by year).
# The failed checks are in output/qc/datsu_failures.csv
datsu <- read.taf("output/qc/datsu_checks.csv")
records <- c(AA = "stock information", AF = "summary by year")
for (i in seq_len(nrow(datsu))) {
  record <- if (is.na(datsu$record[i])) "" else
    paste0(", ", records[datsu$record[i]], " (", datsu$record[i], ")")
  add_test("Upload files", paste0(datsu$upload[i],
                                  " file passes the ICES upload checks", record),
           datsu$status[i],
           if (grepl("^not checked", datsu$status[i])) NA
           else datsu$status[i] == "passed")
}


# ====================================================================
# Slides
# ====================================================================

pres <- read_pptx()

pres <- add_title(pres, "Example: SAM assessment",
                  paste0("Example presentation of the figures and tables from ",
                         "the TAF analysis. Change the slides for the stock"))

# Tests, with the status coloured
names(tests) <- c("Group", "Test", "Result", "Status")
colours <- c(OK = "#1a7f37", WARNING = "#cf222e", "NOT CHECKED" = "#6e7781")
ft <- flextable(tests)
for (s in names(colours)) {
  ft <- color(ft, i = which(tests$Status == s), j = "Status", color = colours[[s]])
}
ft <- bold(ft, j = "Status")
ft <- width(fontsize(ft, size = 10, part = "all"), j = 1:4,
            width = c(1.1, 3.6, 3.1, 1.2))
pres <- add_table(pres, "Tests", ft)

# Assessment: stock summary and F at age
pres <- add_section(pres, "Assessment")
pres <- add_figure(pres, "Stock summary", "report/assessment/stock_summary.png")
pres <- add_figure(pres, "F at age", file.path(ext, "model_partial_f.png"))

# Standard diagnostics (output_diagnostic_std.R), in its four parts
round_table <- function(x) {
  x[sapply(x, is.numeric)] <- lapply(x[sapply(x, is.numeric)], signif, digits = 3)
  x
}

# 1. Convergence and model stability
pres <- add_section(pres, "Convergence and model stability")
pres <- add_table(pres, "Convergence",
                  round_table(read.taf(file.path(std, "convergence.csv"))))
jitter_file <- file.path(std, "convergence_jitter.csv")
if (file.exists(jitter_file)) {
  pres <- add_table(pres, "Jitter: refits from random starting values",
                    round_table(read.taf(jitter_file)))
}

# 2. Plausibility
pres <- add_section(pres, "Plausibility")
pres <- add_figure(pres, "Parameters, previous and current assessment",
                   file.path(std, "plausibility_parameters.png"))
pres <- add_figure(pres, "Selectivity", file.path(std, "plausibility_selectivity.png"))

# 3. Goodness of fit: residual analysis
pres <- add_section(pres, "Goodness of fit")
pres <- add_grid(pres, "Fit to the data",
                 dir(std, pattern = "^fit_fleet_.*\\.png$", full.names = TRUE))
pres <- add_figure(pres, "One-observation-ahead residuals",
                   file.path(std, "fit_residuals.png"))
pres <- add_figure(pres, "Process residuals", file.path(std, "fit_process_residuals.png"))

# 4. Retrospective pattern analysis
pres <- add_section(pres, "Retrospective pattern")
pres <- add_figure(pres, "Retrospective analysis", "report/assessment/retro.png")
pres <- add_table(pres, "Mohn's rho",
                  round_table(read.taf(file.path(std, "retro_mohns_rho.csv"))))
pres <- add_figure(pres, "Parameters of the retrospective peels",
                   file.path(std, "retro_parameters.png"))

# Forecast: the change from last year's to this year's
pres <- add_section(pres, "Forecast: previous and current")
change <- read.taf(file.path(out, "change_in_advice.csv"))
change[sapply(change, is.numeric)] <- lapply(change[sapply(change, is.numeric)],
                                             signif, digits = 4)
pres <- add_table(pres, "Change in advice", change)
pres <- add_figure(pres, "Stock summary, previous and current",
                   file.path(out, "change_stock_summary.png"))
pres <- add_figure(pres, "Forecast assumptions", file.path(cia, "forecast_assumptions.png"))
pres <- add_figure(pres, "Stock weights in the forecast", file.path(cia, "stock_weights.png"))
pres <- add_figure(pres, "Selectivity in the forecast", file.path(cia, "selectivity.png"))
pres <- add_figure(pres, "Stock numbers in the forecast", file.path(cia, "natage.png"))
pres <- add_figure(pres, "Stock biomass in the forecast", file.path(cia, "biomass_at_age.png"))

print(pres, target = "report/presentation/report_presentation_example.pptx")
