# advice_config_example

Reference points, TACs, forecast settings and stock information for the example data (North Sea cod, catch data to
2014, so the intermediate year is 2015 and the advice year 2016).

- `reference_points.csv`: the ICES reference points for cod in Subarea IV,
  Divisions VIId and IIIa West at the time of the data (ICES advice 2013):
  FMSY 0.19, Fpa 0.65, Flim 0.86, Blim 70 000 t, Bpa = MSY Btrigger
  150 000 t. There were no FMSY ranges then, so `Fmsy_lw` and `Fmsy_up` are
  NA and those catch scenarios are not run. Source: Scottish Government,
  Fish and Shellfish Stocks 2014,
  <https://www.gov.scot/publications/revised-editon-fish-shellfish-stocks-2014-edition/pages/14/>
- `tac.csv`: the EU-Norway TAC for North Sea cod (Subarea IV), 27 799 t in
  2014 and 29 189 t in 2015. It does not include VIId and IIIa West, so it
  is lower than the TAC for the whole stock area. Source: World Fishing,
  <https://www.worldfishing.net/eu-and-norway-agree-north-sea-tacs/142772.article>
- `forecast_settings.csv`: the settings of the forecast: 10 simulations
  per forecast (a test run; use 1000+ for advice), 5 years averaged for
  weights, maturity, M and selectivity, recruitment resampled from the last
  10 years, an F range from 0 to 1 by 0.01, and seed 123.
- `stock_info.csv`: stock information for the SAG and ASD upload files:
  stock code (cod.27.47d20), assessment year (2015), contact (a
  placeholder), stock category, model and units (catch and SSB in tonnes,
  recruitment in thousands, NE3).

The SAM example model is a simplified cod assessment, so the forecast is an
example of the method, not the advice for the stock.
