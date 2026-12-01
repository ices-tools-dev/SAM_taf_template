#------------------------------------------------------------------------------#
#model_assessment_SAM.R (run by model.R)
#
#Author: 
#Sindre Vatnehol
#Institute of marine Research
#Norway
#
#Here we define the paramters to be used.
#Also we run the main model, and several dignostic of this
#
#Input:  data/dat.Rda - the sam.data object produced by data.R
#Output: model/assessment/fit.Rda  - the fitted SAM model (used by the output, report and forecast scripts)
#        model/assessment/diag.Rda - diagnostics: process/obs residuals,
#                          leave-out and retrospective runs
#
#Chapters:
#  1. Setup
#  2. Model configuration & fit
#  3. Diagnostics
#------------------------------------------------------------------------------#



#================================================================================#
# 1. SETUP
#================================================================================#
rm(list=ls())

library(TAF)
library(stockassessment)

mkdir("model/assessment")



#================================================================================#
# 2. MODEL CONFIGURATION & FIT
#================================================================================#

#------------------------------------------------------------------------------#
#Prepare the parameter settings as defined from WKBHERMAC (2025)
#------------------------------------------------------------------------------#
load('data/dat.Rda')

#defcon(dat) creates a default SAM configuration with one row per fleet in
#`dat` (row 1 = residual catch, rows 2-7 = the survey fleets, in the order
#they were added to `surveys` in data.R). For this stock that order is:
#  row 1: Residual catch (no catchability parameter - it's the reference fleet)
#  row 2: IESNS
#  row 3: recBar (BESS)
#  row 4: Bar (IESNS recruitment index)
#  row 5: NASF_old
#  row 6: NASF_new
#  row 7: RFID
conf<-defcon(dat)

#keyLogFpar: which catchability parameter (by age, per fleet-row) is shared
#across ages - e.g. row 2 (IESNS) uses a separate parameter per age up to
#age 10, then one shared parameter for the age-11/12 plus group (the
#repeated "8" at the end); -1 means "no observation/parameter for this age".
conf$keyLogFpar[2,]<-c(-1,0,1,2,3,4,5,6,7,8,8)
conf$keyLogFpar[3,]<-c(9,10,-1,-1,-1,-1,-1,-1,-1,-1,-1)
conf$keyLogFpar[4,]<-c(11,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1)
conf$keyLogFpar[5,]<-c(-1,12,13,14,15,16,17,17,17,17,17)
conf$keyLogFpar[6,]<-c(-1,18,19,20,21,22,23,24,25,26,26)
conf$keyLogFpar[7,-1]<-27

#stockRecruitmentModelCode = 3: piecewise-constant stock-recruitment
#relationship (SAM's "no relationship, mean/segment-constant recruitment"
#code), as decided at WKBHERMAC (2025).
conf$stockRecruitmentModelCode<-3

#fbarRange = c(5,12): the age range (5-12, i.e. including the plus group)
#used to compute the reference fishing mortality FbarW quoted in the advice.
conf$fbarRange <- c(5,12)

#keyVarObs: same idea as keyLogFpar but for observation variance groupings -
#e.g. row 1 (catch) groups ages 5-12 under a single variance parameter
#(repeated "3").
conf$keyVarObs[1,] <- c(0,1,2,3,3,3,3,3,3,3,3)
conf$keyVarObs[2,-1] <- c(3,4,4,4,4,4,4,4,4,4)+1
conf$keyVarObs[3,1:2] <- c(6)
conf$keyVarObs[4,1] <- 7
conf$keyVarObs[5,-1] <- c(8,9,10,10,10,10,10,10,10,10)
conf$keyVarObs[6,-1] <- c(10,11,12,12,12,12,12,12,12,12)+1
conf$keyVarObs[7,-1] <- c(15,15,15,15,15,15,15,16,16,17)-1

#Fleet 5 (NASF_old) observation errors are modelled as AR(1)-correlated
#across ages, rather than independent (the default). This applies to
#NASF_old only, not to any other fleet.
conf$obsCorStruct[5]<-'AR'
conf$keyCorObs[5,-1]<-0

par<-defpar(dat,conf)

fit <- sam.fit(dat,conf,par)
save(fit,file='model/assessment/fit.Rda')


#0 = converged; any other value means the optimiser did not reach a proper
#optimum and every downstream result (output/report/forecast) would be
#built on an invalid fit, so we stop the pipeline here rather than continue.
print(paste0('Convergence:  ',fit$opt$convergence))
if(fit$opt$convergence != 0) stop('SAM did not converge (fit$opt$convergence != 0)')

#================================================================================#
# 3. DIAGNOSTICS
#================================================================================#
#fit_pro  = one-observation-ahead process residuals (procres)
#res_fit  = standard one-observation-ahead residuals, per fleet/age/year
#LO_fit   = leave-one-fleet-out refits, to see how much each survey fleet
#           influences SSB/F/recruitment
#ret      = retrospective run (see below), used e.g. to compute Mohn's
#           rho in report.R/output.R
#Only the diagnostics used in the report figures and the presentations are
#run here.
#------------------------------------------------------------------------------#
print('run procres')
fit_pro <- procres(fit)
print('run residuals')
res_fit <- residuals(fit)
print('run leavout')
LO_fit <- leaveout(fit)

print('run retro')
#R is a matrix of "final year to retain" per retro peel (rows) and per
#fleet (the 7 columns, same fleet order as conf$keyLogFpar above). Peeling
#back YY-0:4 removes 0 to 4 years of data one at a time (5 peels total).
#The catch, IESNS recruitment and RFID series are peeled back one extra
#year, (YY-1)-0:4.
YY <- max(fit$data$years)
R<-cbind((YY-1)-0:4, YY-0:4, (YY-1)-0:4, YY-0:4, YY-0:4, YY-0:4, (YY-1)-0:4)
ret <- retro(fit, year=R)
save(fit_pro,res_fit,LO_fit,ret,file='model/assessment/diag.Rda')




