# Prepare data, write TAF data tables

# Before: sam_data/ (boot/data), boot/DATA.bib
# After:  input tables (CSV), data.stock.rds and data_qc.csv (data)

library(TAF)

mkdir("data")

# Read the Lowestoft files and set up the SAM data
source("data_SAM.R")

# Check that boot/DATA.bib describes the data
source("data_qc.R")
