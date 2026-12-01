
Macs<-FLStocks()
Pars <- list()

ist<-1

for (st in st.names)
{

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





pars$type[pars$name == "sigmaObsParUS"  ]      <-  "error cov."

pars$assess  <- st
pars$type <- "observation variances"
pars$type[is.element(pars$name,c("logitRecapturePhi"))] <- "tag variances"
pars$type[is.element(pars$name,c("logSdLogFsta" , "logSdLogN"))] <- "process variances"
pars$type[is.element(pars$name,c("logFpar" , "logScaleSSB" , "logitReleaseSurvival"))] <- "scaling parameters"
pars$type[pars$name == "sigmaObsParUS"  ]      <-  "error cov."
pars$name <- gsub("logit", "", pars$name)
pars$name <- gsub("log", "", pars$name)




pars$ind <- 1
for (i in 2:dim(pars)[1]) if (pars$name[i-1]==pars$name[i]) pars$ind[i] <- pars$ind[i-1] + 1
pars$name <- paste (pars$name,pars$ind,sep="")


pars <- pars [pars$name !=  "transfIRARdist1" ,] 

pars$name[pars$name == "Fpar1"]  <- "Q egg survey"
pars$name[pars$name == "Fpar2"]  <- "Q rec ind"
pars$name[pars$name == "Fpar3"]  <- "1. iessns 3"
pars$name[pars$name == "Fpar4"]  <- "2. iessns 4"
pars$name[pars$name == "Fpar5"]  <- "3. iessns 5"
pars$name[pars$name == "Fpar6"]  <- "4. iessns 6"
pars$name[pars$name == "Fpar7"]  <- "5. iessns 7"
pars$name[pars$name == "Fpar8"]  <- "6. iessns 8"
pars$name[pars$name == "Fpar9"]  <- "7. iessns 9"
pars$name[pars$name == "Fpar10"] <- "8. iessns 10-11"


pars$name[pars$name == "SdLogObs1"]  <- "Catches0"
pars$name[pars$name == "SdLogObs2"]  <- "Catches1"
pars$name[pars$name == "SdLogObs3"]  <- "Catches2-12"
pars$name[pars$name == "SdLogObs4"]  <- "egg survey"
pars$name[pars$name == "SdLogObs5"]  <- "Rec ind"
pars$name[pars$name == "SdLogObs6"]  <- "iessns 3"
pars$name[pars$name == "SdLogObs7"]  <- "iessns 4-11"



pars$name[pars$name == "SdLogFsta1"]  <- "Sd F RW0"
pars$name[pars$name == "SdLogFsta2"]  <- "Sd F RW1"
pars$name[pars$name == "SdLogFsta3"]  <- "Sd F RW2+"
pars$name[pars$name == "SdLogN1"]  <- "Rec Var"
pars$name[pars$name == "SdLogN2"]  <- "proc. error"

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
g   <-  ggplot (prs,aes(name,value,fill=assess))
g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g   <-  g  +  ggtitle("observation \nstd dev")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
g1   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))


prs  <- pars[pars$type == "tag variances" , ]
g   <-  ggplot (prs,aes(name,value,fill=assess))
g   <-  g  +  ylim(0,3) + geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g    <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
g12  <-  g  +  ggtitle("recapture \noverdispersion")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))

prs  <- pars[pars$type == "process variances" , ]
g   <-  ggplot (prs,aes(name,value,fill=assess))
g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
g2  <-  g  +  ggtitle("process \nstd dev")  + xlab("")      + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
 

prs  <- pars[pars$type == "scaling parameters" , ]
g   <-  ggplot (prs,aes(name,value,fill=assess))
g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
g   <-  g  +  geom_errorbar(aes(ymin=CIlow, ymax=CIup),width=1, position=position_dodge(.9))
g3  <-  g  +  ggtitle("scaling \nparameters") + xlab("") + theme(axis.text.x = element_text(angle = 90, hjust = 1))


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
#            #
#            prs  <- pars[pars$type == "observation variances" , ]
#            g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#            g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#            g1   <-  g  +  ggtitle("observation \nstd dev")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#            
#            
#            
#            prs  <- pars[pars$type == "tag variances" , ]
#            g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#            g   <-  g  +  ylim(0,3) + geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#            g12  <-  g  +  ggtitle("recapture \noverdispersion")  + xlab("")  + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#            
#            prs  <- pars[pars$type == "process variances" , ]
#            g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#            g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#            g2  <-  g  +  ggtitle("process \nstd dev")  + xlab("")      + theme(legend.position="none") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#             
#            
#            prs  <- pars[pars$type == "scaling parameters" , ]
#            g   <-  ggplot (prs,aes(name,std.dev,fill=assess))
#            g   <-  g  +  geom_bar(aes(fill = assess   ), position = "dodge", stat="identity")
#            g3  <-  g  +  ggtitle("scaling \nparameters") + xlab("") + theme(axis.text.x = element_text(angle = 90, hjust = 1))
#            
#            
#            grid.newpage()
#            pushViewport(viewport(layout = grid.layout(2, 7)))
#            vplayout <- function(x, y) viewport(layout.pos.row = x, layout.pos.col = y)
#            print(g1, vp = vplayout(1, 1:3))  # key is to define vplayout
#            print(g12, vp = vplayout(1, 4))
#            print(g2, vp = vplayout(1, 5:7))
#            print(g3, vp = vplayout(2, 1:7))
#            
#            #
#            
#