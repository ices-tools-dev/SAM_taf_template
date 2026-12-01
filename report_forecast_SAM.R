#------------------------------------------------------------------------------#
# report_forecast_SAM.R
#
# Make the forecast figures and the rounded catch options table
#
# Before: model/forecast/forecast*.Rda, model/forecast/forecast_settings.Rda,
#         output/forecast/out_table.Rda, model/assessment/fit.Rda,
#         boot/data/previous_assessment/WGWIDE2025.Rda, forecast_2025.Rda
# After:  report/forecast/fig_predicted_maturity.png, Fig.4.8.1.1-3.png,
#         Fig.4.8.3.1-2.png, tab4.8.2.1b.txt, forecast_options.Rda
#
# Chapters:
#  1. Setup
#  2. Figures (predicted maturity, 4.8.1.1, 4.8.1.2, 4.8.1.3, 4.8.3.1, 4.8.3.2)
#  3. Catch options table with ICES rounding (4.8.2.1b)
#------------------------------------------------------------------------------#

#================================================================================#
# 1. SETUP
#================================================================================#
rm(list=ls())

#------------------------------------------------------------------------------#
#Load library, and source files
#------------------------------------------------------------------------------#
library(icesTAF)
library(ggplot2)
library('stockassessment')
taf.library(corrplot)  # used by plot_fig_4_8_1_3() in utilities_forecast.R
library(ggplotify)   
library(patchwork)  
library(ggrepel)
library(bbmle) #Package used for DD effect on maturity
library(gridExtra)


source('utilities_forecast.R')
source('utilities.R')
source('utilities_SAM_forecast_from_GIT.R')
source('utilities_DD_model.R')

#------------------------------------------------------------------------------#
#Load this year's fit, last year's fit and forecast, and the forecast settings
#------------------------------------------------------------------------------#
load(taf.data.path('previous_assessment', 'WGWIDE2025.Rda'))
fit_old <- fit
load('model/assessment/fit.Rda')
load(taf.data.path('previous_assessment', 'forecast_2025.Rda'))
forecast_last <- tt_stochastic
load('model/forecast/forecast_settings.Rda')

load('output/forecast/out_table.Rda')
TAF::mkdir('report/forecast')

#================================================================================#
# 2. FIGURES
#================================================================================#

#------------------------------------------------------------------------------#
#plot the maturity at age
#------------------------------------------------------------------------------#
plot_predicted_maturity(mopred, "report/forecast/fig_predicted_maturity.png")

#------------------------------------------------------------------------------#
#Figure 4.8.1.1
#------------------------------------------------------------------------------#
plot_fig_4_8_1_1('model/forecast/forecast.Rda', fit2, 'report/forecast/Fig.4.8.1.1.png')


#------------------------------------------------------------------------------#
#Plot 3 year projection
#------------------------------------------------------------------------------#
plot_fig_4_8_1_2('model/forecast/forecast.Rda', fit2, fit,
                 msy_btrigger, fmp, 'report/forecast/Fig.4.8.1.2.png')



#------------------------------------------------------------------------------#
#Predicted age distribution in catch, management plan
#------------------------------------------------------------------------------#
plot_fig_4_8_1_3('model/forecast/forecast.Rda', 'report/forecast/Fig.4.8.1.3.png')


#------------------------------------------------------------------------------#
#Diagnostic plots
#------------------------------------------------------------------------------#
plot_diagnostic_comparison('model/forecast/forecast.Rda', fit2, fit, fit_old, forecast_last,
                           'report/forecast/Fig.4.8.3.1.png',
                           'report/forecast/Fig.4.8.3.2.png')


#================================================================================#
# 3. CATCH OPTIONS TABLE
#================================================================================#
#------------------------------------------------------------------------------#
#ICES rounding rules
#------------------------------------------------------------------------------#
new_output <- data.frame(
  Rationale = out_table$Rationale,
  catches = round(out_table$Catches),
  F = out_table$Finn,
  SSB = round(out_table$ssb_pred*1000),
  SSB_change = out_table$ssbchange,
  catch_change = out_table$Catchchange,
  advice_change = out_table$TACchange,
  probability = out_table$risc*100
)

new_output$F<-icesAdvice::icesRound(new_output$F)
new_output$SSB_change<-icesAdvice::icesRound(new_output$SSB_change)
new_output$catch_change <- ices_round_capped(new_output$catch_change)
new_output$advice_change <- ices_round_capped(new_output$advice_change)


new_output$probability<-icesAdvice::icesRound(new_output$probability)



names(new_output)<-c('Rationale',
                     paste0('Total Catch (',max(fit$data$years)+1,')'),
                     paste0('F(',max(fit$data$years)+1,')'),
                     paste0('SSB(',max(fit$data$years)+2,')'),
                     '% SSB change',
                     '% catch change',
                     '% advice change',
                     paste('% probability',max(fit$data$years)+2)
)
write.csv2(new_output,file='report/forecast/tab4.8.2.1b.txt')

save(out_table,new_output,file='report/forecast/forecast_options.Rda')

