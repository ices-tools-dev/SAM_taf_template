# YEAR_stock.code_assessment

WORKING GROUP (ACRONYM), stock name (stock.code)

This repository is a TAF (Transparent Assessment Framework) assessment of
the stock with SAM (State-space Assessment Model), made from the
[SAM TAF template](https://github.com/ices-tools-dev/SAM_taf_template).
Replace the title and the line above with the assessment year, the stock
code, the working group and the stock name.

The template is built step by step. It now has the data, model
(assessment and forecast) and output steps; the report step follows.

## Results pages

Pages with the figures and a description of how to read them, made by
`report_pages_SAM.R`:

- [Stock summary](https://github.com/ices-tools-dev/SAM_taf_template/blob/taf-docker-results/taf-results/report/pages/stock_summary.md)
- [Standard diagnostics](https://github.com/ices-tools-dev/SAM_taf_template/blob/taf-docker-results/taf-results/report/pages/diagnostic_std.md)
- [Extra diagnostics](https://github.com/ices-tools-dev/SAM_taf_template/blob/taf-docker-results/taf-results/report/pages/diagnostic_ext.md)

The links go to the `taf-docker-results` branch, where the ICES workflow
writes its results, so they show the last run of the workflow and work
after it has run once. In a local run the pages are in `report/pages`.
In a copy of the template, change `ices-tools-dev/SAM_taf_template` in
the links to the new repository.

## Using your own data

1. Put the stock's Lowestoft files in `boot/initial/data/sam_data`, named
   `cn.dat`, `cw.dat`, ..., `survey.dat`, see the README there.
2. Put the stock's model configuration, `model.cfg` written with
   `saveConf()`, in `boot/initial/data/sam_config`, see the README there.
3. Put the stock's reference points, TACs, forecast settings and stock
   information, `reference_points.csv`, `tac.csv`, `forecast_settings.csv`
   and `stock_info.csv`, in `boot/initial/data/advice_config`, see the
   README there.
4. Put last year's assessment, `fit_old.rds` and `forecast_old.rds`, in
   `boot/initial/data/previous_assessment`, see the README there.
5. Update the `sam_data`, `sam_config`, `advice_config` and
   `previous_assessment` entries in `boot/DATA.bib`: working group, year
   (the assessment year), period (the first and last year of the data) and
   title.
6. Set `run_example <- FALSE` in `config.R`, so all scripts use the
   stock's own folders instead of the `*_example` folders.

## Flow

``` mermaid
flowchart TD
  A[("<b>boot/initial/data</b><br/>sam_data, sam_config, advice_config,<br/>previous_assessment")]
  B[("<b>boot/data</b>")]
  P0("taf.boot()")
  S1("data_SAM.R")
  M1("model_assessment_SAM.R")
  M2("model_forecast_SAM.R")
  O1("output_assessment_SAM.R,<br/>output_diagnostic_std.R,<br/>output_diagnostic_ext.R,<br/>output_forecast_SAM.R,<br/>output_change_in_advice_SAM.R")
  O3("output_FLStock_SAM.R,<br/>output_SAG_SAM.R,<br/>output_ASD_SAM.R,<br/>output_qc.R")
  C[("<b>data</b><br/>input tables (csv), data.stock.rds")]
  D[("<b>model</b><br/>SAM fit, diagnostic runs<br/>(jitter, residuals,<br/>retrospective, leave-one-out),<br/>forecast")]
  E[("<b>output</b><br/>data, model and forecast<br/>tables and figures,<br/>diagnostics, FLStock,<br/>SAG and ASD upload files<br/>and their DATSU checks,<br/>change in advice")]
  R1("report_assessment_SAM.R,<br/>report_forecast_SAM.R,<br/>report_change_in_advice_SAM.R,<br/>report_tests_SAM.R")
  R2("report_presentation_example.R")
  F[("<b>report</b><br/>report tables and figures,<br/>tests, presentation")]
  A --> P0 --> B --> S1 --> C --> M1 --> M2 --> D --> O1 --> O3 --> E --> R1 --> R2 --> F
  D --> R1
  C -.-> R1
  B -.-> O1
  B -.-> O3
  B -.-> M1
  B -.-> M2
  classDef boot fill:#cfd6e0,stroke:#8a96a8,color:#1f2933
  classDef data fill:#bcd4f0,stroke:#6f95c4,color:#1f2933
  classDef model fill:#b6e0d6,stroke:#5fa596,color:#1f2933
  classDef output fill:#c8e6b5,stroke:#7cad62,color:#1f2933
  classDef report fill:#f0dcb4,stroke:#c49a52,color:#1f2933
  class A,B boot
  class C data
  class D model
  class E output
  class F report
```

Cylinders are data (folder names in bold), rounded boxes are the scripts
that read and write them. `data.R` runs `data_SAM.R`;
`model.R` runs `model_assessment_SAM.R` and then `model_forecast_SAM.R`;
`output.R` runs `output_assessment_SAM.R`, `output_diagnostic_std.R`,
`output_diagnostic_ext.R`, `output_forecast_SAM.R`,
`output_change_in_advice_SAM.R`, `output_FLStock_SAM.R`,
`output_SAG_SAM.R`, `output_ASD_SAM.R` and `output_qc.R`; `report.R` runs
`report_assessment_SAM.R`, `report_forecast_SAM.R`,
`report_change_in_advice_SAM.R` and `report_tests_SAM.R`, and then
`report_presentation_example.R`.

## Running

``` r
library(TAF)
install.packages(deps(installed = FALSE),
                 repos = c("https://fishfollower.r-universe.dev",
                           "https://ices-tools-prod.r-universe.dev",
                           "https://flr.r-universe.dev",
                           "https://cloud.r-project.org"))
taf.boot()
source.all()
```

This installs the R packages that the scripts use and that are missing,
from CRAN or the r-universes above, copies the data to `boot/data` and runs
the scripts.

## Scripts

### data_SAM.R

Reads each data source in `boot/data/sam_data` with `read.ices()`, one line
per file: catch (`cn`, `cw`, `dw`, `lw`, `lf`), biology (`sw`, `mo`, `nm`,
`pf`, `pm`) and surveys (`survey`). It then sets up the SAM data object
`data.stock.rds` and writes the data as TAF tables (`catage.csv`,
`wcatch.csv`, `wstock.csv`, `survey_<name>.csv` and so on) to `data`.

The template only reads the data. Add the processing the stock needs (plus group, SOP correction,
splitting a survey, weights) after the data source it changes.

### data_qc.R

Checks that `boot/DATA.bib` describes the data that are used. For each
entry it checks that:

- the entry is found in `boot/data`
- the period in `DATA.bib` is the range of years in the files
- the year in `DATA.bib` is the assessment year (the year after the last
  year of catch data)

Problems are given as warnings and written to `data/data_qc.csv`; they do
not stop the run. `data.R` does not run it yet: add `source("data_qc.R")`
to `data.R` to use it.

### model_assessment_SAM.R

Fits SAM to `data/data.stock.rds` with a ready-made model configuration,
`model.cfg` in `boot/data/sam_config`, read with `loadConf()`. It
stops when the model has not converged. Then it runs the diagnostics:

- jitter: the model refitted 10 times from starting values changed at
  random (`jitter.rds`). It takes time, so it only runs when `run_jitter`
  is `TRUE` (`FALSE` by default)
- one-observation-ahead residuals (`residuals.rds`)
- process residuals (`procres.rds`)
- retrospective analysis (`retro_fit.rds`): each peel removes the last 1 to
  5 years of each fleet, counted from that fleet's own last year. Fleets
  that ended before the recent years (e.g. a discontinued survey) can be
  listed in `retro_keep_fleets` to keep all their data
- leave-one-out, one survey fleet left out at a time (`leaveoneout.rds`)

The fit and the diagnostics are written to `model/assessment`. Their
figures and tables are made in `output_diagnostic_std.R` and
`output_diagnostic_ext.R`.

### model_forecast_SAM.R

Runs the short-term forecast with `forecast()`, following the ICES MSY
approach. The reference points, TACs and forecast settings are read from
`boot/data/advice_config`. The years are counted from the last year of
catch data:

- intermediate year: status quo F (Fsq), or the TAC when the catch at Fsq
  is higher than the TAC
- advice year: one forecast per catch scenario: MSY approach, Fmsy, the
  FMSY ranges (when given), F = 0, Fpa, Flim, F as in the intermediate year,
  and SSB at Blim, Bpa and MSY Btrigger (when they can be reached)

The settings (number of simulations, years averaged, recruitment years, F
range, seed) are read from `forecast_settings.csv`. The scenarios are written to
`forecast.RData`, and a range of F values in the advice year to
`forecast_F_range.RData`, in `model/forecast`.

### output_assessment_SAM.R

Writes the tables of the SAM fit to `output/assessment`: the summary by
year (recruitment, SSB, Fbar and catch with confidence intervals), numbers
and F at age, parameters and log-likelihood (`model_*.csv`). The figures
of the data and the fit are made in `output_diagnostic_std.R` and
`output_diagnostic_ext.R`.

### output_diagnostic_std.R

Tables and figures of the diagnostics every assessment must have, from the
diagnostic runs of `model_assessment_SAM.R`, written to
`output/diagnostic_std`. The file names start with the part they belong to:

1. Convergence and model stability (`convergence_`): convergence, the
   largest gradient, the Hessian, log-likelihood and AIC; and the jitter
   refits (when run), which should all reach the same optimum (log-likelihood) and
   give the same SSB, Fbar and recruitment
2. Plausibility (`plausibility_`): the parameter estimates with confidence
   intervals, survey catchability, the SD of log recruitment, log SSB and
   log Fbar, the selectivity (F/Fbar at age) by year and stock-recruitment
3. Goodness of fit, residual analysis (`fit_`): the fit to each fleet
   (`fit_fleet_`),
   one-observation-ahead residuals, process residuals, and the correlation
   between the ages of each fleet as estimated by the model and from the
   residuals
4. Retrospective pattern analysis (`retro_`): the retrospective analysis
   with Mohn's rho, the parameters of the peels, and the parameters of this
   year's and last year's assessment (`fit_old.rds` in
   `boot/data/previous_assessment`)

### output_diagnostic_ext.R

Figures of the input data and the SAM fit that are not part of the
standard diagnostics, to be changed for the stock, written to
`output/diagnostic_ext`. Each figure has a comment in the script on what
to look for. The file names start with the group they belong to:

- `data_`: the years with data for each fleet (`data_overview.png`), each
  data source by age over the years (catch numbers, catch, landings and
  discards weights, stock weights, landings fraction, maturity, natural
  mortality, proportion of F and M before spawning, one figure per survey),
  the catch numbers at age as bubbles along the cohorts, and the internal
  consistency of each survey with more than one age (log index of one age
  against the other ages of the same cohort)
- `model_`: SSB, Fbar, recruitment, catch and total biomass, F at age
  (partial F), recruits per spawner (ln(R/SSB)) and leave-one-out, one
  survey fleet left out at a time

A diagnostic that needs new model runs is run in `model_assessment_SAM.R`.
Forecast diagnostics are not included yet.

### output_forecast_SAM.R

Writes the `forecast_` tables and figures to `output/assessment`: one table
per scenario, the catch options table of the advice
(`forecast_catch_options.csv`), the probability of SSB below Blim and the F
range; figures of the first scenario (the basis of the advice) and of the
catch and SSB against F. Blim and the TAC are read from
`boot/data/advice_config`.

### output_change_in_advice_SAM.R

Compares this year's assessment and advice with last year's, `fit_old.rds`
and `forecast_old.rds` from `boot/data/previous_assessment`, and writes the
`change_` tables and figures to `output/assessment`:

- `change_stock_summary.csv`: recruitment, SSB and Fbar by year in both
  assessments, and the change in %
- `change_forecast.csv`: the forecasts of the basis of the advice in the
  years they share (last year's advice year is this year's intermediate
  year)
- `change_in_advice.csv`: catch and F in the advice year and SSB the year
  after, last year and this year, and the change in %
- `change_stock_summary.png` (SSB, recruitment and Fbar) and
  `change_forecast.png`: both assessments in the same figure

### config.R

Settings shared by the scripts, set in one place: `run_example`. `TRUE`
runs the template on the example data (North Sea cod) in the `*_example`
folders of `boot/data`; `FALSE` uses the stock's own folders (`sam_data`,
`sam_config`, `advice_config`, `previous_assessment`). The scripts that
need it source the file at the top.

### utilities.R

The functions used by the model, output and report scripts: `save_png()`,
the data and model figures (`plot_at_age()`, `plot_by_age()`,
`plot_catch_bubbles()`, `plot_internal_consistency()`, `plot_sd_log()`,
`plot_rec_per_ssb()`, `plot_selectivity()`), the parameter table and
figure (`sam_parameters()`, `plot_sam_parameters()`) and the tables of the
change in advice. The scripts that use them source the file at the top.

### output_FLStock_SAM.R

Converts the SAM fit to FLStock objects (FLR) with `FLfse::SAM2FLStock()`:
one with the model estimates and one with the input data (observed
catches). They are saved in `output/FLStock`. The units of the slots are
set in the script.

### output_SAG_SAM.R

Writes the upload file for the Stock Assessment Graphs database (SAG),
`output/sag/<stock>_sag_upload.csv`: the stock information and reference
points from `boot/data/advice_config`, and recruitment, SSB, total biomass,
Fbar and catches by year. The file is written, not uploaded.

### output_ASD_SAM.R

Writes the catch scenario table for the Advice and Scenarios Database
(ASD), `output/asd/<stock>_asd_upload.xml`, from
`forecast_catch_options.csv`. The labels and notes of the table must be completed before it is uploaded.

### output_qc.R

Checks the SAG and ASD upload files against the DATSU checks, the checks
ICES runs when the files are uploaded, with `icesDatsuQC::runQCChecks()`.
The checks run locally: only the check definitions are downloaded from
DATSU, no data are sent. Writes `output/qc/datsu_checks.csv` (one row per
record type: passed, the number failed, or not checked and why) and
`output/qc/datsu_failures.csv` (the failed checks). ASD has no DATSU
dataset yet, so it is not checked.

### report_assessment_SAM.R

Writes the tables of the fit rounded for the report to `report/assessment`
(`summary.csv`, `natage.csv`, `fatage.csv`, `parameters.csv`), and the
figures that combine the model results: the stock summary (catch,
recruitment, Fbar and SSB), the retrospective analysis with Mohn's rho
(lag 1 for recruitment and Fbar, lag 0 for SSB), the leave-one-out runs and
the proportion at age of the total biomass and of SSB (SSB corrected for
the natural and fishing mortality before spawning).

### report_forecast_SAM.R

Writes the catch options table rounded for the report, and the
assumptions of the intermediate year, to `report/forecast`.

### report_change_in_advice_SAM.R

Writes the figures of the change from last year's forecast of the basis of
the advice to this year's to `report/change_in_advice`: the forecast
assumptions (SSB, Fbar, catch and recruitment), and the stock weights,
selectivity, numbers and biomass at age in the years of the forecasts, with
the ratio current / previous of the numbers and biomass.

### report_tests_SAM.R

Writes `report/tests/tests.csv`: one row per test with the result and the
status (OK, WARNING or NOT CHECKED). The tests are: SAM converged, the
largest gradient, the Hessian and the jitter refits (from
`output_diagnostic_std.R`; NOT CHECKED when the jitter is not run); and whether the SAG and ASD upload files pass
the checks ICES runs when they are uploaded (DATSU, from `output_qc.R`), so
they are ready to be sent. The limits are set at the top of the script.

### report_presentation_example.R

An example PowerPoint presentation of the figures and tables in
`output` and `report`, made with officer and flextable, to be changed for
the stock: the tests on the second slide; the stock summary and F at age;
the standard diagnostics of `output_diagnostic_std.R` in its four parts
(convergence and model stability, plausibility, goodness of fit,
retrospective pattern); and the forecast, as the change from last year's
to this year's. Written to
`report/presentation/report_presentation_example.pptx`. officer and
flextable only need R, so the presentation is also made in the ICES
workflow.

## Workflow

`.github/workflows/qc.yml` runs the ICES quality checks and the TAF
scripts on GitHub. It is started by hand under Actions.

## Software

- stockassessment, from <https://fishfollower.r-universe.dev>. Nielsen A,
  Berg CW (2014). Estimation of time-varying selectivity in stock
  assessments using state-space models. Fisheries Research 158: 96-101.
  <https://doi.org/10.1016/j.fishres.2014.01.014>
- ggplot2, for the parameter figures. Wickham H (2016). ggplot2: Elegant
  Graphics for Data Analysis. Springer-Verlag New York.
- officer and flextable, for the presentation.
- icesDatsuQC and icesDatsu, for the DATSU checks of the upload files.
