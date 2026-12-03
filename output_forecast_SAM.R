## Extract results of interest, write TAF output tables

## Before: SAM forecast object in model/forecast
## After: forecast results in .txt files in output/forecast

rm(list=ls())

# Libraries
library(TAF)
library(stockassessment)

# Directories
mkdir("output/forecast")

# load assessment model
fit <- readRDS("model/assessment/fit.rds") ## load SAM model


# load forecast object
load("model/forecast/forecast.RData", verbose = TRUE)
FC<-ls.forecast

# load reference points - only Blim needed
refpts_path <- "boot/data/reference_points/refpts.RData" ## path to the reference points
if (file.exists(refpts_path)) {
  load(file = refpts_path)
} else {
  ## Reference points input values
Blim =   3067017                                                     # should be save from the model_forecast_SAM.R script
}

# Settings - years for indexing                                      # should be save from the model_forecast_SAM.R script
base.yr <- max(fit$data$years)
assess.yr <- 2026
advice.yr <- base.yr + 1                                                                              # required adjustment  for the mackerel as base year is also current year
int.yr <- base.yr                                                                                     # required adjustment  for the mackerel as base year is also current year
advice.yrp1 <- advice.yr + 1
base.yr <- as.character(base.yr)
nosim <- 20000
year.base <- as.numeric(base.yr)
ave.years <- max(fit$data$years) - (1:3) 
rec.years <- 2017:max(fit$data$years)  

#  other necessary value                                             # should be save from the model_forecast_SAM.R script
TAC      <-     398186
Cur.Adv  <-     174357



# update scenarios that hit SSB targets with results from optimiser (if needed)
scen_num <- which(grepl(paste0("then SSB(", advice.yr+1, ") = "),
                        names(FC), fixed = TRUE))
FC[scen_num] <- FC2

#==================================================================
# Write out forecast scenario tables
#==================================================================

writeLines("", con = "output/forecast/tab_forecasts.txt", sep = "\t")
for(i in seq(FC)){
  f <- FC[[i]]
  fc_tab <- attr(f, "tab")
  fc_lab <- attr(f, "label")
  tmp <- as.data.frame(fc_tab)
  tmp <- cbind(data.frame("scenario" = fc_lab), tmp)
  tmp <- xtab2taf(tmp)
 
  fc_tab <- xtab2taf(fc_tab)
  fc_lab <- gsub(pattern = '*', replacement = "star", x = fc_lab, fixed = TRUE)
  fc_lab <- gsub(pattern = ",", replacement = "", x = fc_lab, fixed = TRUE)
  fc_lab <- gsub(pattern = "+", replacement = "plus", x = fc_lab, fixed = TRUE)
  fc_lab <- gsub(pattern = "-", replacement = "minus", x = fc_lab, fixed = TRUE)
  fc_lab <- gsub(pattern = "=", replacement = "equals", x = fc_lab, fixed = TRUE)
  fc_lab <- gsub(pattern = "%", replacement = "perc", x = fc_lab, fixed = TRUE)
  fc_lab <- gsub(pattern = " ", replacement = "_", x = fc_lab, fixed = TRUE)
  fname <- paste0("tab_fc_", fc_lab, ".csv")
  
  write.taf(fc_tab, file.path("output/forecast", fname))
  
  write.table(x = paste("\n", attr(f,"label")), file = "output/forecast/tab_forecasts.txt", append = TRUE,
              row.names = FALSE, col.names = FALSE, quote = FALSE, sep = "\t")
  write.table(x = fc_tab, file="output/forecast/tab_forecasts.txt", append = TRUE,
              row.names = FALSE, col.names = TRUE, quote = FALSE, sep = "\t")
}

#==================================================================
# Calculate probability of falling below Blim
#==================================================================

yrs <- unlist(lapply(FC[[1]],function(x){return(x$year)}))

