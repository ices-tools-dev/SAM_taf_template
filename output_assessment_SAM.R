## Extract results of interest, write TAF output tables

## Before: sam fit object in model/assessment
## After: csv tables and png of assessment output in output/assessment

# Libraries
library(TAF)
library(stockassessment)

# Directories
mkdir("output/assessment")

# load fit
fit <- readRDS("model/assessment/fit.rds")

# load retro
RETRO <- readRDS("model/assessment/retro_fit.rds")

# leave one out runs
LO <- readRDS("model/assessment/leaveoneout.rds")

# load residuals
RES <- readRDS("model/assessment/residuals.rds")
RESP <- readRDS("model/assessment/procres.rds")

# define colours for plots
colours<- palette.colors(palette="Okabe_Ito")


#==================================================================
# Make tables - assessment
#==================================================================

# Model Parameters
partab <- partable(fit)

# Fs
fatage <- faytable(fit)
fatage <- as.data.frame(fatage)

# Ns
natage <- as.data.frame(ntable(fit))

# Catch
catab <- as.data.frame(catchtable(fit))
colnames(catab) <- c("Catch", "Catch Low", "Catch High")


# Summary Table
# summary(fit) rounds its values, so the tables are used at full precision
tab.summary <- as.data.frame(cbind(rectable(fit), ssbtable(fit), fbartable(fit)))
colnames(tab.summary)[c(1, 4, 7)] <- colnames(summary(fit))[c(1, 4, 7)]
colnames(tab.summary)[2:3] <- c("R Low","R High")
colnames(tab.summary)[5:6] <- c("SSB Low","SSB High")
colnames(tab.summary)[8:9] <- c("Fbar Low","Fbar High")

if (max(row.names(tab.summary)) > max(row.names(catab))) {
  # Separate assessment year summary results for stocks with an in-year survey
  intyr.row <- cbind(tab.summary[nrow(tab.summary), ],
    data.frame(Catch = NA,"Catch Low" = NA,"Catch High" = NA))
  
  colnames(intyr.row) <- gsub("\\.", " ", colnames(intyr.row))
  
  tab.summary <- cbind(tab.summary[-nrow(tab.summary), ],catab)
  tab.summary <- rbind(tab.summary, intyr.row)
  
} else {
  tab.summary <- cbind(tab.summary, catab)
}


# Both lags, as the retro plot in the report uses lag 1 for R and Fbar and
# lag 0 for SSB
mohns_rho <- data.frame(lag = c(0, 1),
                        rbind(mohn(RETRO, lag = 0), mohn(RETRO, lag = 1)),
                        check.names = FALSE)

# Model table: log-likelihood, number of parameters, AIC
modtab <- as.data.frame(modeltable(fit))

# Survey catchability at age, with standard deviation
qtab <- qtable(fit)
qtab <- data.frame(Fleet = rownames(qtab), as.data.frame(unclass(qtab)),
                   check.names = FALSE)
qtab_sd <- attr(qtable(fit), "sd")
qtab_sd <- data.frame(Fleet = rownames(qtab_sd), as.data.frame(qtab_sd),
                      check.names = FALSE)

# Row names as a named first column
partab <- data.frame(Parameter = rownames(partab), partab, check.names = FALSE)
tab.summary <- data.frame(Year = rownames(tab.summary), tab.summary,
                          check.names = FALSE)
natage <- data.frame(Year = rownames(natage), natage, check.names = FALSE)
fatage <- data.frame(Year = rownames(fatage), fatage, check.names = FALSE)

## Write tables to output directory
write.taf(c("modtab", "qtab", "qtab_sd"), dir = "output/assessment")

write.taf(
  c("partab", "tab.summary", "natage", "fatage", "mohns_rho"),
  dir = "output/assessment"
)

#==================================================================
# Make plots - assessment
#==================================================================

# stock summary
taf.png("output/assessment/Stock_summary", width=2200, height=1500)
par(mfrow=c(2,2),mar = c(4,4,1,1))
catchplot(fit,xlab="Year",las=0)
recplot(fit,xlab="Year",las=0,drop=1,addCI=TRUE)
fbarplot(fit,xlab="Year",partial=F,addCI=TRUE)
ssbplot(fit,addCI=T,xlab="Year", las=0)
dev.off()

#observation residuals
taf.png("output/assessment/OSA_residuals",width=1300,height=1300)
plot(RES)
dev.off()

# process residuals
attr(RESP, 'fleetNames')[[2]]<- c("Joint sample residuals log(F)") 
taf.png("output/assessment/Process_residuals",width=1600,height=1500)
plot(RESP)
dev.off()



