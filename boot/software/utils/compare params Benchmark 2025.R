
Macs<-FLStocks()
Pars <- list()

ist<-1

for (st in st.names)
{
fit <- fit.lst[[st]]

st.name  <- st
Mac.sam  <- flsam[[st]]

Macs[[ist]]<-stc[[st]]
names(Macs)[[ist]] <- st
ist <- ist + 1 



pars <-   Mac.sam@params
is.par  <-  cumsum(Mac.sam@params$name == "logF")
pars  <- pars[is.par==0,]
pars$CIlow <- pars$value  - 2* pars$std.dev
pars$CIup  <- pars$value  + 2* pars$std.dev
pars$value  <- exp(pars$value)
pars$value[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))]  <-  pars$value[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))] / (1 + pars$value[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))])
pars$value[is.element(pars$name,c("logitRecapturePhi"))]  <-   (1 / pars$value[is.element(pars$name,c("logitRecapturePhi"))])
pars$CIlow  <- exp(pars$CIlow)
pars$CIlow[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))]  <-  pars$CIlow[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))] / (1 + pars$CIlow[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))])
pars$CIlow[is.element(pars$name,c("logitRecapturePhi"))]  <-   (1 / pars$CIlow[is.element(pars$name,c("logitRecapturePhi"))])
pars$CIup  <- exp(pars$CIup)
pars$CIup[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))]  <-  pars$CIup[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))] / (1 + pars$CIup[is.element(pars$name,c("logitReleaseSurvival","logitRecapturePhi"))])
pars$CIup[is.element(pars$name,c("logitRecapturePhi"))]  <-   (1 / pars$CIup[is.element(pars$name,c("logitRecapturePhi"))])





#pars$type[pars$name == "sigmaObsParUS"  ]      <-  "error cov."
#
pars$assess  <- st
pars$type <- "observation variances"
pars$type[is.element(pars$name,c("logitRecapturePhi"))] <- "tag variances"
pars$type[is.element(pars$name,c("logSdLogFsta" , "logSdLogN"))] <- "process variances"
pars$type[is.element(pars$name,c("logFpar" , "logScaleSSB" , "logitReleaseSurvival"))] <- "scaling parameters"
pars$type[pars$name == "sigmaObsParUS"  ]      <-  "error cov."
pars$name <- gsub("logit", "", pars$name)
pars$name <- gsub("log", "", pars$name)
#


#
#pars$ind <- 0
#for (i in 2:dim(pars)[1]) if (pars$name[i-1]==pars$name[i]) pars$ind[i] <- pars$ind[i-1] + 1
#pars$name <- paste (pars$name,pars$ind,sep="")
#

pars <- pars [pars$name !=  "transfIRARdist" ,] 
pars <- pars [pars$name !=  "itrans_rho" ,] 

# catchabilities
pconf <- as.data.frame (fit$conf$keyLogFpar)
names(pconf)<-fit$conf$minAge : fit$conf$maxAge
pconf$data <-  attributes(fit$data)$fleetNames
pconf <- tidyr::gather(pconf, key=age, value=value, 1:c(dim(pconf)[2]-1))
pconf<-subset(pconf , value != -1)
pconf$age2 <-  pconf$age
for (i in seq(dim(pconf)[1]))  {
agvec<-pconf$age[pconf$value==pconf$value[i]]
if(length(agvec) >1) 
pconf$age2[i] <- paste(head(agvec,1),tail(agvec,1),sep="-")
}
pconf<-pconf[,-2]
pconf$name <- paste(pconf$data,pconf$age2)
pconf<-unique(pconf[,c(4,2)])
pconf <- pconf[order(pconf$value),]
 
pars$name[pars$name == "Fpar"]   <- pconf$name
 
# observation variances
pconf <- as.data.frame (fit$conf$keyVarObs)
names(pconf)<-fit$conf$minAge : fit$conf$maxAge
pconf$data <-  attributes(fit$data)$fleetNames
pconf <- tidyr::gather(pconf, key=age, value=value, 1:c(dim(pconf)[2]-1))
pconf<-subset(pconf , value != -1)
pconf$age2 <-  pconf$age
for (i in seq(dim(pconf)[1]))  {
agvec<-pconf$age[pconf$value==pconf$value[i]]
if(length(agvec) >1) 
pconf$age2[i] <- paste(head(agvec,1),tail(agvec,1),sep="-")
}
pconf<-pconf[,-2]
pconf$name <- paste(pconf$data,pconf$age2)
pconf<-unique(pconf[,c(4,2)])
pconf <- pconf[order(pconf$value),]

 
pars$name[pars$name == "SdLogObs"]   <- pconf$name

# survival rates
pconf<-as.data.frame(unique(na.omit(fit$data$aux[,"Type"])))
names(pconf) <- "value"
pconf$value <-  paste("Survival Type",pconf$value)

pars$name[pars$name == "ReleaseSurvival"]   <- pconf$value


# process variance on N
pconf <- as.data.frame (fit$conf$keyVarLogN)
names(pconf) <- "value"
pconf$age<-fit$conf$minAge : fit$conf$maxAge
pconf$age2 <-  pconf$age
for (i in seq(dim(pconf)[1]))  {
agvec<-pconf$age[pconf$value==pconf$value[i]]
if(length(agvec) >1) 
pconf$age2[i] <- paste(head(agvec,1),tail(agvec,1),sep="-")
}
pconf<-pconf[,-2]
pconf$name <- paste("VarLogN",pconf$age2)
pconf<-unique(pconf[,c(1,3)])
pconf <- pconf[order(pconf$value),]

