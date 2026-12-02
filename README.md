# YEAR_stock.code_assessment

WORKING GROUP (ACRONYM), stock name (stock.code)

This repository is a TAF (Transparent Assessment Framework) assessment of
the stock with SAM (State-space Assessment Model), made from the
[SAM TAF template](https://github.com/ices-tools-dev/SAM_taf_template).
Replace the title and the line above with the assessment year, the stock
code, the working group and the stock name.

The template is built step by step. It now has the data step; the model,
output and report steps follow.

## Before running

The template has no data. Before running it:

1. Put the stock's Lowestoft files (`.dat` or `.txt`) in
   `boot/initial/data/sam_data`, see the README there.
2. Update the `sam_data` entry in `boot/DATA.bib`: working group, year
   (the assessment year), period (the first and last year of the data)
   and title.

Without data, `data.R` stops when it cannot find the first file (`cn.dat`).

## Flow

``` mermaid
flowchart TD
  A[("<b>boot/initial/data/sam_data</b><br/>Lowestoft files")]
  B[("<b>boot/data/sam_data</b>")]
  P0("taf.boot()")
  S1("data_SAM.R")
  S2("data_qc.R")
  C[("<b>data</b><br/>input tables (csv), data.stock.rds")]
  Q[("<b>data</b><br/>data_qc.csv")]
  A --> P0 --> B --> S1 --> C --> S2 --> Q
  B -.-> S2
  classDef boot fill:#cfd6e0,stroke:#8a96a8,color:#1f2933
  classDef data fill:#bcd4f0,stroke:#6f95c4,color:#1f2933
  class A,B boot
  class C,Q data
```

Cylinders are data (folder names in bold), rounded boxes are the scripts
that read and write them. `data.R` runs `data_SAM.R` and then `data_qc.R`.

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

The template only reads the data. Change the file names to the stock's own
files, and add the processing the stock needs (plus group, SOP correction,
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

## Workflow

`.github/workflows/qc.yml` runs the ICES quality checks and the TAF
scripts on GitHub. It is started by hand under Actions.

## Software

- stockassessment, from <https://fishfollower.r-universe.dev>. Nielsen A,
  Berg CW (2014). Estimation of time-varying selectivity in stock
  assessments using state-space models. Fisheries Research 158: 96-101.
  <https://doi.org/10.1016/j.fishres.2014.01.014>
