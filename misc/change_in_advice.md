# Change in advice

> These pages are a suggestion from the workshop: an ensemble of figures and diagnostics used in several assessments.

The change from last year's forecast of the basis of the advice to this year's, from output_change_in_advice_SAM.R (tables) and report_change_in_advice_SAM.R (figures). Last year's advice year is this year's intermediate year, so the figures show how the assumptions for the same years have changed, and explain the change in the advice.

### Change in advice

| quantity | basis_previous | year_previous | value_previous | basis_current | year_current | value_current | change_pct |
| --- | --- | --- | --- | --- | --- | --- | --- |
| catch | MSY_approach | 2015 | 2.77e+04 | MSY_approach | 2016 | 3.62e+04 | 30.5 |
| fbar | MSY_approach | 2015 | 1.90e-01 | MSY_approach | 2016 | 1.90e-01 | 0.0 |
| ssb | MSY_approach | 2016 | 2.00e+05 | MSY_approach | 2017 | 2.43e+05 | 21.7 |

Catch and Fbar in the advice year, and SSB the year after, from the basis of the advice of last year (previous) and this year (current), with the change in %.

### Forecast of last year and this year

| Year | rec_previous | ssb_previous | fbar_previous | catch_previous | rec_current | ssb_current | fbar_current | catch_current | rec_change_pct | ssb_change_pct | fbar_change_pct | catch_change_pct |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2014 | 190269 | 121579 | 0.229 | 27798 | 373725 | 123755 | 0.404 | 47353 | 96.4 | 1.79 | 76.4 | 70.3 |
| 2015 | 200349 | 163105 | 0.19 | 27725 | 204999 | 146597 | 0.212 | 29189 | 2.32 | -10.1 | 11.6 | 5.28 |
| 2016 | 197324 | 200009 | 0.376 | 59773 | 183632 | 201226 | 0.19 | 36172 | -6.94 | 0.608 | -49.5 | -39.5 |

Median recruitment, SSB, Fbar and catch in the years of both forecasts, with the change in %. A large change in a year both forecasts share points to the cause of the change in the advice.

### Parameters of this year's and last year's assessment

![Parameters of this year's and last year's assessment](figures/diagnostic_std/plausibility_parameters.png)

The parameter estimates with 95% confidence intervals of both assessments (also in the standard diagnostics). A parameter that has changed, or whose uncertainty has changed, from one year to the next can explain a change in the assessment and in the advice.

### Forecast assumptions

![Forecast assumptions](figures/change_in_advice/forecast_assumptions.png)

SSB, Fbar, catch and recruitment in the years of last year's and this year's forecast, by type of year (data year, intermediate year, advice year, year after). Look at which quantities have changed in the years both forecasts share, e.g. a lower SSB in the intermediate year or a different recruitment assumption.

### Stock mean weight at age

![Stock mean weight at age](figures/change_in_advice/stock_weights.png)

The stock weights at age used in the years of each forecast. Lower weights give a lower SSB and catch for the same numbers.

### Selectivity at age

![Selectivity at age](figures/change_in_advice/selectivity.png)

F/Fbar at age in the years of each forecast. A change in selectivity changes the catch for the same Fbar, and the yield per recruit.

### Stock numbers at age

![Stock numbers at age](figures/change_in_advice/natage.png)

The numbers at age in the years of each forecast. Look for year classes that are estimated higher or lower than last year, which often explain most of the change in the advice.

### Stock numbers at age: ratio

![Stock numbers at age: ratio](figures/change_in_advice/natage_ratio.png)

This year's numbers at age divided by last year's, in the years both forecasts share. Blue: higher this year, red: lower. A diagonal of the same colour is a year class that has been revised.

### Stock biomass at age

![Stock biomass at age](figures/change_in_advice/biomass_at_age.png)

The biomass at age (numbers times stock weight) in the years of each forecast: the combined effect of the numbers and the weights.

### Stock biomass at age: ratio

![Stock biomass at age: ratio](figures/change_in_advice/biomass_at_age_ratio.png)

As for the numbers at age, for the biomass at age.

