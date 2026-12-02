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
  O3("output_FLStock_SAM.R,<br/>output_SAG_SAM.R,<br/>output_ASD_SAM.R")
  C[("<b>data</b><br/>input tables (csv), data.stock.rds,<br/>data_qc.csv")]
  D[("<b>model</b><br/>SAM fit, retrospective,<br/>leave-one-out, residuals,<br/>process residuals, forecast")]
  E[("<b>output</b><br/>data, model and forecast<br/>tables and figures, FLStock,<br/>SAG and ASD upload files,<br/>change in advice")]
  A --> P0 --> B --> S1 --> C --> M1 --> M2 --> D --> O1 --> O3 --> E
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
  class A,B boot
  class C data
  class D model
  class E output
```

Cylinders are data (folder names in bold), rounded boxes are the scripts
that read and write them. `data.R` runs `data_SAM.R` and then `data_qc.R`;
`model.R` runs `model_assessment_SAM.R` and then `model_forecast_SAM.R`;
`output.R` runs `output_assessment_SAM.R`, `output_forecast_SAM.R`,
`output_change_in_advice_SAM.R`, `output_FLStock_SAM.R`,
`output_SAG_SAM.R` and `output_ASD_SAM.R`.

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
  data source by age over the years (catch numbers and weights, stock
  weights, landings fraction, maturity, natural mortality, one figure per
  survey) and the catch numbers at age as bubbles
- `model_`: tables of the summary by year (recruitment, SSB, Fbar and
  catch with confidence intervals), numbers and F at age, parameters,
  log-likelihood, survey catchability and Mohn's rho; figures of SSB, Fbar,
  recruitment, catch, total biomass, stock-recruitment, the SD of log
  recruitment, recruits per spawner (ln(R/SSB)), F at age (partial F), the
  selectivity (F/Fbar at age) by year, the fit to each fleet and the
  parameters; and the diagnostics: residuals, process residuals, the
  correlation between the observations, retrospective analysis and
  leave-one-out

The figures are drawn with the plot functions of the stockassessment
package, except the parameter figure (`model_parameters.png`): the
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
`plot_sd_log_rec()`, `plot_rec_per_ssb()`, `plot_selectivity()`), the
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
