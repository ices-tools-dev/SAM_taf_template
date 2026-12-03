# Standard diagnostics

> These pages are a suggestion from the workshop: an ensemble of figures and diagnostics used in several assessments.
>
> The figures are examples from a local run of the template on the example data (North Sea cod). They show what the assessors look at, even if the layout of their own figures differs. "Used by" lists the stocks at the workshop that look at the same data or results, in this or another layout (a figure or a table).

The diagnostics every assessment must have, from output_diagnostic_std.R, in four parts: convergence and model stability, plausibility, goodness of fit, and retrospective pattern.

## 1. Convergence and model stability

### Convergence

| converged | message | max_gradient | pd_hessian | log(L) | #par | AIC |
| --- | --- | --- | --- | --- | --- | --- |
| TRUE | relative convergence (4) | 4.09e-11 | TRUE | -146 | 34 | 359 |

The optimiser should have converged (converged TRUE, message 'relative convergence'), the largest gradient of the parameters should be close to zero (below 1e-3), and the Hessian should be positive definite (pd_hessian TRUE). If not, the estimates and their uncertainty cannot be trusted. log(L), #par and AIC are used to compare configurations fitted to the same data.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Jitter: refits from random starting values

| quantity | max_abs_delta |
| --- | --- |
| logFpar | 4.00e-15 |
| logSdLogFsta | 2.73e-14 |
| logSdLogN | 1.82e-14 |
| logSdLogObs | 9.02e-14 |
| itrans_rho | 8.53e-14 |
| logScale | 5.01e-15 |
| logFScaleMSY | 4.36e-01 |
| implicitFunctionDelta | 4.37e-01 |
| splinePenalty | 5.47e-01 |
| logF | 5.25e-11 |
| logN | 4.19e-11 |
| ssb | 3.67e-06 |
| fbar | 2.76e-12 |
| rec | 8.28e-06 |
| catch | 1.60e-06 |
| logLik | 1.54e-10 |

The model refitted 10 times from starting values changed at random (jitter_runs and jitter_sd in model_assessment_SAM.R). The table is SAM's summary of the jitter, print(jit(fit)): for each parameter group, SSB, Fbar, recruitment, catch and the log-likelihood, the largest absolute difference between the refits and the fit. Small differences mean the refits reach the same optimum. Parameters that are not estimated in the configuration (e.g. logFScaleMSY, splinePenalty) are changed by the jitter but not used, and can be ignored.

*Used by: NSS herring (her.27.1-24a514a), North Sea haddock (had.27.46a20)*

## 2. Plausibility

### Parameters of this year's and last year's assessment

![Parameters of this year's and last year's assessment](figures/diagnostic_std/plausibility_parameters.png)

The parameter estimates with 95% confidence intervals, by type, for this year's (current) and last year's (previous) assessment. Look for parameters with very wide intervals (poorly estimated; the configuration may have too many parameters), observation SDs that are very small (a fleet that dominates the fit) or very large (a fleet with little information), and catchabilities that do not change with age in a sensible way. Large changes from last year should be explained, e.g. by new data, revised data or a change in the configuration.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea)*

### All parameters

| type | label | estimate | low | high | previous |
| --- | --- | --- | --- | --- | --- |
| Catchability | IBTS_Q1_gam age 1 | 0.00758 | 0.0063 | 0.00912 | 0.00773 |
| Catchability | IBTS_Q1_gam age 2 | 0.03520 | 0.0317 | 0.03910 | 0.03540 |
| Catchability | IBTS_Q1_gam age 3 | 0.06610 | 0.0598 | 0.07320 | 0.06660 |
| Catchability | IBTS_Q1_gam age 4 | 0.06640 | 0.0593 | 0.07430 | 0.06700 |
| Catchability | IBTS_Q1_gam age 5 | 0.09100 | 0.0788 | 0.10500 | 0.09360 |
| Catchability | IBTS_Q3_gam age 1 | 0.02790 | 0.0233 | 0.03350 | 0.02860 |
| Catchability | IBTS_Q3_gam age 2 | 0.05020 | 0.0438 | 0.05750 | 0.05090 |
| Catchability | IBTS_Q3_gam age 3 | 0.06530 | 0.0566 | 0.07530 | 0.06620 |
| Catchability | IBTS_Q3_gam age 4 | 0.06560 | 0.0557 | 0.07730 | 0.06660 |
| Process SD | F Residual catch age 1 | 0.15700 | 0.0993 | 0.24900 | 0.15400 |
| Process SD | F Residual catch age 2-6 | 0.09440 | 0.0725 | 0.12300 | 0.09370 |
| Process SD | N age 1 | 0.74800 | 0.5960 | 0.93900 | 0.75200 |
| Process SD | N age 2-6 | 0.11100 | 0.0822 | 0.15100 | 0.11300 |
| Observation SD | Residual catch age 1 | 0.61700 | 0.4910 | 0.77600 | 0.63200 |
| Observation SD | Residual catch age 2 | 0.24100 | 0.1850 | 0.31400 | 0.24500 |
| Observation SD | Residual catch age 3-6 | 0.06440 | 0.0379 | 0.10900 | 0.06320 |
| Observation SD | IBTS_Q1_gam age 1 | 0.47300 | 0.3600 | 0.62200 | 0.48200 |
| Observation SD | IBTS_Q1_gam age 2-5 | 0.22800 | 0.1970 | 0.26300 | 0.22800 |
| Observation SD | IBTS_Q3_gam age 1 | 0.37300 | 0.2650 | 0.52500 | 0.37900 |
| Observation SD | IBTS_Q3_gam age 2-4 | 0.25900 | 0.2120 | 0.31500 | 0.26100 |
| Other | itrans_rho 1 | 1.40000 | 0.8480 | 1.96000 | 1.54000 |
| Catch scaling | Scale 1 | 0.93900 | 0.7830 | 1.13000 | 0.93200 |
| Catch scaling | Scale 2 | 1.03000 | 0.8510 | 1.26000 | 1.03000 |
| Catch scaling | Scale 3 | 1.17000 | 0.9620 | 1.43000 | 1.16000 |
| Catch scaling | Scale 4 | 1.02000 | 0.8320 | 1.24000 | 1.00000 |
| Catch scaling | Scale 5 | 0.85900 | 0.7060 | 1.04000 | 0.85200 |
| Catch scaling | Scale 6 | 0.71500 | 0.5870 | 0.87000 | 0.70700 |
| Catch scaling | Scale 7 | 0.85700 | 0.7010 | 1.05000 | 0.85400 |
| Catch scaling | Scale 8 | 0.94400 | 0.7720 | 1.15000 | 0.93900 |
| Catch scaling | Scale 9 | 1.29000 | 1.0600 | 1.57000 | 1.28000 |
| Catch scaling | Scale 10 | 0.86600 | 0.7120 | 1.05000 | 0.86900 |
| Catch scaling | Scale 11 | 1.49000 | 1.2200 | 1.82000 | 1.48000 |
| Catch scaling | Scale 12 | 1.13000 | 0.9300 | 1.38000 | 1.13000 |
| Catch scaling | Scale 13 | 0.96300 | 0.8020 | 1.16000 | 0.97000 |