tmp <- lapply(names(FC),function(x){
  idx <- which(yrs %in% assess.yr)
  pr.intyr <- sum(FC[[x]][[idx]]$ssb < Blim)/length(FC[[x]][[2]]$ssb)
  
  idx <- which(yrs %in% advice.yr)
  pr.tacyr <- sum(FC[[x]][[idx]]$ssb < Blim)/length(FC[[x]][[3]]$ssb)
  
   idx <- which(yrs %in% (advice.yr+1))
  pr.ssbyr <- sum(FC[[x]][[idx]]$ssb < Blim)/length(FC[[x]][[3]]$ssb)                           ### FC[[x]][[4]] didn't work for me, there is not 4th year
  
  df<-data.frame(year=assess.yr:(assess.yr+2),prob=c(pr.intyr,pr.tacyr,pr.ssbyr))
})
names(tmp) <- names(FC)

ssb_blim_prob <- do.call(rbind,tmp)
ssb_blim_prob$scenario <- gsub(".{2}$", "", row.names(ssb_blim_prob))
row.names(ssb_blim_prob) <- NULL

# reorder
ssb_blim_prob <- ssb_blim_prob[,c("scenario","year","prob")]

write.taf(c("ssb_blim_prob"), dir = "output/forecast", row.names = FALSE, quote=TRUE)

#==================================================================
# Export forecast results for MAP with step 0.1:
#==================================================================
# Table to detail catch options for F=0 to F=Fmsy at 0.1 invervals.
# Might not be needed for every stock.

mapIdx <- grepl(pattern = "^Fsq, then FMSY = [.[:digit:]]+$",
                names(FC))

res <- lapply(FC[mapIdx],
              function(x)
              {
                fc_tab <- attr(x, "tab")
                fc_lab <- attr(x, "label")
                tmp <- as.data.frame(fc_tab)
                tmp <- cbind(data.frame("scenario" = fc_lab),
                             year = row.names(tmp),
                             tmp)
                row.names(tmp) <- NULL
                return(tmp)
              })#, simplify = FALSE, USE.NAMES = FALSE)
resFmap <- do.call(rbind, res)

row.names(resFmap) <- NULL

write.csv(resFmap[resFmap$year %in% advice.yr, ],
          file = file.path("output/forecast", "Large_F_range_forecast.csv"))




#==================================================================
# prepare table for the advice sheet
#==================================================================


tab <- lapply(FC , function(fc) 
{
res <- attr(fc,"shorttab")
res<-as.data.frame(res)
pBlim <- c()
for (fy in 1:3)  pBlim[fy] <- sum(fc[[fy]]$ssb < Blim)/length(fc[[fy]]$ssb)
res[paste(attr(fc,"label"),"pBlim",sep=":"),] <-  pBlim
return(res)
})

tab <- do.call("rbind",tab)
ref <- do.call("rbind",strsplit(row.names(tab),":"))
ref<-as.data.frame(ref)
names(ref) <- c("option","quant")

tab<-cbind(ref,tab)
row.names(tab) <- NULL



# table for intermediate year  (table 1 advice sheet)
imy <- subset(tab[,1:3] , option == unique(option)[[1]])
R <- rectable(fit)[,1]
R <- R[as.character(rec.years)]         # 
R_geoMean <- exp(mean(log(R)))               # geomean is reported in advice sheet
imy$'2027' [imy$quant == "rec"]  <- R_geoMean

imy  <- tidyr::gather(imy , key = year , value = value , 3:4)
imy  <- imy[complete.cases(imy), ]


write.csv(imy,
          file = file.path("output/forecast", "AdviceShetTable1.csv"))



# catch option table
  opts             <- unique(tab$option)
  catchImYr        <- subset(tab, quant == "catch" )[,as.character(int.yr)]
  catchAdvYr       <- subset(tab, quant == "catch" )[,as.character(advice.yr)]
  fbarAdvYr        <- subset(tab, quant == "fbar" )[,as.character(advice.yr)]
  ssbAdvYr         <- subset(tab, quant == "ssb" )[,as.character(advice.yr)]
  ssbAdvYrp1       <- subset(tab, quant == "ssb" )[,as.character(advice.yrp1)]
  chgssb           <- round( 100 *(ssbAdvYrp1 - ssbAdvYr) / ssbAdvYr,2 )
  chcatch          <- round( 100 *(catchAdvYr - TAC) / TAC, 2 )
  chAdv            <- round( 100 *(catchAdvYr - Cur.Adv) / Cur.Adv, 2 )
  pblim            <- subset(tab, quant == "pBlim" )$'2028'
  
 