pars$name[pars$name == "SdLogN"]   <- pconf$name


# process variance on F
pconf <- as.data.frame (fit$conf$keyVarF)
names(pconf)<-fit$conf$minAge : fit$conf$maxAge
pconf$data <-  attributes(fit$data)$fleetNames
pconf <- tidyr::gather(pconf, key=age, value=value, 1:c(dim(pconf)[2]-1))
pconf<-subset(pconf , value != -1)
pconf$age2 <-  pconf$age
for (i in seq(dim(pconf)[1]))  {
agvec<-pconf$age[pconf$value==pconf$value[i]]
if(length(agvec) >1) 
pconf$age2[i] <- paste(head(agvec,1),tail(agvec,1),sep="-")
}
pconf<-pconf[,-2]

pconf$name <- paste("SdVarF",pconf$age2)
pconf<-unique(pconf[,c(2,4)])
pconf <- pconf[order(pconf$value),]

pars$name[pars$name == "SdLogFsta"]   <- pconf$name



 # fix small details
 pars$CIlow[pars$std.dev=="NaN"]       <- pars$value[pars$std.dev=="NaN"] *0.99
 pars$CIup[pars$std.dev=="NaN"]       <- pars$value[pars$std.dev=="NaN"] * 1.01
 pars$CIlow[pars$CIlow>3]  <- 3



Pars[[st]]<-pars

}


pars  <-  do.call(rbind, lapply(Pars, data.frame, stringsAsFactors=FALSE))


summary(pars)
#








library(ggplot2)
library(grid)

prs  <- pars[pars$type == "observation variances" , ]
nm <- unique(prs$name)
nm<-data.frame(name=nm,idx=seq(length(nm)))
prs<-merge(prs,nm,all.x=T)

g   <-  ggplot (prs,aes(factor(idx),value,fill=assess))
g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g   <-  g  +  ggtitle("observation \nstd dev")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
g   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
g1  <-  g  +  scale_x_discrete(labels=nm$name)

prs  <- pars[pars$type == "tag variances" , ]
nm <- unique(prs$name)
nm<-data.frame(name=nm,idx=seq(length(nm)))
prs<-merge(prs,nm,all.x=T)

g   <-  ggplot (prs,aes(factor(idx),value,fill=assess))
g   <-  g  +  ylim(0,3) + geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
g   <-  g  +  ggtitle("recapture \noverdispersion")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
g12  <-  g  +  scale_x_discrete(labels=nm$name)


prs  <- pars[pars$type == "process variances" , ]
nm <- unique(prs$name)
nm<-data.frame(name=nm,idx=seq(length(nm)))
prs<-merge(prs,nm,all.x=T)

g   <-  ggplot (prs,aes(factor(idx),value,fill=assess))
g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
g   <-  g  +  ggtitle("process \nstd dev")  + xlab("")      + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
g2  <-  g  +  scale_x_discrete(labels=nm$name)

prs  <- pars[pars$type == "scaling parameters" , ]
nm <- unique(prs$name)
nm<-data.frame(name=nm,idx=seq(length(nm)))
prs<-merge(prs,nm,all.x=T)

g   <-  ggplot (prs,aes(factor(idx),value,fill=assess))
g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
g   <-  g  +  ggtitle("scaling \nparameters") + xlab("") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
g3  <-  g  +  scale_x_discrete(labels=nm$name)

grid.newpage()
pushViewport(viewport(layout = grid.layout(2, 7)))
vplayout <- function(x, y) viewport(layout.pos.row = x, layout.pos.col = y)
print(g1, vp = vplayout(1, 1:3))  # key is to define vplayout
print(g12, vp = vplayout(1, 4))
print(g2, vp = vplayout(1, 5:7))
print(g3, vp = vplayout(2, 1:7))

#


#prs  <- pars[pars$type == "scaling parameters" , ]
#prs <- pars[grep("Survival",pars$name),]
#g   <-  ggplot (prs,aes(name,value,fill=assess))
#g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#g   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
#g3  <-  g  +  ggtitle("survival rates") + xlab("") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#x11() ; print(g3)


#
#
#### plot the sd on the prameters
#
##
#prs  <- pars[pars$type == "observation variances" , ]
#g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#g1   <-  g  +  ggtitle("observation \nstd dev")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#
#
#
#prs  <- pars[pars$type == "tag variances" , ]
#g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#g   <-  g  +  ylim(0,3) + geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#g12  <-  g  +  ggtitle("recapture \noverdispersion")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#
#prs  <- pars[pars$type == "process variances" , ]
#g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#g2  <-  g  +  ggtitle("process \nstd dev")  + xlab("")      + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
# 
#
#prs  <- pars[pars$type == "scaling parameters" , ]
#g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#g3  <-  g  +  ggtitle("scaling \nparameters") + xlab("") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#
#
#grid.newpage()
#pushViewport(viewport(layout = grid.layout(2, 7)))
#vplayout <- function(x, y) viewport(layout.pos.row = x, layout.pos.col = y)
#print(g1, vp = vplayout(1, 1:3))  # key is to define vplayout
#print(g12, vp = vplayout(1, 4))
#print(g2, vp = vplayout(1, 5:7))
#print(g3, vp = vplayout(2, 1:7))
#
##
#
#