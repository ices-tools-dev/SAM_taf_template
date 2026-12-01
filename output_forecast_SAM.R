#------------------------------------------------------------------------------#
# output_forecast_SAM.R
#
# Make the forecast tables
#
# Before: model/forecast/forecast*.Rda, model/forecast/forecast_settings.Rda,
#         model/assessment/fit.Rda
# After:  output/forecast/4.8.1.1a.txt, 4.8.1.1b.txt, tab4.8.2.1a.txt,
#         tab4.8.2.1b_alternative.txt, out_table.Rda
#
# Chapters:
#  1. Setup
#  2. Build output table (per-scenario rows -> out_table)
#  3. Input/output tables (4.8.1.1a/b, 4.8.2.1a)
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
library(quarto)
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

TAF::mkdir('output/forecast')


#------------------------------------------------------------------------------#
#Basis table
#------------------------------------------------------------------------------#
load('model/forecast/forecast.Rda')
basis <- data.frame(
  'SSB_intermediat' = round(median(tt_stochastic[[1]]$ssb)),
  catch_intermediat = round(median(tt_stochastic[[1]]$catch)*1000),
  'SSB_forecast'=median(tt_stochastic[[2]]$ssb),
  'FbarW_intermediat'=round(median(tt_stochastic[[1]]$fbar),digits = 3),
  'Recruitment'=paste(round(c(median(tt_stochastic[[1]]$rec),
                              median(tt_stochastic[[2]]$rec),
                              median(tt_stochastic[[3]]$rec))/1000,digits = 3),
                      sep = ',')
)





#================================================================================#
# 2. BUILD OUTPUT TABLE
#================================================================================#
#================================================================================#
out_table <- c()



#------------------------------------------------------------------------------#
#Management plan
#------------------------------------------------------------------------------#
out_table <- rbind(out_table, build_output_row('model/forecast/forecast.Rda','management strategy',
                                              blim,TAC,nation_quota,basis[1,],
                                              basis='F=0.14',finn=round(new_F,3)))



#------------------------------------------------------------------------------#
#FMSY approach
#------------------------------------------------------------------------------#
out_table <- rbind(out_table, build_output_row('model/forecast/forecast_MSY.Rda','MSY approach',
                                              blim,TAC,nation_quota,basis[1,],
                                              basis='F=0.21',finn=new_Fmsy))


#------------------------------------------------------------------------------#
#Zero catch
#------------------------------------------------------------------------------#
out_table <- rbind(out_table, build_output_row('model/forecast/forecast_0catch.Rda','Zero Catch',
                                              blim,TAC,nation_quota,basis[1,],
                                              basis='F=0',finn=0))


#------------------------------------------------------------------------------#
# Fpa
#------------------------------------------------------------------------------#
out_table <- rbind(out_table, build_output_row('model/forecast/forecast_Fpa.Rda','Fpa',
                                              blim,TAC,nation_quota,basis[1,],
                                              basis='F=Fpa',finn=fmsy))


#------------------------------------------------------------------------------#
#SSB = BLIM
#F was already solved (find_F_for_target_ssb()) to hit blim from the outside,
#and checked to within 0.5% right after forecast_Blim.Rda was created above -
#this re-check just confirms build_output_row() picked up the same realised
#value. Once confirmed, ssb_pred is overridden to the exact target (blim)
#rather than the realised simulated median, so the presentation table
#(new_output$SSB below) shows the clean reference point value (2286000) -
#the 0.5% check above is what justifies treating them as the same number.
#------------------------------------------------------------------------------#
row_blim <- build_output_row('model/forecast/forecast_Blim.Rda','SSB=Blim',
                             blim,TAC,nation_quota,basis[1,],
                             target=blim)
rel_diff <- abs(row_blim$ssb_pred-blim)/blim
cat(sprintf('SSB=Blim: ssb_pred=%s, blim=%s, diff=%s%%\n',
           row_blim$ssb_pred, blim, round(rel_diff*100,2)))
stopifnot('SSB=Blim row does not match the converged forecast'=rel_diff<=0.005)
row_blim$ssb_pred <- blim
out_table <- rbind(out_table, row_blim)


#------------------------------------------------------------------------------#
#SSB = Bpa
#Same check and ssb_pred override as SSB=Blim above.
#------------------------------------------------------------------------------#
row_bpa <- build_output_row('model/forecast/forecast_Bpa.Rda','SSB=MSY Btrigger',
                            blim,TAC,nation_quota,basis[1,],
                            target=msy_btrigger)
rel_diff <- abs(row_bpa$ssb_pred-msy_btrigger)/msy_btrigger
cat(sprintf('SSB=MSY Btrigger: ssb_pred=%s, msy_btrigger=%s, diff=%s%%\n',
           row_bpa$ssb_pred, msy_btrigger, round(rel_diff*100,2)))
stopifnot('SSB=MSY Btrigger row does not match the converged forecast'=rel_diff<=0.005)
row_bpa$ssb_pred <- msy_btrigger
out_table <- rbind(out_table, row_bpa)


