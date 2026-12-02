# advice_config

Put the stock's reference points, TACs and stock information here, in the same format as in
`advice_config_example`:

- `reference_points.csv`: one row with the columns `Fmsy`, `Fmsy_lw`,
  `Fmsy_up`, `Fpa`, `Flim`, `Blim`, `Bpa` and `MSYBtrigger`. Biomass in the
  same unit as SSB in the model. Use NA for a reference point the stock does
  not have; the catch scenarios that need it are then not run.
- `tac.csv`: the columns `Year` and `TAC`, with at least the TAC of the
  intermediate year (the year after the last year of catch data).
- `stock_info.csv`: one row with the stock information for the SAG and ASD
  upload files: `StockCode`, `AssessmentYear`, `ContactPerson`,
  `StockCategory`, `ModelType`, `ModelName`, `Purpose`,
  `CatchesLandingsUnits`, `RecruitmentUnits`, `StockSizeUnits` and
  `ConfidenceIntervalDefinition`.

Then set `run_example <- FALSE` in `model_forecast_SAM.R` and the output
scripts, update the
`advice_config` entry in `boot/DATA.bib` and run `taf.boot()` and
`model.R`.
