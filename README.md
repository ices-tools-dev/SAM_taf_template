# YEAR_stock.code_assessment

WORKING GROUP (ACRONYM), stock name (stock.code)

This repository is a TAF (Transparent Assessment Framework) assessment of
the stock with SAM (State-space Assessment Model), made from the
[SAM TAF template](https://github.com/ices-tools-dev/SAM_taf_template).
Replace the title and the line above with the assessment year, the stock
code, the working group and the stock name.

The template is built step by step. It now has the data, model
(assessment and forecast) and output steps; the report step follows.

## Using your own data

1. Put the stock's Lowestoft files in `boot/initial/data/sam_data`, named
   `cn.dat`, `cw.dat`, ..., `survey.dat`, see the README there.
2. Put the stock's model configuration, `model.cfg` written with
   `saveConf()`, in `boot/initial/data/sam_config`, see the README there.
3. Put the stock's reference points and TACs, `reference_points.csv` and
   `tac.csv`, in `boot/initial/data/advice_config`, see the README there.
4. Put last year's assessment, `fit_old.rds` and `forecast_old.rds`, in
   `boot/initial/data/previous_assessment`, see the README there.
5. Update the `sam_data`, `sam_config`, `advice_config` and
   `previous_assessment` entries in `boot/DATA.bib`: working group, year
   (the assessment year), period (the first and last year of the data) and
   title.

## Flow

``` mermaid
flowchart TD
  A[("<b>boot/initial/data</b><br/>sam_data, sam_config, advice_config,<br/>previous_assessment")]
  B[("<b>boot/data</b>")]
  P0("taf.boot()")
  S1("data_SAM.R")
  S2("data_qc.R")
  M1("model_assessment_SAM.R")
  M2("model_forecast_SAM.R")
  O1("output_assessment_SAM.R,<br/>output_forecast_SAM.R,<br/>output_change_in_advice_SAM.R")
  O3("output_FLStock_SAM.R,<br/>output_SAG_SAM.R,<br/>output_ASD_SAM.R,<br/>output_qc.R")
  C[("<b>data</b><br/>input tables (csv), data.stock.rds,<br/>data_qc.csv")]
  D[("<b>model</b><br/>SAM fit, retrospective,<br/>leave-one-out, residuals,<br/>process residuals, forecast")]
  E[("<b>output</b><br/>data, model and forecast<br/>tables and figures, FLStock,<br/>SAG and ASD upload files<br/>and their DATSU checks,<br/>change in advice")]
  R1("report_assessment_SAM.R,<br/>report_forecast_SAM.R,<br/>report_change_in_advice_SAM.R,<br/>report_compare_github.R,<br/>report_tests_SAM.R")
  R2("report_presentation_example.R")
  F[("<b>report</b><br/>report tables and figures,<br/>tests, presentation")]
  A --> P0 --> B --> S1 --> C --> M1 --> M2 --> D --> O1 --> O3 --> E --> R1 --> R2 --> F
  D --> R1
  C -.-> R1
  B -.-> O1
  B -.-> O3
  C --> S2
  B -.-> S2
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
that read and write them. `data.R` runs `data_SAM.R` and then `data_qc.R`;
`model.R` runs `model_assessment_SAM.R` and then `model_forecast_SAM.R`;
`output.R` runs `output_assessment_SAM.R`, `output_forecast_SAM.R`,
`output_change_in_advice_SAM.R`, `output_FLStock_SAM.R`,
`output_SAG_SAM.R`, `output_ASD_SAM.R` and `output_qc.R`; `report.R` runs
`report_assessment_SAM.R`, `report_forecast_SAM.R`,
`report_change_in_advice_SAM.R`, `report_compare_github.R` and
`report_tests_SAM.R`, and then `report_presentation_example.R`.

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
not stop the run.

### model_assessment_SAM.R

Fits SAM to `data/data.stock.rds` with a ready-made model configuration,
`model.cfg` in `boot/data/sam_config`, read with `loadConf()`. It
stops when the model has not converged. Then it runs the diagnostics:

- retrospective analysis (`retro_fit.rds`): each peel removes the last 1 to
  5 years of each fleet, counted from that fleet's own last year. Fleets
  that ended before the recent years (e.g. a discontinued survey) can be
  listed in `retro_keep_fleets` to keep all their data
- leave-one-out, one survey fleet left out at a time (`leaveoneout.rds`)
- one-observation-ahead residuals (`residuals.rds`)
- process residuals (`procres.rds`)

The fit is written to `fit.rds`; all files go to `model/assessment`.

### model_forecast_SAM.R

Runs the short-term forecast with `forecast()`, following the ICES MSY
approach. The reference points and TACs are read from
`boot/data/advice_config`. The years are counted from the last year of
catch data:

- intermediate year: status quo F (Fsq), or the TAC when the catch at Fsq
  is higher than the TAC
- advice year: one forecast per catch scenario: MSY approach, Fmsy, the
  FMSY ranges (when given), F = 0, Fpa, Flim, F as in the intermediate year,
  and SSB at Blim, Bpa and MSY Btrigger (when they can be reached)

The settings (number of simulations, years averaged, recruitment years, F
range) are at the top of the script. The scenarios are written to
`forecast.RData`, and a range of F values in the advice year to
`forecast_F_range.RData`, in `model/forecast`.

### output_assessment_SAM.R

Writes tables (csv) and figures (png) of the data and the SAM fit with its
diagnostics to `output/assessment`. The file names start with the part they
belong to:

- `data_`: the years with data for each fleet (`data_overview.png`), each
  data source by age over the years (catch numbers, catch, landings and
  discards weights, stock weights, landings fraction, maturity, natural
  mortality, proportion of F and M before spawning, one figure per survey),
  the catch numbers at age as bubbles along the cohorts, and the internal
  consistency of each survey with more than one age (log index of one age
  against the next ages of the same cohort)
- `model_`: tables of the summary by year (recruitment, SSB, Fbar and
  catch with confidence intervals), numbers and F at age, parameters,
  log-likelihood, survey catchability and Mohn's rho; figures of SSB, Fbar,
  recruitment, catch, total biomass, stock-recruitment, the SD of log
  recruitment, log SSB and log Fbar, recruits per spawner (ln(R/SSB)), F at age (partial F), the
  selectivity (F/Fbar at age) by year, the fit to each fleet and the
  parameters; and the diagnostics: residuals, process residuals, the
  correlation between the ages of each fleet as estimated by the model and
  from the residuals, retrospective analysis, leave-one-out and the
  parameters of the retrospective peels

The figures are drawn with the plot functions of the stockassessment
package, except the parameter figures (`model_parameters.png`, and
`model_parameters_retro.png` for the retrospective peels): the
estimates with confidence intervals by type (catchability, observation and
process SD), labelled with the fleet and ages from the configuration.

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
- `change_stock_summary.png` (SSB, recruitment and Fbar),
  `change_parameters.png` and `change_forecast.png`: both assessments in
  the same figure

### utilities.R

The functions used by the output scripts: `save_png()`, the data and model
figures (`plot_at_age()`, `plot_by_age()`, `plot_catch_bubbles()`,
`plot_internal_consistency()`, `plot_sd_log()`, `plot_rec_per_ssb()`,
`plot_selectivity()`), the
parameter table and figure (`sam_parameters()`,
`plot_sam_parameters()`) and the tables of the change in advice. The
scripts that use them source the file at the top.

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

### report_compare_github.R

Compares the files of this run with the last run published on GitHub: the
results the ICES workflow (`.github/workflows/qc.yml`) writes to the
`taf-docker-results` branch, in the folder `taf-results`. When the workflow
runs, the branch still holds the previous run, so the comparison shows what
has changed since then; run locally, it shows whether the local run gives
the same results as the last run on GitHub. The csv files in `data`,
`model`, `output` and `report` are compared (numbers within a relative
tolerance of 1e-6, text identical), the other files only by whether they
exist in both. Writes `report/tests/github_comparison.csv`: identical,
different (and in which column), new (only in this run), missing (only on
GitHub) or not compared, for each file. The branch is downloaded as a zip
file; if it cannot be downloaded (e.g. the first run of the workflow), the
test shows "No earlier run on GitHub".

### report_tests_SAM.R

Writes `report/tests/tests.csv`: one row per test with the result and the
status (OK, WARNING, NOT CHECKED, or N/A when there is no earlier run on
GitHub). The tests are the data checks of
`data_qc.R` (one test for all DATA.bib entries); SAM converged, the largest
gradient and the Hessian; and whether the SAG and ASD upload files pass the
checks ICES runs when they are uploaded (DATSU, from `output_qc.R`), so
they are ready to be sent; and whether the results match the last run on
GitHub (from `report_compare_github.R`). The limits are set at
the top of the script.

### report_presentation_example.R

An example PowerPoint presentation of the figures and tables in
`output/assessment` and `report`, made with officer and flextable, to be
changed for the stock: the commit that was run (hash, author and time) on
the title slide; the tests on the second slide; all input data on one
slide and the internal consistency of the surveys; the stock summary, F at age, the parameters of this year's and last
year's assessment and the fit to the data; the retrospective analysis and
leave-one-out runs; and the forecast, as the change from last year's to
this year's. Written to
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
