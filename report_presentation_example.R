# ====================================================================
# Report: presentation (EXAMPLE)
#
# EXAMPLE presentation of the figures and tables of the template, as a
# PowerPoint file made with officer and flextable. The slides must be
# changed for the stock: add, remove or reorder the add_*() calls below
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: output/assessment, report/assessment, report/change_in_advice,
#         report/tests/tests.csv
# After:  report_presentation_example.pptx (report/presentation)

# officer and flextable only need R, so the presentation is also made in
# the ICES workflow

library(TAF)
library(officer)
library(flextable)

mkdir("report/presentation")

out <- "output/assessment"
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
# Slides
# ====================================================================

pres <- read_pptx()

# The commit that was run: short hash, author and time, from git. In the
# ICES workflow the repository is owned by another user than the one
# running the scripts, so git is told to trust it (safe.directory)
commit <- suppressWarnings(tryCatch(
  system2("git", c("-c", "safe.directory='*'", "log", "-1",
                   "--date=format:'%Y-%m-%d %H:%M'",
                   "--format='%h by %an, %cd'"),
          stdout = TRUE, stderr = FALSE),
  error = function(e) character(0)))
# If git is not available, the workflow still gives the commit hash
commit <- if (length(commit) == 1 && nzchar(commit)) {
  paste("Commit", commit)
} else if (nzchar(Sys.getenv("GITHUB_SHA"))) {
  paste("Commit", substr(Sys.getenv("GITHUB_SHA"), 1, 7))
} else {
  "Commit: not available"
}

pres <- add_title(pres, "Example: SAM assessment",
                  paste0("Example presentation of the figures and tables from ",
                         "the TAF analysis. Change the slides for the stock\n\n",
                         commit))

# Tests, with the status coloured
tests <- read.taf("report/tests/tests.csv")
names(tests) <- c("Group", "Test", "Result", "Status")
colours <- c(OK = "#1a7f37", WARNING = "#cf222e", "NOT CHECKED" = "#6e7781",
             "N/A" = "#6e7781")
ft <- flextable(tests)
for (s in names(colours)) {
  ft <- color(ft, i = which(tests$Status == s), j = "Status", color = colours[[s]])
}
ft <- bold(ft, j = "Status")
ft <- width(fontsize(ft, size = 10, part = "all"), j = 1:4,
            width = c(1.1, 3.6, 3.1, 1.2))
pres <- add_table(pres, "Tests", ft)

# Data: all input data on one slide
pres <- add_section(pres, "Data")
pres <- add_grid(pres, "Input data",
                 c(file.path(out, c("data_catch_numbers_bubbles.png",
                                    "data_catch_weight.png", "data_landings_weight.png",
                                    "data_discards_weight.png", "data_stock_weight.png",
                                    "data_landings_fraction.png", "data_maturity.png",
                                    "data_natural_mortality.png", "data_prop_f.png",
                                    "data_prop_m.png")),
                   grep("consistency", invert = TRUE, value = TRUE,
                        dir(out, pattern = "^data_survey_.*\\.png$", full.names = TRUE))),
                 ncol = 4)
pres <- add_grid(pres, "Survey internal consistency",
                 dir(out, pattern = "^data_survey_consistency_.*\\.png$",
                     full.names = TRUE))

# Assessment
pres <- add_section(pres, "Assessment")
pres <- add_figure(pres, "Stock summary", "report/assessment/stock_summary.png")
pres <- add_figure(pres, "F at age", file.path(out, "model_partial_f.png"))
pres <- add_figure(pres, "Parameters, previous and current",
                   file.path(out, "change_parameters.png"))
pres <- add_grid(pres, "Fit to the data",
                 dir(out, pattern = "^model_fit_.*\\.png$", full.names = TRUE))

# Diagnostics
pres <- add_section(pres, "Diagnostics")
pres <- add_figure(pres, "Retrospective analysis", "report/assessment/retro.png")
pres <- add_figure(pres, "Leave-one-out", "report/assessment/leaveout.png")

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
