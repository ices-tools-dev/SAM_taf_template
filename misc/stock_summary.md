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
| 2006 | 359971 | 277933 | 466225 | 43973 | 37870 | 51059 | 0.726 | 0.645 | 0.817 | 148332 | 125337 | 175546 | 31779 | 28130 | 35901 |
| 2007 | 170408 | 131988 | 220011 | 72547 | 63829 | 82456 | 0.671 | 0.594 | 0.758 | 197605 | 174442 | 223843 | 53450 | 46686 | 61195 |
| 2008 | 196181 | 151804 | 253530 | 80600 | 70806 | 91750 | 0.634 | 0.558 | 0.722 | 208026 | 182635 | 236946 | 52420 | 47581 | 57752 |
| 2009 | 196856 | 152228 | 254567 | 90402 | 78551 | 104040 | 0.619 | 0.541 | 0.709 | 224141 | 196690 | 255423 | 54967 | 49610 | 60902 |
| 2010 | 298393 | 229975 | 387165 | 92602 | 78774 | 108857 | 0.534 | 0.462 | 0.618 | 240413 | 207661 | 278331 | 48932 | 44356 | 53979 |
| 2011 | 150016 | 115732 | 194455 | 104525 | 86618 | 126134 | 0.435 | 0.371 | 0.51 | 229418 | 198654 | 264946 | 44978 | 40509 | 49941 |
| 2012 | 204999 | 158295 | 265482 | 105698 | 86383 | 129332 | 0.396 | 0.337 | 0.466 | 205182 | 176583 | 238413 | 40394 | 37294 | 43751 |
| 2013 | 253581 | 191568 | 335668 | 117023 | 95728 | 143055 | 0.388 | 0.332 | 0.455 | 261927 | 223297 | 307238 | 41788 | 38290 | 45606 |
| 2014 | 379059 | 263292 | 545727 | 123422 | 101111 | 150656 | 0.396 | 0.335 | 0.469 | 329889 | 269158 | 404324 | 45919 | 41106 | 51295 |
| 2015 | 275718 | 121128 | 627606 | 147243 | 118238 | 183364 | 0.395 | 0.309 | 0.505 | 338915 | 245743 | 467414 | NA | NA | NA |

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

