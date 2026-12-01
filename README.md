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
        ── 📄 SOFTWARE.bib              (R packages and versions used)
        ── 📁 initial/data/             (input data for the assessment and forecast)
            ── 📁 sam_data/             (input files)
            ── 📁 sam_config/           (optional SAM configuration, model.cfg)
    ── 📄 data.R
        ── 📄 data_SAM.R
            -> Read the input files
            -> Filter and/or modify data
            -> Write the input data as tables in data/
            -> Set up the SAM data object and save it in data/
    ── 📄 model.R
        ── 📄 model_assessment_SAM.R
            -> Read model.cfg, or use the default configuration if there is none
            -> Fit SAM and run the diagnostics
        ── 📄 model_forecast_SAM.R
            -> Read the reference points and TAC
            -> Run the forecast scenarios for the catch options and an F range
    ── 📄 output.R
        ── 📄 output_assessment_SAM.R  -> assessment tables, plots and diagnostics
        ── 📄 output_forecast_SAM.R    -> forecast tables, plots and catch options
        ── 📄 output_FLStock_SAM.R     -> FLStock objects
        ── 📄 output_SAG_SAM.R         -> SAG upload file
        ── 📄 output_ASD_SAM.R         -> ASD upload file
        ── 📄 output_qc.R              -> DATSU checks of the upload files
    ── 📄 report.R
        ── 📄 report_assessment_SAM.R  -> assessment plots and rounded tables
        ── 📄 report_forecast_SAM.R    -> rounded catch options, forecast plots

Each step (`data.R`, `model.R`, `output.R`, `report.R`) runs the scripts
listed under it, one task each. A script that a stock does not need can
be removed, together with its `source()` line in the step.

📦 TAF project outputs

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

📦 Utility scripts

    ── 📄 utilities_get_advice_change_tables_SAM.R
        -> Function that builds the tables comparing this year's advice with
           last year's. Used by output_change_in_advice_SAM.R, which is not yet
           part of the template.

## Software

The R packages that the assessment uses and that are not already
installed in the TAF environment, and their versions, are listed in
`boot/SOFTWARE.bib` (see Running, step 2). The assessment model is:

- stockassessment 0.12.1 (2026-10-30), from
  <https://fishfollower.r-universe.dev>. Nielsen A, Berg CW (2014).
  Estimation of time-varying selectivity in stock assessments using
  state-space models. Fisheries Research 158: 96-101.
  <https://doi.org/10.1016/j.fishres.2014.01.014>

## Running

### 1. Add the input data

Put all input data for the assessment and the forecast in
`boot/initial/data/`, as files or folders. This includes the input files
for SAM, and, if used, the SAM configuration (`model.cfg`, as written by
`stockassessment::saveConf()`) and the data the forecast and the upload
files need, such as reference points and TAC. The file names and formats
are up to the stock, as long as the scripts read the same names.

The template comes with example data in `boot/initial/data/`. Replace
all of it, including the example reference points and TAC, which are
placeholders.

### 2. Describe the data and software in boot/DATA.bib and boot/SOFTWARE.bib

`DATA.bib` and `SOFTWARE.bib` record where the input data and the
software come from. `taf.boot()` reads them to copy the input data to
`boot/data/` and to install the R packages, so that anyone can rerun the
assessment with the same data and software. They are also how ICES
documents which data and software an assessment used.

**DATA.bib** has one entry for each folder or file in
`boot/initial/data/`. Draft it with `TAF::draft.data()`, which makes an
entry for each of them:

``` r
library(TAF)
draft.data(originator = "EXPERT GROUP", year = YEAR, period = "FIRST-LAST",
           file = TRUE)  # file = TRUE writes boot/DATA.bib
```

Then fill in the title and description of each entry. An entry looks
like this:

    @Misc{sam_data,
      originator  = {EXPERT GROUP},
      year        = {YEAR},
      title       = {Catch, biology and surveys},
      period      = {FIRST-LAST},
      access      = {Public},
      source      = {folder},
      description = {Input files for SAM},
    }

`source = {folder}` copies the whole folder, `source = {file}` a single
file. Update the year, period, title and description when the data
change, and add an entry for each new data source
(`draft.data(..., file = TRUE, append = TRUE)`). Check that the period
matches the years in the files: a DATA.bib that is out of date
misdescribes the data the assessment used.

**SOFTWARE.bib** has one entry for each R package the scripts use, with
its version and where it comes from. Draft it with
`TAF::draft.software()`, which reads the versions installed in your R
library:

``` r
library(TAF)
draft.software(c("TAF", "stockassessment"), file = TRUE)  # writes boot/SOFTWARE.bib
draft.software("FLCore", file = TRUE, append = TRUE)      # adds a package
```

An entry looks like this:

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

Add an entry when a script starts to use a new package. A package that
is only in your own R library is missing for everyone else.

### 3. Check the settings in the scripts

Go through the settings at the top of each script and adapt them to the
stock, for example the file names of the input data, the plus group, the
SAM configuration, the number of forecast simulations (few for a quick
test run, 1000 for advice) and the intermediate year assumptions.

If a survey fleet is added, removed or reordered, the SAM configuration
must be updated with it.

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
