# Extra diagnostics

> These pages are a suggestion from the workshop: an ensemble of figures and diagnostics used in several assessments.

Figures of the input data and the SAM fit that are not part of the standard diagnostics, from output_diagnostic_ext.R.

## Data

### Data overview

![Data overview](../../output/diagnostic_ext/data_overview.png)

The years with data for each fleet. Look for gaps, fleets that start or end, and whether the catch and the surveys cover the same years. A survey in the assessment year shows as one year more than the catch.

### Catch numbers at age

![Catch numbers at age](../../output/diagnostic_ext/data_catch_numbers.png)

One line per age. Strong year classes show as peaks that move one age up each year. A sudden change in all ages at once is often a change in sampling or reporting rather than in the stock.

### Catch numbers at age, by cohort

![Catch numbers at age, by cohort](../../output/diagnostic_ext/data_catch_numbers_bubbles.png)

Bubbles with lines along the cohorts. Large bubbles that follow a cohort line are a strong year class tracked through the ages. Bubbles that are out of line with their cohort can be ageing or sampling errors.

### Catch mean weight at age

![Catch mean weight at age](../../output/diagnostic_ext/data_catch_weight.png)

Look for trends (e.g. lower growth), single years that stand out (often few samples), and ages where the weights cross.

### Landings mean weight at age

![Landings mean weight at age](../../output/diagnostic_ext/data_landings_weight.png)

As for the catch weights.

### Discards mean weight at age

![Discards mean weight at age](../../output/diagnostic_ext/data_discards_weight.png)

As for the catch weights.

### Stock mean weight at age

![Stock mean weight at age](../../output/diagnostic_ext/data_stock_weight.png)

As for the catch weights. The stock weights go into SSB, so a change in them changes SSB directly.

### Landings fraction at age

![Landings fraction at age](../../output/diagnostic_ext/data_landings_fraction.png)

Landings / catch. Look for changes in discarding over time, e.g. after a change in regulations or minimum size. Values should be between 0 and 1.

### Proportion mature at age

![Proportion mature at age](../../output/diagnostic_ext/data_maturity.png)

Whether maturity is constant or varies by year. A new maturity ogive changes SSB and the reference points.

### Natural mortality at age

![Natural mortality at age](../../output/diagnostic_ext/data_natural_mortality.png)

Whether M is constant or varies by year. A change in M changes the scale of the stock.

### Proportion of F before spawning

![Proportion of F before spawning](../../output/diagnostic_ext/data_prop_f.png)

The part of the fishing mortality before spawning, used in SSB.

### Proportion of M before spawning

![Proportion of M before spawning](../../output/diagnostic_ext/data_prop_m.png)

The part of the natural mortality before spawning, used in SSB.

### Survey index: ibts_q1_gam

![Survey index: ibts_q1_gam](../../output/diagnostic_ext/data_survey_ibts_q1_gam.png)

The index by age over the years. Look for year classes that can be followed through the ages, and years where all ages are high or low (year effects).

### Survey index: ibts_q3_gam

![Survey index: ibts_q3_gam](../../output/diagnostic_ext/data_survey_ibts_q3_gam.png)

The index by age over the years. Look for year classes that can be followed through the ages, and years where all ages are high or low (year effects).

### Survey internal consistency: ibts_q1_gam

![Survey internal consistency: ibts_q1_gam](../../output/diagnostic_ext/data_survey_consistency_ibts_q1_gam.png)

The log index of each age against the other ages of the same cohort. The relations between neighbouring ages should be positive and tight. A survey with weak or no relation between ages tracks the cohorts poorly, and gives little information on the year class strength.

### Survey internal consistency: ibts_q3_gam

![Survey internal consistency: ibts_q3_gam](../../output/diagnostic_ext/data_survey_consistency_ibts_q3_gam.png)

The log index of each age against the other ages of the same cohort. The relations between neighbouring ages should be positive and tight. A survey with weak or no relation between ages tracks the cohorts poorly, and gives little information on the year class strength.

## Model

### SSB, this year's and last year's assessment

![SSB, this year's and last year's assessment](../../output/diagnostic_ext/model_ssb.png)

SSB of both assessments, with the 95% confidence interval of this year's. Look at how much the estimates have changed from last year (revision), especially in the last years, and whether last year's estimates are within this year's confidence interval. Large revisions should be explained, e.g. by new data, revised data or a change in the configuration.

### Fbar, this year's and last year's assessment

![Fbar, this year's and last year's assessment](../../output/diagnostic_ext/model_fbar.png)

As for SSB, for Fbar.

### Recruitment, this year's and last year's assessment

![Recruitment, this year's and last year's assessment](../../output/diagnostic_ext/model_recruitment.png)

As for SSB, for recruitment. The last years of recruitment are often revised the most, as they are estimated from few data.

### Catch, this year's and last year's assessment

![Catch, this year's and last year's assessment](../../output/diagnostic_ext/model_catch.png)

As for SSB, for the model catch. The points are the observed catch, which should be within the confidence interval.

### Total biomass, this year's and last year's assessment

![Total biomass, this year's and last year's assessment](../../output/diagnostic_ext/model_tsb.png)

As for SSB, for the total biomass.

### SD of log(recruitment)

![SD of log(recruitment)](../../output/diagnostic_ext/model_sd_log_recruitment.png)

The uncertainty of the estimates by year (on the log scale, about the CV). It is usually highest in the first and the last years. A sharp increase in the last years means the recent estimates are poorly determined by the data.

### SD of log(SSB)

![SD of log(SSB)](../../output/diagnostic_ext/model_sd_log_ssb.png)

As for recruitment, for SSB.

### SD of log(Fbar)

![SD of log(Fbar)](../../output/diagnostic_ext/model_sd_log_fbar.png)

As for recruitment, for Fbar.

### Stock-recruitment

![Stock-recruitment](../../output/diagnostic_ext/model_stock_recruitment.png)

Recruitment against SSB, labelled by year. Look for whether recruitment is lower at low SSB (impaired recruitment, relevant for Blim), and for periods with different productivity.

### F at age

![F at age](../../output/diagnostic_ext/model_partial_f.png)

F at age over the years. Which ages are fished hardest, and changes in the pattern over time (e.g. a change in the fishery or gear).

### Recruits per spawner

![Recruits per spawner](../../output/diagnostic_ext/model_recruits_per_ssb.png)

ln(R/SSB) by year. A trend in recruitment success that is not explained by SSB, e.g. a change in productivity, can mean the reference points no longer fit the stock.

### Correlation between ages: model

![Correlation between ages: model](../../output/diagnostic_ext/model_observation_correlation.png)

The correlation between the observations of the ages of each fleet, as estimated by the model.

### Correlation between ages: residuals

![Correlation between ages: residuals](../../output/diagnostic_ext/model_residual_correlation.png)

The empirical correlation between the one-observation-ahead residuals of the ages of each fleet. It should look like the model correlation above. If the residuals are correlated where the model is not, consider another correlation structure of the observations (obsCorStruct in the configuration).

### Leave-one-out

![Leave-one-out](../../output/diagnostic_ext/model_leaveout.png)

The model refitted with one survey left out at a time. A run that differs a lot from the others means the assessment depends strongly on that survey, or that the survey conflicts with the other data.

