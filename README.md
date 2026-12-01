# YEAR_STOCK_assessment

YEAR - STOCK DESCRIPTION - EXPERT GROUP (ADVICE GROUP)

TAF template version: TEMPLATE_VERSION

> Made from the TAF template for a SAM assessment
> (<https://github.com/ices-tools-dev/SAM_taf_template>). Replace YEAR,
> STOCK (the ICES stock code, e.g. ple.27.7d), STOCK DESCRIPTION, EXPERT
> GROUP (ADVICE GROUP) and TEMPLATE_VERSION above with the stock’s own
> information and the version of the template it was made from.

This is a Stock Assessment Model (SAM) assessment using the TAF
(Transparent Assessment Framework), which makes the assessment
transparent and reproducible: everything from the input data to the
report tables is made by the scripts in this repository.

## Project structure

📦 TAF project

    ── 📁 boot/
        ── 📄 DATA.bib                  (describes every input data source)
        ── 📁 initial/data/             (input data for the assessment)
            ── 📁 sam_data/             (Lowestoft files)
            ── 📁 sam_config/           (optional SAM configuration, model.cfg)
            ── 📄 stock_info.csv        (stock code, assessment year, contact, units)
            ── 📄 reference_points.csv  (Fmsy, Fpa, Flim, Blim, Bpa, MSYBtrigger)
            ── 📄 tac.csv               (TAC by year)
    ── 📄 data.R
        -> Read the Lowestoft files
        -> Write the input data as tables in data/
        -> Set up the SAM data object and save it in data/
    ── 📄 model.R
        -> Define the SAM configuration
        -> Run the SAM assessment and diagnostics (retrospective, leave-one-out,
           residuals)
        -> Run the short-term forecast
        -> Save the model results in model/
    ── 📄 output.R
        -> Write tables of the assessment and forecast results in output/
        -> Write the FLStock objects, and the SAG and ASD upload files
        -> Check the upload files against the DATSU checks
    ── 📄 report.R
        -> Make plots and rounded tables for the report, and save them in report/

📦 TAF project artifacts

    All folders below are made by the scripts, and are not kept in the repository:
    ── 📁 boot/data/      -> copies of the input data, made by taf.boot()
    ── 📁 data/           -> input data tables and the SAM data object
    ── 📁 model/
        ── 📁 assessment/ -> SAM fit and diagnostics
        ── 📁 forecast/   -> forecast scenarios
    ── 📁 output/
        ── 📁 assessment/ -> tables of the assessment results
        ── 📁 forecast/   -> forecast tables and catch options
        ── 📁 sag/        -> SAG upload file
        ── 📁 asd/        -> ASD upload file
        ── 📁 qc/         -> DATSU checks of the upload files
        ── 📄 *_FLStock_object_*.Rdata
    ── 📁 report/
        ── 📁 assessment/ -> plots and rounded tables of the assessment
        ── 📁 forecast/   -> rounded catch options and forecast plots

## Utility scripts

The four steps above run the scripts below, one task each. They are not
run directly. A script that a stock does not need can be removed,
together with its `source()` line in the step.

    ── 📄 data.R
        ── 📄 data_SAM.R
            -> Read the Lowestoft files, either the files SAM reads directly
               (cn, cw, dw, lw, lf, sw, mo, nm, pf, pm, survey) or landings and
               discards separately (ln, lw, la, dn, dw, sw, mo, nm, pf, pm, tun)
            -> Set the plus group, write the input tables, set up the SAM data
    ── 📄 model.R
        ── 📄 model_assessment_SAM.R
            -> Read model.cfg, or use the default configuration if there is none
            -> Fit SAM, run the retrospective, leave-one-out and residuals
        ── 📄 model_forecast_SAM.R
            -> Read the reference points and TAC
            -> Run the forecast scenarios for the catch options and an F range
    ── 📄 output.R
        ── 📄 output_assessment_SAM.R  -> assessment tables, Mohn's rho
        ── 📄 output_forecast_SAM.R    -> forecast tables, catch options
        ── 📄 output_FLStock_SAM.R     -> FLStock objects
        ── 📄 output_SAG_SAM.R         -> SAG upload file (written, not uploaded)
        ── 📄 output_ASD_SAM.R         -> ASD upload file (written, not uploaded)
        ── 📄 output_qc.R              -> DATSU checks of the upload files
    ── 📄 report.R
        ── 📄 report_assessment_SAM.R  -> assessment plots and rounded tables
        ── 📄 report_forecast_SAM.R    -> rounded catch options, forecast plots

Not yet part of the template: `output_change_in_advice_SAM.R`,
`report_change_in_advice_SAM.R` and
`utilities_get_advice_change_tables_SAM.R` (tables comparing this year’s
advice with last year’s).

## Software

- stockassessment 0.12.1 (2026-10-30), from
  <https://fishfollower.r-universe.dev>. Nielsen A, Berg CW (2014).
  Estimation of time-varying selectivity in stock assessments using
  state-space models. Fisheries Research 158: 96-101.
  <https://doi.org/10.1016/j.fishres.2014.01.014>

The other R packages are installed from CRAN and the r-universes listed
under Running.

## Running

### 1. Add the input data

Put the input data in `boot/initial/data/`:

- the Lowestoft files in `sam_data/`, as `.dat` or `.txt`
- optionally, the SAM configuration in `sam_config/model.cfg`, as
  written by `stockassessment::saveConf()`. Without it, the default
  configuration from `defcon()` is used, adjusted in
  `model_assessment_SAM.R`.
- `stock_info.csv`, `reference_points.csv` and `tac.csv`, with the
  stock’s own values

The template comes with example data in these folders. Replace all of
it, including the example reference points and TAC, which are
placeholders.

### 2. Describe the data in boot/DATA.bib

Each folder or file in `boot/initial/data/` has an entry in
`boot/DATA.bib`. Update the year, period, originator, title and
description of each entry when the data change, and add an entry for
each new data source (for example with `TAF::draft.data()`). Check that
the period matches the years in the files: a DATA.bib that is out of
date misdescribes the data the assessment used.

### 3. Check the settings in the scripts

- `data_SAM.R`: the plus group
- `model_assessment_SAM.R`: the configuration, if there is no
  `model.cfg`
- `model_forecast_SAM.R`: the number of simulations (`nosim`; few for a
  quick test run, 1000 for advice) and the intermediate year assumptions

If a survey fleet is added, removed or reordered, the configuration
(`model.cfg`, or the configuration in `model_assessment_SAM.R`) must be
updated with it.

### 4. Install the packages and run the assessment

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
copies the input data to `boot/data/` (`taf.boot()`), and runs `data.R`,
`model.R`, `output.R` and `report.R` in order (`source.all()`). A single
step can be run with, for example, `sourceTAF("model.R")`.

### 5. Check the results

- `output/qc/`: the DATSU checks of the SAG and ASD upload files
- `report/`: the plots and tables for the report
- `output/sag/` and `output/asd/`: the upload files, which are written
  but not uploaded. Check them before uploading them to SAG and ASD.

## Note to template developers

Before modifying these scripts, install or update the packages they use,
as shown under Running.