#------------------------------------------------------------------------------#
#FbarW = Status quo
#------------------------------------------------------------------------------#
out_table <- rbind(out_table, build_output_row('model/forecast/forecast_SQ.Rda','SQ',
                                              blim,TAC,nation_quota,basis[1,],
                                              basis=paste0('F=',f_sq),finn=f_sq))






#================================================================================#
# 3. INPUT/OUTPUT TABLES
#================================================================================#
#================================================================================#

#------------------------------------------------------------------------------#
#Write input table
#------------------------------------------------------------------------------#
load('model/forecast/forecast.Rda')
tmp <- data.frame(
  age=min(fit2$data$minAgePerFleet):max(fit2$data$maxAgePerFleet),
  stockno = round(as.numeric(tail(ntable(fit2),1))),
  natmort=as.numeric(tail(fit2$data$natMor,1)),
  maturity=as.numeric(tail(fit$data$propMat,1)),
  PropM=as.numeric(tail(fit2$data$propM,1)),
  PropF=as.numeric(tail(fit2$data$propF,1)),
  SWeight=as.numeric(round(tail(fit2$data$stockMeanWeight,1),digits = 3)),
  Explot = as.numeric(round(tail(faytable(fit),1),3)),
  CWeight=round(colMeans(tail(fit2$data$catchMeanWeight,3)),digits = 3)
)
write.csv2(tmp,
           file='output/forecast/4.8.1.1a.txt'
)



#------------------------------------------------------------------------------#
#Write second input table
#SWeight here is an assumption for the forecast years (no real 2026/2027
#data exists yet), taken as the mean of the last 3 observed years - not
#just the latest single year like table 4.8.1.1a. Bug fix: this was
#missing the tmp$ prefix, so it computed the 3-year mean but never
#actually stored it in tmp$SWeight - the column silently kept table
#4.8.1.1a's single-latest-year value instead. Confirmed against last
#year's published WGWIDE report, where the two tables' "Weight in stock"
#columns are genuinely different.
#------------------------------------------------------------------------------#
tmp$stockno[-1]<-NA
tmp$stockno[1]<-round(median(tt_stochastic[[2]]$rec))
tmp$maturity <- as.numeric(head(tail(fit2$data$propMat,n=3),n=1))
tmp$maturity2 <- as.numeric(tail(head(tail(fit2$data$propMat,n=3),n=2),n=1))
tmp$SWeight <- round(colMeans(tail(fit2$data$stockMeanWeight,3)),digits = 3)
write.csv2(
  tmp,
  file='output/forecast/4.8.1.1b.txt'
)






#------------------------------------------------------------------------------#
#Handle table 4.8.2.1
#------------------------------------------------------------------------------#
load('model/forecast/forecast.Rda')



oout <- data.frame(
  'SSB_intermediat' = paste(round(tail(ssbtable(fit),n=1)[1]/1000,digits=3)),
  'catch_intermediat' = round(median(tt_stochastic[[1]]$catch)*1000),
  'SSB_next' = paste(round(median(tt_stochastic[[2]]$ssb)/1000,digits=3)),
  'FbarW_intermediat'=paste(round(median(tt_stochastic[[1]]$fbar),digits = 3)),
  'rec_intermediat' = round(tail(rectable(fit),n=1)[1]),
  'rec_next' = round(median(tt_stochastic[[2]]$rec)),
  'rec_next2' = round(median(tt_stochastic[[3]]$rec))
)



write.csv2(t(oout),file = 'output/forecast/tab4.8.2.1a.txt')




load('model/forecast/forecast.Rda')

caa <- stockassessment::read.ices(taf.data.path('sam_data', 'caa.txt'))
caa <- tail(caa)
for(i in 1:nrow(caa)){
  caa[i,]<-caa[i,]/max(caa[i,])
}
caa <- reshape2::melt(caa)
names(caa)<- c('year','age','caa')

dd <- c()
for(i in 1:length(tt_stochastic)){
  tmp<- data.frame(age=2:12,
                   caa = rowSums(tt_stochastic[[i]]$catchatage),
                   year = tt_stochastic[[i]]$year)
  tmp$caa<-tmp$caa/max(tmp$caa)
  dd <-rbind(dd,tmp)
}
dd<-rbind(dd,caa)

data_matrix <- reshape2::dcast(dd, age ~ year, value.var = "caa")

rel <- round((sweep(data_matrix[,-1], 2, colSums(data_matrix[,-1]), FUN = "/"))*100)
rel <- cbind(age = data_matrix$age, rel)
years <- colnames(rel)[-1]              # alle årskolonner
last_two <- head(tail(years, 4),2)             # de to siste, generisk
result <- rel[, c("age", last_two)]
result


write.csv2(out_table,file='output/forecast/tab4.8.2.1b_alternative.txt')
save(out_table,file='output/forecast/out_table.Rda')


rectable(fit)
ssbtable(fit)
compute_FbarW(fit_old)
compute_FbarW(fit)
ssbtable(fit_old)
ssbtable(fit)

