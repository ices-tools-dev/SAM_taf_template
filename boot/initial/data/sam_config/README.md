# sam_config

Put the stock's SAM model configuration here, as `model.cfg`. Make it in R
from the SAM data and save it with `saveConf()`:

``` r
library(stockassessment)
data <- readRDS("data/data.stock.rds")
conf <- defcon(data)
# change conf for the stock, see help(sam.fit)
saveConf(conf, "boot/initial/data/sam_config/model.cfg")
```

Then set `run_example <- FALSE` in `model_assessment_SAM.R`, update the
`sam_config` entry in `boot/DATA.bib` and run `taf.boot()` and `model.R`.
