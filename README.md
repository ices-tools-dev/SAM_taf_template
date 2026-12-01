# WKTSAT
Workshop on TAF Stock Assessment Templates

in this branch the mackerel stock assessment in implemented.



added scritps:
- report_inputdata_SAM.R : script to visualise the input data


added to script report_assessment_SAM.R :
- plot of sam.fit parameters  : plot is sourced from ./boot/software/utils/. developed for the mackerel assessment that has special parameters for the tags recaptures. needs to be tested on a "normal" stock
- plot of RETRO parameters : shows the evolution of model parameters across retro peels
- plot of the estimated observation correlation structure