options <- data.frame(
  options = opts,
  catchAdvYr,
  fbarAdvYr,
  ssbAdvYr,
  ssbAdvYrp1,
  chgssb,
  chcatch,
  chAdv,
  pblim
)

names(options) <- c(
  "options",
  paste("Total Catch", advice.yr),
  "Fage4-8",
  paste("SSB", advice.yr),
  paste("SSB", advice.yrp1),
  "% change SSB",
  "% change Catch",
  "% change Advice",
  paste0("p(SSB(", advice.yrp1, ")<Blim)")
)
                      
write.csv(options , file = file.path("output/forecast", "AdviceShetTable2.csv"))





#==================================================================
# age composition of future catches and SSB
#==================================================================


# chose the basis for the advice
AdvFC <- FC[[1]]

# extract future medians of future Ns and Fs at age from the  simulations
sims<-lapply(as.list(1:3), function(y)

{ 
# year to extract
dim(AdvFC[[y]]$sim) # all iterations logN and logF at age with rows=iterations, columns=logN and then logF
fit <- attr(AdvFC, "fit") # the fit of the model was saved as attribute, can be used to get the model configuration
idx <- (fit$conf$minAge: fit$conf$maxAge)-(fit$conf$minAge-1)     # ages to extract logN
logN <- AdvFC[[y]]$sim[,idx] 
logF <- AdvFC[[y]]$sim[,(max(idx)+1):ncol(AdvFC[[y]]$sim)]        # note that there are less ages here since some of the Fstates are binded
                                                                  # see for example :  fit$conf$keyLogFsta[1,]
caa <- AdvFC[[y]]$catchatage
# transform, get median, clean up
logN<-as.data.frame(logN)
names(logN)<-fit$conf$minAge: fit$conf$maxAge
N<-exp(logN)
N<-apply(N,2,median)

logF<-as.data.frame(logF)
names(logF)<-fit$conf$minAge:c(fit$conf$minAge+dim(logF)[2]-1)
F.<-exp(logF)
F.<-apply(F.,2,median)

Caa <- apply(caa,1,median)

res <- list(N=N,F.=F.,caa=Caa)
})

# make tables
Ns <- round(rbind(sims[[1]]$N,rbind(sims[[2]]$N,sims[[3]]$N)),0)
rownames(Ns) <- as.character(int.yr:advice.yrp1)
Fs <- round(rbind(sims[[1]]$F.,rbind(sims[[2]]$F.,sims[[3]]$F.)),3)
rownames(Fs) <- as.character(int.yr:advice.yrp1)
caa   <- round(rbind(sims[[1]]$caa,rbind(sims[[2]]$caa,sims[[3]]$caa)),0)
rownames(caa) <- as.character(int.yr:advice.yrp1)

# fix the age range for the Fs                                                  # this needs to be made automatic, using the keyLogFsta configuration
Fs<-cbind(Fs,Fs[,10])

# export
  write.table(x = paste("\n", "forecast N-at-age"), 
              file = "output/forecast/forecast_detailed.txt", append = F,
              row.names = FALSE, col.names = FALSE, quote = FALSE, sep = "\t")
  write.table(x = Ns, 
              file="output/forecast/forecast_detailed.txt", append = TRUE,
              row.names = FALSE, col.names = TRUE, quote = FALSE, sep = "\t")
  write.table(x = paste("\n", "forecast F-at-age"), 
              file = "output/forecast/forecast_detailed.txt", append = TRUE,
              row.names = FALSE, col.names = FALSE, quote = FALSE, sep = "\t")
  write.table(x = Fs, 
              file="output/forecast/forecast_detailed.txt", append = TRUE,
              row.names = FALSE, col.names = TRUE, quote = FALSE, sep = "\t")
  write.table(x = paste("\n", "forecast catch-at-age"), 
              file = "output/forecast/forecast_detailed.txt", append = TRUE,
              row.names = FALSE, col.names = FALSE, quote = FALSE, sep = "\t")
  write.table(x = caa, 
              file="output/forecast/forecast_detailed.txt", append = TRUE,
              row.names = FALSE, col.names = TRUE, quote = FALSE, sep = "\t")




