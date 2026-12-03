# Stock summary

> These pages are a suggestion from the workshop: an ensemble of figures and diagnostics used in several assessments.
>
> The figures are examples from a local run of the template on the example data (North Sea cod). They show what the assessors look at, even if the layout of their own figures differs. "Used by" lists the stocks at the workshop that look at the same data or results, in this or another layout (a figure or a table).

The results of the SAM assessment, from report_assessment_SAM.R.

### Catch, recruitment, Fbar and SSB

![Catch, recruitment, Fbar and SSB](figures/assessment/stock_summary.png)

The estimates by year with 95% confidence intervals. In the catch panel the points are the observed catch, and they should be within the confidence interval of the model catch. Look at the trends, and at how wide the confidence intervals are in the last years: the last years are the least certain.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Summary of the last 10 years

| Year | R | R Low | R High | SSB | SSB Low | SSB High | Fbar | Fbar Low | Fbar High | TSB | TSB Low | TSB High | Catch | Catch Low | Catch High |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2010 | 360000 | 278000 | 466000 | 44000 | 37900 | 51100 | 0.726 | 0.645 | 0.817 | 148000 | 125000 | 176000 | 31800 | 28100 | 35900 |
| 2010 | 170000 | 132000 | 220000 | 72500 | 63800 | 82500 | 0.671 | 0.594 | 0.758 | 198000 | 174000 | 224000 | 53400 | 46700 | 61200 |
| 2010 | 196000 | 152000 | 254000 | 80600 | 70800 | 91800 | 0.634 | 0.558 | 0.722 | 208000 | 183000 | 237000 | 52400 | 47600 | 57800 |
| 2010 | 197000 | 152000 | 255000 | 90400 | 78600 | 104000 | 0.619 | 0.541 | 0.709 | 224000 | 197000 | 255000 | 55000 | 49600 | 60900 |
| 2010 | 298000 | 230000 | 387000 | 92600 | 78800 | 109000 | 0.534 | 0.462 | 0.618 | 240000 | 208000 | 278000 | 48900 | 44400 | 54000 |
| 2010 | 150000 | 116000 | 194000 | 105000 | 86600 | 126000 | 0.435 | 0.371 | 0.51 | 229000 | 199000 | 265000 | 45000 | 40500 | 49900 |
| 2010 | 205000 | 158000 | 265000 | 106000 | 86400 | 129000 | 0.396 | 0.337 | 0.466 | 205000 | 177000 | 238000 | 40400 | 37300 | 43800 |
| 2010 | 254000 | 192000 | 336000 | 117000 | 95700 | 143000 | 0.388 | 0.332 | 0.455 | 262000 | 223000 | 307000 | 41800 | 38300 | 45600 |
| 2010 | 379000 | 263000 | 546000 | 123000 | 101000 | 151000 | 0.396 | 0.335 | 0.469 | 330000 | 269000 | 404000 | 45900 | 41100 | 51300 |
| 2020 | 276000 | 121000 | 628000 | 147000 | 118000 | 183000 | 0.395 | 0.309 | 0.505 | 339000 | 246000 | 467000 | NA | NA | NA |

Recruitment, SSB, Fbar, total biomass and catch with 95% confidence intervals. The full table is in report/assessment/summary.csv.

*Used by: NSS herring (her.27.1-24a514a), NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Proportion of total biomass at age

![Proportion of total biomass at age](figures/assessment/prop_biomass_at_age.png)

How the total biomass is spread over the ages. Strong year classes show as bands that move one age up each year. A stock that depends on few ages is more sensitive to a poor year class.

*Used by: NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

### Proportion of SSB at age

![Proportion of SSB at age](figures/assessment/prop_ssb_at_age.png)

How SSB is spread over the ages, corrected for the natural and fishing mortality before spawning. Look for whether SSB depends on young, newly mature fish or on many ages.

*Used by: NEA mackerel (mac.27.nea), North Sea haddock (had.27.46a20)*

