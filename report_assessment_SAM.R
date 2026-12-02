## Extract results of interest, report tables

## Before: sam fit object in model/assessment
## After: csv tables of assessment output in report/assessment

rm(list=ls())

# Libraries
library(TAF)
library(stockassessment)

source('./boot/software/utils/plotSAMparams.r')    # function to plot SAM parameters
source('./boot/software/utils/correlation plot.r')  # possibly group all the plotting functoin in a single utils script

# Directories
mkdir("report/assessment")

# load fit
load("model/assessment/fit.rds", verbose = TRUE)
fit <- readRDS ("model/assessment/fit.rds")
# load retro
load("model/assessment/retro_fit.rds", verbose = TRUE)
RETRO <- readRDS ("model/assessment/retro_fit.rds")

# leave one out runs
load("model/assessment/leaveoneout.RData")
LO <- readRDS ("model/assessment/leaveoneout.rds")

# load residuals
load("model/assessment/residuals.RData")
RES <-  readRDS ("model/assessment/residuals.rds")

# load process residuals                                                                
load("model/assessment/processresiduals.RData")
RESP <-  readRDS ("model/assessment/processresiduals.rds")                      # was missing


#load data
load("model/assessment/data.RData")                                             # not needed

#define colours
colours<- palette.colors(palette="Okabe_Ito")


###############################################################################################################
####### model parameter plots
###############################################################################################################


#   SAM model run paramteres
fits<-list()
fits[[1]]<-fit
names(fits)[1] <- "my assessment"

png('report/assessment/SAMparameters.png',  width=3000, height=2500, res=400)
plotParams(fits)
dev.off()

#  paramters of the retro peels
rets<-as.list(RETRO)      # the retro peels
rets[[length(rets)+1]]  <- fit
names(rets) <- c(paste("retro", c(1:c(length(rets)-1))),"fit")

png('report/assessment/SAMparameters_retro.png',  width=3000, height=2500, res=400)
plotParams(rets)
dev.off()


#   observation variance correlation structure 
dms <- unlist(lapply (fit$rep$obsCov  ,function(x) dim(x)[1]))
flNames <- attr(fit$data, "fleetNames")

for (fleet in which(dms>1))                 # convert var-covariance matrix to correlation
{ 

#pick the age range
amin <-  fit$data$minAgePerFleet[fleet]
amax <-  fit$data$maxAgePerFleet[fleet]

varcov<- fit$rep$obsCov[[fleet]]
cor<-varcov
for (i in 1:dim(cor)[1])
{
for (j in 1:dim(cor)[1])
{
cor[i,j]  <-  varcov[i,j] /  (sqrt(varcov[i,i]) * sqrt(varcov[j,j]))
}
}
row.names(cor)   <- paste("Age", amin:amax)
cor<-t(cor)
row.names(cor)   <- paste("Age",  amin:amax)

png(paste0('report/assessment/obsCor_',flNames[fleet],'.png'),  width=3000, height=2500, res=400)
my.plotcorr(cor,upper.panel = c( "number"),main=flNames[fleet])                                  
dev.off()
}



###############################################################################################################
####### plot residuals
###############################################################################################################


# observation residuals
taf.png("report/assessment/Obs Residuals",width=1300,height=1300)
plot(RES)
dev.off()

# empirical between-age correlations by fleet, using residuals 
taf.png("report/assessment/Cor Residuals",width=1300,height=1300)
corplot(RES)
dev.off()

# observed vs predicted values for each fleet
for(f in 1:fit$data$noFleets){
  taf.png(paste("report/assessment/Fleet_",f,"_observed_predicted_fleet_",f,sep=""))
  stockassessment::fitplot(fit, fleets=f)
  dev.off()
}

#process residuals
attr(RESP, 'fleetNames')[[2]]<- c("Joint sample residuals log(F)") 
taf.png("report/assessment/Process Residuals",width=1600,height=1500)
plot(RESP)
dev.off()



###############################################################################################################
####### assessment uncertainty
###############################################################################################################



 # SD in log(R)
taf.png("report/assessment/sdR")
idx <- names(fit$sdrep$value) == "logR"
sdLogR<-fit$sdrep$sd[idx]
plot(fit$data$years,sdLogR[1:fit$data$noYears], ylim = c(0, max(sdLogR[1:fit$data$noYears], na.rm = TRUE) * 1.05),xlab="Year",ylab="sdLogR", pch=16,type="b")
dev.off()

taf.png("report/assessment/sdSSB")
idx <- names(fit$sdrep$value) == "logssb"
sdLogSSB<-fit$sdrep$sd[idx]
plot(fit$data$years,sdLogSSB[1:fit$data$noYears], ylim = c(0, max(sdLogSSB[1:fit$data$noYears], na.rm = TRUE) * 1.05),xlab="Year",ylab="sdLogSSB", pch=16,type="b")
dev.off()

taf.png("report/assessment/sdF")
idx <- names(fit$sdrep$value) == "logfbar"
sdLogF<-fit$sdrep$sd[idx]
plot(fit$data$years,sdLogF[1:fit$data$noYears], ylim=c(0,0.5),xlab="Year",ylab="sdLogF", pch=16,type="b")
dev.off()


###############################################################################################################
####### leave one out and retros
###############################################################################################################

# leave one out runs
taf.png("report/assessment/Leaveoneout", width=2200, height=1500)
par(mfrow=c(2,2),mar = c(5,5,1,1))
catchplot(LO, xlab="Year")
recplot(LO, xlab="Year", drop=1)
fbarplot(LO, xlab="Year")
ssbplot(LO,xlab="Year")
dev.off()

