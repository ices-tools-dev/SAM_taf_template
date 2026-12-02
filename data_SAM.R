# ====================================================================
# Prepare data for SAM assessment
#
# Read the input data, set up the SAM data, write TAF data tables
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: sam_data/ or sam_data_example/ (boot/data): cn, cw, dw, lw, lf, sw,
#         mo, nm, pf, pm and survey, in Lowestoft format
# After:  catage.csv, wcatch.csv, wdiscards.csv, wlandings.csv, landfrac.csv,
#         wstock.csv, maturity.csv, natmort.csv, propf.csv, propm.csv,
#         survey_<name>.csv, data.stock.rds (data)

# taf.boot() copies the files in boot/initial/data to boot/data. Each data
# source is read below with read.ices(). Add any processing the stock needs
# (plus group, SOP correction, splitting a survey, weights) after the data
# source it changes.

library(TAF)
library(stockassessment)

mkdir("data")

# Data folder: the example data (North Sea cod from the SAM package) in
# boot/data/sam_data_example, or the stock's own data in boot/data/sam_data,
# set by run_example in config.R. Both folders use the same file names
# (cn.dat, cw.dat, ...), so name the stock's files the same way.
source("config.R")
data_folder <- if (run_example) "sam_data_example" else "sam_data"


## 
# Catch
cn <- read.ices(taf.data.path(data_folder, "cn.dat"))  # catch numbers at age
cw <- read.ices(taf.data.path(data_folder, "cw.dat"))  # catch mean weight
dw <- read.ices(taf.data.path(data_folder, "dw.dat"))  # discards mean weight
lw <- read.ices(taf.data.path(data_folder, "lw.dat"))  # landings mean weight
lf <- read.ices(taf.data.path(data_folder, "lf.dat"))  # landings fraction

# Biology
sw <- read.ices(taf.data.path(data_folder, "sw.dat"))  # stock mean weight
mo <- read.ices(taf.data.path(data_folder, "mo.dat"))  # proportion mature
nm <- read.ices(taf.data.path(data_folder, "nm.dat"))  # natural mortality
pf <- read.ices(taf.data.path(data_folder, "pf.dat"))  # proportion of F before spawning
pm <- read.ices(taf.data.path(data_folder, "pm.dat"))  # proportion of M before spawning

# Surveys: one file with all survey fleets
surveys <- read.ices(taf.data.path(data_folder, "survey.dat"))

# SAM data object
sam_data <- setup.sam.data(
  surveys = surveys,
  residual.fleet = cn,
  prop.mature = mo,
  stock.mean.weight = sw,
  catch.mean.weight = cw,
  dis.mean.weight = dw,
  land.mean.weight = lw,
  prop.f = pf,
  prop.m = pm,
  natural.mortality = nm,
  land.frac = lf
)
saveRDS(sam_data, "data/data.stock.rds")

# Write the data used in the SAM data object as TAF tables
write.taf(xtab2taf(cn), "catage.csv", dir = "data")
write.taf(xtab2taf(cw), "wcatch.csv", dir = "data")
write.taf(xtab2taf(dw), "wdiscards.csv", dir = "data")
write.taf(xtab2taf(lw), "wlandings.csv", dir = "data")
write.taf(xtab2taf(lf), "landfrac.csv", dir = "data")
write.taf(xtab2taf(sw), "wstock.csv", dir = "data")
write.taf(xtab2taf(mo), "maturity.csv", dir = "data")
write.taf(xtab2taf(nm), "natmort.csv", dir = "data")
write.taf(xtab2taf(pf), "propf.csv", dir = "data")
write.taf(xtab2taf(pm), "propm.csv", dir = "data")

# The survey file holds several fleets, each with its own years and ages, so
# each fleet is written to its own table. The file name comes from the fleet
# name in the survey file, in lower case, with spaces and other characters
# replaced by "_" (e.g. "UK BTS" -> survey_uk_bts.csv)
for (s in names(surveys)) {
  name <- paste0("survey_", gsub("[^a-z0-9]+", "_", tolower(trimws(s))), ".csv")
  write.taf(xtab2taf(surveys[[s]]), name, dir = "data")
}
