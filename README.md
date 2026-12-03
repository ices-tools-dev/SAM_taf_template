# WKTSAT
Workshop on TAF Stock Assessment Templates

in this branch the mackerel stock assessment in implemented.



added scritps:
- report_inputdata_SAM.R : script to visualise the input data


added to script report_assessment_SAM.R :
- plot of sam.fit parameters  : plot is sourced from ./boot/software/utils/. developed for the mackerel assessment that has special parameters for the tags recaptures. needs to be tested on a "normal" stock
- plot of RETRO parameters : shows the evolution of model parameters across retro peels
- plot of the estimated observation correlation structure

restructured the order in which the plots are done :
- model parameters
- residuals
- retros and leave one out runs
- assessment output (summary, SSB,F,R, selection)

corrected one plot : the "Proportion SSB at age" plot did not compute SSB at spawning time, but at Jan 1st. it is now corrected


on the model_forecast_SAM.R script:
- things are done in a very specific manner. for instance :
	- the workflot forces a Fsq for intermediate year, then compares to the TAC, and if TAC is exeeded uses a TAC contraint. this is not a universal practice.
	- based the ICES advice rules on THE SSB at the start of the advice year, which is not always what is done (e.g. stocks not spawning 1st Jan can used SSB in intermediate year)
	- uses Fmsy ranges which is not for all working groups

on the output_forecast_SAM.R script :
- several configuration info should be save in model_forecast_SAM and imported to this scritp. for instance : the years config, the year ranges used for the assumptions, the reference points
- added :
	- code to produce the tables 1 and 2 of the advice sheet 
	- code to extract the forecasted N and F-at-age (median value) from the forecast used as basis for the advice
	- code to plot the age composition of the forecast catch and SSB for the adivce