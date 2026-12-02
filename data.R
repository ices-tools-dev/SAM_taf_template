# ====================================================================
# Prepare input data, write TAF data tables
# ====================================================================

# Before: sam_data/ or sam_data_example/ (boot/data)
# After:  input tables (csv) and data.stock.rds (data)

library(TAF)

mkdir("data")

# Main data script: read the input data and set up the SAM data
source("data_SAM.R")

# Other data sets can be added as their own scripts, e.g. a data set for a
# sensitivity run or a diagnostic. Write their results with their own file
# names (e.g. data/data.stock_alternative.rds), so they do not overwrite the
# data of the assessment
# source("data_SAM_alternative.R")
