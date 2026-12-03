# sam_data_example

Example data for the template: North Sea cod, from the SAM package
(<https://github.com/fishfollower/SAM/tree/master/stockassessment/tests/nscod>,
commit bfb01c9). Catch 1963-2014, surveys IBTS Q1 (1983-2015) and IBTS Q3
(1992-2014).

`data_SAM.R` reads these files when `run_example <- TRUE` in `config.R`.
When the stock's own data are in `sam_data`, set `run_example <- FALSE` and
remove this
folder and its entry in `boot/DATA.bib`.
