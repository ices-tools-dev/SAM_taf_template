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

Pages with example figures from a local run of the template on the
example data, a description of how to read each figure, and the stocks
at the workshop that use the same or a similar figure:

- [Stock summary](misc/stock_summary.md)
- [Standard diagnostics](misc/diagnostic_std.md)
- [Extra diagnostics](misc/diagnostic_ext.md)
- [Change in advice](misc/change_in_advice.md)

The pages and figures are static and committed in `misc`, so they can be
read without running the ICES workflow. They are not part of the TAF
analysis: to update them, run the whole analysis locally, then run
`source("misc/make_pages.R")` from the root folder.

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
  stock. They are shown in the [results pages](#results-pages).
