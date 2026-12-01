# 2026_her.27.1-24a514a_assessment

2026 - Herring (Clupea harengus) in subareas 1, 2, 5 and divisions 4.a and 14.a, Norwegian spring-spawning herring (the Northeast Atlantic and Arctic Ocean) - WGWIDE (ADGWIDE)

TAF template version: TEMPLATE_VERSION

This is a Stock Assessment Model (SAM) assessment using the TAF (Transparent Assessment Framework), which makes the assessment transparent and reproducible: everything from the input data to the report tables is made by the scripts in this repository.

## Project structure

📦 TAF project

```
── 📁 boot/
    ── 📄 DATA.bib                  (describes every input data source)
    ── 📄 SOFTWARE.bib              (R packages and versions used)
    ── 📁 initial/data/             (input data for the assessment and forecast)
        ── 📁 sam_data/             (input files)
        ── 📁 previous_assessment/  (fits and forecasts from earlier assessments)
    ── 📁 quarto/                   (presentation templates)
── 📄 boot.R
    -> Install the R packages in SOFTWARE.bib
    -> Copy the input data described in DATA.bib to boot/data/
── 📄 data.R
    ── 📄 data_SAM.R
        -> Read the input files
        -> Filter and/or modify data
        -> Write the input data and data weighting tables in data/
        -> Set up the SAM data object and save it in data/
── 📄 model.R
    ── 📄 model_assessment_SAM.R
        -> Define the SAM configuration
        -> Fit SAM and run the diagnostics
    ── 📄 model_forecast_SAM.R
        -> Predict maturity for the forecast years
        -> Run the forecast scenarios for the catch options
── 📄 output.R
    ── 📄 output_assessment_SAM.R  -> diagnostic tables and plots
    ── 📄 output_forecast_SAM.R    -> forecast input and output tables
    ── 📄 output_FLStock_SAM.R     -> FLStock objects from the SAM fit
    ── 📄 output_SAG_SAM.R         -> SAG upload file
    ── 📄 output_ASD_SAM.R         -> ASD upload file (catch scenarios)
    ── 📄 output_qc.R              -> DATSU checks of the upload files
    ── 📄 output_change_in_advice_SAM.R -> tables comparing with last year
── 📄 report.R
    ── 📄 report_assessment_SAM.R  -> plots and tables for the report
    ── 📄 report_forecast_SAM.R    -> forecast plots, rounded catch options
    ── 📄 report_change_in_advice_SAM.R -> change in advice plots
── 📄 test.R          (not part of the standard TAF structure)
    -> Check that a new run reproduces the committed results
── 📄 publish.R       (not part of the standard TAF structure)
    -> Make the assessment and forecast presentations in publish/
── 📁 .github/workflows/
    -> qc.yml: ICES QC checks and the TAF pipeline (started by hand)
    -> test-and-publish.yml: TAF pipeline, test.R and publish.R ([run-tests] in the commit message)
```

Each step (`data.R`, `model.R`, `output.R`, `report.R`) runs the scripts listed under it, one task each. A script that a stock does not need can be removed, together with its `source()` line in the step.

📦 TAF project outputs

```
All folders below are made by the scripts:
── 📁 boot/data/      -> copies of the input data, made by boot.R
── 📁 data/           -> input data tables and the SAM data object
── 📁 model/
    ── 📁 assessment/ -> SAM fit and diagnostics
    ── 📁 forecast/   -> forecast scenarios and settings
── 📁 output/
    ── 📁 assessment/ -> diagnostic tables and plots
    ── 📁 forecast/   -> forecast input and output tables
    ── 📁 FLStock/    -> FLStock objects
    ── 📁 sag/        -> SAG upload file
    ── 📁 asd/        -> ASD upload file
    ── 📁 qc/         -> DATSU checks of the upload files
    ── 📁 change_in_advice/ -> tables comparing with last year
── 📁 report/
    ── 📁 assessment/ -> plots and tables for the expert group report
    ── 📁 forecast/   -> forecast plots and rounded catch options
    ── 📁 change_in_advice/ -> change in advice plots
── 📁 publish/        -> presentations for the expert group
```

