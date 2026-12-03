# YEAR_stock.code_assessment

WORKING GROUP (ACRONYM), stock name (stock.code)

This repository is a TAF (Transparent Assessment Framework) assessment of
the stock with SAM (State-space Assessment Model), made from the
[SAM TAF template](https://github.com/ices-tools-dev/SAM_taf_template).
Replace the title and the line above with the assessment year, the stock
code, the working group and the stock name.

## Example data

The template is run on the example data that come with the
stockassessment (SAM) package: North Sea cod (Subarea 4, Divisions 7.d
and 20, cod.27.47d20), with catch data 1963-2014 and the surveys IBTS Q1
(1983-2015) and IBTS Q3 (1992-2014), from `tests/nscod` in the SAM
repository. The model configuration is simplified, so the results are an
example of the method, not the assessment of the stock. Set
`run_example <- FALSE` in `config.R` to run the template on the stock's
own data.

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

## Comments from the workshop

- **Testing.** The project has been tested continuously by running the
  whole analysis with `TAF::source.all(taf = TRUE)`, and in the ICES
  workflow.
- **Quarto and R Markdown.** The ICES workflow fails when a script uses a
  package that runs Quarto or R Markdown (e.g. to render a presentation),
  as the Docker image has neither Quarto nor Pandoc.
- **Relative paths.** The ICES quality check `qc.only.relative.paths`
  fails on absolute paths in the scripts. During the workshop it also
  failed on URLs, even in comments (anything with `:/`), so the scripts
  must not contain URLs until the check is updated in the ICES image.
- **Visualising the input data.** Figures and diagnostics of the input
  data are often shown at the working group, but are seldom part of the
  TAF project.
- **Diagnostics.** This branch adds several diagnostic tools: standard
  diagnostics every assessment should have, and extra diagnostics for the
  stock. They are shown in the [results pages](#results-pages) once the
  ICES workflow has run for this repository.