This year's estimate of each parameter with its 95% confidence interval, and last year's estimate. Parameters estimated on the log scale are shown on the natural scale.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Selectivity

![Selectivity](figures/diagnostic_std/plausibility_selectivity.png)

F/Fbar at age by year. The pattern should be smooth and make sense for the fishery (e.g. increasing with age to a plateau). Abrupt changes from one year to the next can point to problems in the catch data or the configuration of F.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

## 3. Goodness of fit: residual analysis

### Fit to the data: ibts_q1_gam

![Fit to the data: ibts_q1_gam](figures/diagnostic_std/fit_fleet_ibts_q1_gam.png)

Observations (points) and the model predictions (lines) by age. The predictions should follow the observations without long runs above or below them. A systematic misfit in some years or ages means the model and the data do not agree.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Fit to the data: ibts_q3_gam

![Fit to the data: ibts_q3_gam](figures/diagnostic_std/fit_fleet_ibts_q3_gam.png)

Observations (points) and the model predictions (lines) by age. The predictions should follow the observations without long runs above or below them. A systematic misfit in some years or ages means the model and the data do not agree.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Fit to the data: residual_catch

![Fit to the data: residual_catch](figures/diagnostic_std/fit_fleet_residual_catch.png)

Observations (points) and the model predictions (lines) by age. The predictions should follow the observations without long runs above or below them. A systematic misfit in some years or ages means the model and the data do not agree.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### One-observation-ahead residuals

![One-observation-ahead residuals](figures/diagnostic_std/fit_residuals.png)

The residuals by year and age for each fleet: the size of a bubble is the size of the residual, the colour its sign. They should look random: no trends, and no blocks of the same sign by year (year effects), by age, or along a cohort. Most should be between -2 and 2. One-observation-ahead residuals are used because ordinary residuals are not independent in a state-space model.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Process residuals

![Process residuals](figures/diagnostic_std/fit_process_residuals.png)

The residuals of the processes of N (survival) and F. Patterns mean the model needs large deviations in the processes to fit the data, e.g. unexplained mortality or a change in selectivity.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

## 4. Retrospective pattern analysis

### Retrospective analysis

![Retrospective analysis](figures/assessment/retro.png)

The assessment refitted with the last 1 to 5 years of data removed (peels). The peels should be close to the full run. When they consistently over- or underestimate the last year, the assessment has a retrospective pattern, measured by Mohn's rho (in the legends).

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Mohn's rho

| lag | R(age 1) | SSB | Fbar(2-4) |
| --- | --- | --- | --- |
| 0 | -0.0755 | -0.0144 | 0.109 |
| 1 | -0.014 | -0.0567 | 0.00543 |

The mean relative difference between the last year of each peel and the full run (lag 0), or the year before (lag 1). As a rule of thumb (Hurtado-Ferro et al. 2015), values outside -0.15 to 0.20 for long-lived species, or -0.22 to 0.30 for short-lived species, indicate a retrospective pattern.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Parameters of the peels

![Parameters of the peels](figures/diagnostic_std/retro_parameters.png)

The parameters of the peels and the full run, labelled with the last data year. They should be stable when years are removed. A parameter that drifts with the peels is often the cause of a retrospective pattern.

*Used by: NEA mackerel (mac.27.nea)*