#==================================================================
# plot age composition of future catches and SSB
#==================================================================

# get future biol
nm   <- apply(fit$data$natMor[as.character(ave.years),],2,mean)
mat  <- apply(fit$data$propMat[as.character(ave.years),],2,mean)
cw   <- apply(fit$data$catchMeanWeight[as.character(ave.years),,1],2,mean)
sw   <- apply(fit$data$stockMeanWeight[as.character(ave.years),],2,mean)
pm   <- apply(fit$data$propM[as.character(ave.years),],2,mean)
pf   <- apply(fit$data$propF[as.character(ave.years),,1],2,mean)


# catch in advice year
Catage  <- caa[as.character(advice.yr),] * cw
                                                                                                                  # the sum across age is different from the median of the catch
# SSB advice.yrp1
SSBatage <- sw *Ns[as.character(advice.yrp1),] * exp(- pm * nm - pf *Fs[as.character(advice.yrp1),]) * mat       # the sum across age is different from the median of the SSB



SSBatage <- as.data.frame(SSBatage,drop = T)
SSBatage$age <- fit$conf$minAge: fit$conf$maxAge
SSBatage$year <- advice.yrp1
SSBatage$quant <- "SSB"
names(SSBatage)[1]<-"data"
Catage<-  as.data.frame(Catage, drop=T)
Catage$age <- fit$conf$minAge: fit$conf$maxAge
Catage$year <- advice.yr
Catage$quant <- "Catch"
names(Catage)[1]<-"data"
res<-rbind(SSBatage,Catage)
res$source <- "SAM"
res$source[res$year == as.character(advice.yr)   & res$age == fit$conf$minAge] <- paste0("R",as.character(advice.yr))
res$source[res$year == as.character(advice.yrp1) & res$age == c(fit$conf$minAge+1)] <-paste0("R",as.character(advice.yr))
res$source[res$year == as.character(advice.yrp1) & res$age == fit$conf$minAge] <- paste0("R",as.character(advice.yrp1))


#catch  plot 
AdCatch <- subset(res , quant == "Catch" & year == advice.yr)
AdCatch$p <- 100*AdCatch$data/sum(AdCatch$data)
AdCatch$ypos <-  cumsum((AdCatch$p))  -0.5 * AdCatch$p
AdCatch$plab <- paste0("age",AdCatch$age,": ",round(AdCatch$p,1),"%")

 

g< - ggplot(AdCatch , aes(x="" ,y= p , fill = source)) + 
                      geom_bar(stat= "identity",width = 1 , color= "white") + 
                      coord_polar( "y", start=0 )  +
                      theme_void() + 
                      theme(plot.title = element_text(hjust = 0.5, vjust = -2)) +                       
                      geom_text(aes(label = plab), color = "black", size=3,position = position_stack(vjust = .4))   +
                      ggtitle(paste("Catches",advice.yr))

taf.png("report/forecast/AdviceCatchComp.png")
print(g)
dev.off()


                      
#SSB  plot 
Adp1SSB <- subset(res , quant == "SSB" & year == advice.yrp1)
Adp1SSB$p <- 100*Adp1SSB$data/sum(Adp1SSB$data)
Adp1SSB$ypos <-  cumsum((Adp1SSB$p)) - 0.5 * Adp1SSB$p
Adp1SSB$plab <- paste0("age",Adp1SSB$age,": ",round(Adp1SSB$p,1),"%")

g <- ggplot(Adp1SSB , aes(x="" ,y= p , fill = source)) + 
                      geom_bar(stat= "identity",width = 1 , color= "white") + 
                      coord_polar( "y", start= 0 )  +
                      theme_void() +   
                      theme(plot.title = element_text(hjust = 0.5, vjust = -2)) + 
                      geom_text(aes( label = plab), color = "black", size=3,position = position_stack(vjust = .4))   +
                      ggtitle(paste("SSB",advice.yrp1))                  
 
taf.png("report/forecast/AdviceSSBComp.png")
print(g)
dev.off()