#observed vs predicted values for each fleet
for(f in 1:fit$data$noFleets){
  taf.png(paste("output/assessment/Fleet_",f,"_observed_predicted_fleet_",f,sep=""))
  stockassessment::fitplot(fit, fleets=f)
  dev.off()
}

# leave one out runs
taf.png("output/assessment/Leave_one_out", width=2200, height=1500)
par(mfrow=c(2,2),mar = c(5,5,1,1))
catchplot(LO, xlab="Year")
recplot(LO, xlab="Year", drop=1)
fbarplot(LO, xlab="Year")
ssbplot(LO,xlab="Year")
dev.off()

# retros
# Important! Decide for each variable whether final year is included in mohn's rho calculation (i.e. lag = 0 or lag =1)
# print(mohns_rho) # values for lag=0 and lag=1 are in mohns_rho object

taf.png("output/assessment/Retro")
par(mfrow=c(2,2),mar = c(4,4,1,1))
catchplot(RETRO,xlab="Year",las=0)
recplot(RETRO,xlab="Year", las=0, drop=1)
legend("topright", legend=round(mohns_rho[2,2],3), bty="n")
fbarplot(RETRO, las=0, drop=1, xlab="Year")
legend("topright", legend=round(mohns_rho[2,4],3), bty="n")
ssbplot(RETRO,xlab="Year", las=0, drop=0)
legend("topright", legend=round(mohns_rho[1,3],3), bty="n")
dev.off()

#spawning stock recruit relationship
taf.png("output/assessment/SR")
srplot(fit)
dev.off()

# SD in log(R)
taf.png("output/assessment/sdR")
idx <- names(fit$sdrep$value) == "logR"
sdLogR<-fit$sdrep$sd[idx]
plot(fit$data$years,sdLogR[1:fit$data$noYears], ylim=c(0,0.5),xlab="Year",ylab="sdLogR", pch=16)
dev.off()

# plot recruits/SSB
ssb<-summary(fit)[,"SSB"]
rec<-ntable(fit)[,1]
taf.png("output/assessment/Rec_per_SSB.png")
plot(fit$data$years,log(rec/ssb),type='b',xlab="Year",ylab="ln(Recruits/SSB) ",cex.lab=1.5)
dev.off()


# Selectivity of the Fishery
taf.png("output/assessment/Fishery_selectivity")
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


taf.png("output/assessment/Partial_F")
Fay<-faytable(fit)
matplot(rownames(Fay),Fay,lty=1:ncol(Fay),col=colours[1:ncol(Fay)], type='l', xlab='Year', lwd=3)
legend('topright', col=colours[1:ncol(Fay)], lty=1:ncol(Fay), legend=colnames(Fay), bty='n', lwd=3)

dev.off()


#plot results
#biomass proportions at age
png('output/assessment/Prop_at_age_totalBiomass.png',  width=3000, height=2500, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
barplot(prop.table(t(fit$data$stockMeanWeight*ntable(fit)),margin=2),xlab="Year",ylab="Proportion Total stock biomass at age", space=0,legend=T,col=colours[1:dim(fit$data$stockMeanWeight)[2]], args.legend = list(x = "topleft"))
dev.off()

png('output/assessment/Prop_at_age_SSB.png',  width=3000, height=2500, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
barplot(prop.table(t(fit$data$stockMeanWeight*fit$data$propMat*ntable(fit)),margin=2),ylab="Proportion SSB at age", xlab="Year",space=0,legend=T,col=colours[1:dim(fit$data$stockMeanWeight)[2]], args.legend = list(x = "topleft"))
dev.off()


# Observation correlation
taf.png("output/assessment/corplot")
corplot(fit)
dev.off()

# Survey catchability at age
taf.png("output/assessment/catchability")
qtableplot(qtable(fit))
dev.off()

# Stock numbers at age
age_colours <- function(n) rep_len(colours, n)

taf.png("output/assessment/n_at_age", width = 2200, height = 1500)
par(mfrow = c(1, 1), mar = c(4, 4, 1, 1))
barplot(t(ntable(fit)), xlab = "Year", ylab = "Stock numbers at age", space = 0,
        legend = TRUE, col = age_colours(ncol(ntable(fit))),
        args.legend = list(x = "topleft", bty = "n", ncol = 3))
dev.off()

# Jitter, when run in model_assessment_SAM.R
if (file.exists("model/assessment/jitter.rds")) {
  taf.png("output/assessment/jitter")
  plot(readRDS("model/assessment/jitter.rds"))
  dev.off()
}