# retros
# decide for each variable whether final year is included in mohn's rho calculation
mlag0<-stockassessment::mohn(RETRO, lag=0)
mlag1<-stockassessment::mohn(RETRO, lag=1)

taf.png("report/assessment/Retro")
par(mfrow=c(2,2),mar = c(4,4,1,1))
catchplot(RETRO,xlab="Year",las=0)
recplot(RETRO,xlab="Year", las=0, drop=1)
legend("topright", legend=round(mlag1[1],3), bty="n")
fbarplot(RETRO, las=0, drop=1, xlab="Year")
legend("topright", legend=round(mlag1[3],3), bty="n")
ssbplot(RETRO,xlab="Year", las=0, drop=0)
legend("topright", legend=round(mlag0[2],3), bty="n")
dev.off()


###############################################################################################################
# assessment output
###############################################################################################################

# TSB proportions at age

png('report/assessment/totalbiomass at age prop.png',  width=3000, height=2500, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
barplot(prop.table(t(fit$data$stockMeanWeight*ntable(fit)),margin=2),xlab="Year",ylab="Proportion Total stock biomass at age", space=0,legend=T,col=colours[1:dim(ntable(fit))[2]], args.legend = list(x = "topleft"))
dev.off()


# Proportion SSB at age
Z<- fit$data$propM * fit$data$natMor  +  fit$data$propF[,,1] * faytable(fit)         # mortality occuring before spawning

png('report/assessment/SSB at age prop.png',  width=3000, height=2500, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
barplot(prop.table(t(fit$data$stockMeanWeight*fit$data$propMat*ntable(fit)*exp(-Z)),margin=2),ylab="Proportion SSB at age", xlab="Year",space=0,legend=T,col=colours[1:dim(ntable(fit))[2]], args.legend = list(x = "topleft"))
dev.off()


# stock summary
taf.png("report/assessment/Stocksummary", width=2200, height=1500)
par(mfrow=c(2,2),mar = c(4,4,1,1))
catchplot(fit,xlab="Year",las=0)
recplot(fit,xlab="Year",las=0,drop=1,addCI=TRUE)
fbarplot(fit,xlab="Year",partial=F,addCI=TRUE)
ssbplot(fit,addCI=T,xlab="Year", las=0)
dev.off()




#spanwing stock recruit realtionship
taf.png("report/assessment/SR")
srplot(fit)
dev.off()



# plot recruits/SSB

ssb<-summary(fit)[,"SSB"]                                                                            ### need adjustment for recruitment age not 0
rec<-ntable(fit)[,"2"]
taf.png("report/assessment/Rec_per_SSB.png")
plot(fit$data$years,log(rec/ssb),type='b',xlab="Year",ylab="ln(Recruits/SSB) ",cex.lab=1.5)
dev.off()


# Selectivity of the Fishery
taf.png("report/assessment/Fig_Fishselectivity")
sel <- t(faytable(fit)/fbartable(fit)[,1])
sel[is.na(sel)]<-0
op <- par(mfrow=c(3,3), mai=c(0.4,0.4,0.3,0.3), oma=c(3,3,0,0))
age.sel<-as.integer(rownames(sel))
for(i in round(seq(1,dim(sel)[2],length=9))){
  plot(age.sel, sel[,i], type="l", xlab="", ylab="", lwd=1.5, ylim=c(0,max(sel)))
  if (i+1<dim(sel)[2])try(lines(age.sel, sel[,i+1], col="red", lwd=1.5))
  if (i+2<dim(sel)[2]) try(lines(age.sel, sel[,i+2], col="blue", lwd=1.5))
  if (i+3<dim(sel)[2]) try(lines(age.sel, sel[,i+3], col="green", lwd=1.5))
  legend("topleft",paste(c(colnames(sel)[i],colnames(sel)[i+1],colnames(sel)[i+2],colnames(sel)[i+3])), lty=rep(1,4), col=c("black","red","blue","green"),bty="n")
}
mtext("Age", 1, outer=T, line=1)
mtext("F/Fbar", 2, outer=T, line=1)

dev.off()


taf.png("report/assessment/Fig_partial_F")
F<-faytable(fit)
matplot(rownames(F),F,lty=1:ncol(F),col=colours[1:ncol(F)], type='l', xlab='Year', lwd=3)
legend('topright', col=colours[1:ncol(F)], lty=1:ncol(F), legend=colnames(F), bty='n', lwd=3)

dev.off()


###########################################################################################################
#Tables

# F at age
faytab <- faytable(fit)
ftab<-round(faytab,3)
write.taf(ftab,"F_SAM.csv", dir="report/assessment", row.names=TRUE)

# N at age
ntab <- ntable(fit)
ntab <-round(ntab)
write.taf(ntab,"N_SAM.csv", dir="report/assessment", row.names=TRUE)

# Summary Table
tsb    <- round(tsbtable(fit))

tabsummary<- data.frame(summary(fit), tsb)
tsb<-data.frame(tsb)

colnames(tabsummary)<-c("R", "R_Low","R_High","SSB","SSB_Low","SSB_High","Fbar","Fbar_Low","Fbar_High","TSB","TSB_Low","TSB_High")
write.taf(tabsummary,"Summary_SAM.csv", dir="report/assessment", row.names=TRUE)

# summary catch
catab  <- catchtable(fit)
colnames(catab) <- c("Catch","Catch_Low", "Catch_High")
catab<-round(catab)
write.taf(catab,"Summary_SAM_catch.csv", dir="report/assessment", row.names=TRUE)

ptab <- partable(fit)
ptab<-xtab2taf(ptab)
ptab[,-1]<-round(ptab[,-1],3)
colnames(ptab)[1]<-" "
write.taf(ptab,"SAM_model_parameters.csv",dir="report/assessment")


