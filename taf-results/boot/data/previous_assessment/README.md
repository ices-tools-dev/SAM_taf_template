# previous_assessment

Put last year's assessment here, for the change in advice:

- `fit_old.rds`: last year's SAM fit (`model/assessment/fit.rds` of last
  year's assessment)
- `forecast_old.rds`: last year's forecast of the basis of the advice, one
  forecast object (e.g. `ls.forecast[["MSY_approach"]]` from
  `model/forecast/forecast.RData` of last year's assessment), saved with
  `saveRDS()`

Then update the `previous_assessment` entry in `boot/DATA.bib` and run
`taf.boot()`.