📦 Utility scripts

R scripts that are not steps of the TAF workflow, such as scripts with functions that the steps use, are listed here, for example:

```
── 📄 utilities.R
    -> General functions used by all steps: weighting of the data
       sources, diagnostic plots (leave-out, retrospective, comparison
       of fits)
── 📄 utilities_forecast.R
    -> Forecast functions: scenarios, the catch options table, forecast plots
── 📄 utilities_DD_model.R
    -> Stock-specific model used to predict maturity for the latest and
       the forecast years
── 📄 utilities_get_advice_change_tables_SAM.R
    -> Tables for the change in advice plots
── 📄 utilities_SAM_forecast_from_GIT.R
    -> Copy of the SAM forecast function from
       https://github.com/fishfollower/SAM. Do not change it, except to
       update it from there.
```

## Software

The R packages that the assessment uses and that are not already installed in the TAF environment, and their versions, are listed in `boot/SOFTWARE.bib` (see Running, step 2). The assessment model is:

- stockassessment (SAM), from <https://github.com/fishfollower/SAM>. Nielsen A, Berg CW (2014). Estimation of time-varying selectivity in stock assessments using state-space models. Fisheries Research 158: 96-101. <https://doi.org/10.1016/j.fishres.2014.01.014>

## Running

### 1. Add the input data

Put all input data for the assessment and the forecast in `boot/initial/data/`, as files or folders. This includes the input files for SAM and the data the forecast needs. The file names and formats are up to the stock, as long as the scripts read the same names.

### 2. Describe the data and software in boot/DATA.bib and boot/SOFTWARE.bib

`DATA.bib` and `SOFTWARE.bib` record where the input data and the software come from. `taf.boot()` (run by `boot.R`) reads them to copy the input data to `boot/data/` and to install the R packages, so that anyone can rerun the assessment with the same data and software. They are also how ICES documents which data and software an assessment used.

**DATA.bib** has one entry for each folder or file in `boot/initial/data/`. Draft it with `TAF::draft.data()`, which makes an entry for each of them:

```r
library(TAF)
draft.data(originator = "EXPERT GROUP", year = YEAR, period = "FIRST-LAST",
           file = TRUE)  # file = TRUE writes boot/DATA.bib
```

Then fill in the title and description of each entry. An entry looks like this:

```
@Misc{cw.txt,
  originator  = {EXPERT GROUP},
  year        = {YEAR},
  title       = {Catch mean weight at age},
  period      = {FIRST-LAST},
  access      = {Public},
  source      = {file},
  description = {Input file for SAM},
}
```

`source = {folder}` copies the whole folder, `source = {file}` a single file. Update the year, period, title and description when the data change, and add an entry for each new data source (`draft.data(..., file = TRUE, append = TRUE)`). Check that the period matches the years in the files: a DATA.bib that is out of date misdescribes the data the assessment used.

**SOFTWARE.bib** has one entry for each R package the scripts use, with its version and where it comes from. Draft it with `TAF::draft.software()`, which reads the versions installed in your R library:

```r
library(TAF)
draft.software(c("TAF", "stockassessment"), file = TRUE)  # writes boot/SOFTWARE.bib
draft.software("ggplot2", file = TRUE, append = TRUE)     # adds a package
```

An entry looks like this:

```
@Article{stockassessment,
  author  = {Anders Nielsen and Casper W. Berg},
  year    = {2014},
  title   = {Estimation of time-varying selectivity in stock assessments using state-space models},
  journal = {Fisheries Research},
  volume  = {158},
  pages   = {96--101},
  doi     = {10.1016/j.fishres.2014.01.014},
  version = {0.12.1},
  source  = {fishfollower/SAM/stockassessment@COMMIT},
}
```

Add an entry when a script starts to use a new package. A package that is only in your own R library is missing for everyone else.

### 3. Check the settings in the scripts

Go through the settings at the top of each script and adapt them to the stock, for example the file names of the input data, the SAM configuration, the reference points, the intermediate year assumptions and the forecast scenarios.

If a survey fleet is added, removed or reordered, every script that refers to the fleets (the list of surveys, the SAM configuration and the fleet names in tables and plots) must be updated with it.

### 4. Run the assessment

```r
source("boot.R")
source("data.R")
source("model.R")
source("output.R")
source("report.R")
source("test.R")
source("publish.R")
```

`boot.R` installs the R packages and copies the input data to `boot/data/`. The steps after it run in the order above.

### 5. Check the results

- `report/`: the plots and tables for the report
- `output/`: the diagnostics and the forecast tables
- `test.R`: compares a new run with the results in the last commit. After an intended change to the data or the code, the check fails until the new results are committed as the new reference.

## Special cases in this assessment

This assessment adds the following to the template:

- **Weighting of the data sources** (`data_SAM.R`, `computeExternalWeight()` in `utilities.R`): the CVs of the catch and survey data are smoothed and used as weights in SAM. The weights are written as tables in `data/` and used in `report.R`.
- **Density-dependent maturity** (`utilities_DD_model.R`, `get_mopred()` in `utilities_forecast.R`): maturity is predicted with a cohort-based model for the latest years, where the observations lag behind, and for the forecast years. It is used in both `data_SAM.R` and `model_forecast_SAM.R`.
- **Own forecast** (`model_forecast_SAM.R`, `utilities_SAM_forecast_from_GIT.R`): the forecast uses a forecast function copied from the SAM repository rather than the one in the installed package. The settings and results that the output and report scripts need are saved in `model/forecast/forecast_settings.Rda`.
- **Comparison with earlier years** (`boot/initial/data/previous_assessment/`): last year's fit and forecasts are loaded by the output, report and forecast scripts. Replace them with the new year's results when starting a new assessment year.
- **Fixed order of the survey fleets**: the order is set in `data_SAM.R` and is assumed, not derived, in `model_assessment_SAM.R` (the configuration), `output_assessment_SAM.R` and `report_assessment_SAM.R` (the fleet names). If a fleet is added, removed or reordered, update all four scripts together.
- **Reproducibility check** (`test.R`): the folders `data/`, `model/`, `output/` and `report/` are compared with copies named `*_reference`. Files that cannot be reproduced exactly can be skipped with `ignore_files` in `test.R`. The result is saved in `output/qc/reproducibility.csv` and shown, together with the DATSU checks from `output_qc.R`, on the second slide of the assessment presentation.
- **Presentations** (`publish.R`, `boot/quarto/`): the assessment and forecast presentations are made with Quarto, which needs a LaTeX installation (for example TinyTeX).
- **GitHub Actions** (`.github/workflows/qc.yml`): started by hand (Actions → Run workflow). It uses the ICES workflow `ices-tools-prod/taf-qc-validator`, which first runs the TAF QC checks (repository structure, `DATA.bib`, `SOFTWARE.bib`) and then runs the TAF pipeline (`taf.boot()` and `data.R`, `model.R`, `output.R`, `report.R`) in a Docker image. The results are pushed to the branch `taf-docker-results`. `test.R` and `publish.R` are not run by this workflow.
- **Test and publish** (`.github/workflows/test-and-publish.yml`): runs on a push to the branch when the commit message contains `[run-tests]` (for example `git commit -m "Update the data [run-tests]"`), or by hand from Actions once the file is on `main`. It runs the TAF pipeline, `test.R` and `publish.R`, and uploads `data/`, `model/`, `output/`, `report/` and `publish/` as an artifact of the run (Actions → the run → Artifacts). It pushes nothing, so it does not interfere with the ICES workflow. `publish.R` also runs when `test.R` fails, so the presentations can still be checked.

## License

Released under the [MIT License](LICENSE).

## AI assistance

Parts of this repository's code were structured, refactored, documented and reviewed with the assistance of AI tooling (Claude Code). All scientific methods, model configuration and final results remain the responsibility of the assessment authors.
