## Extract results of interest, report tables

## Before: sam fit object in model/assessment
## After: csv tables of assessment output in report/assessment

rm(list=ls())

# Libraries
library(TAF)
library(stockassessment)
library(ggplot2)
library(FLCore)

# Directories
mkdir("report/input_data")

#load data
load( "data/input.data.RData")

#define colours
colours<- palette.colors(palette="Okabe_Ito")


###########################################################################################
# catch at age

 var<-"residual.fleet"
ca <- (input.data[[var]])

years <- as.numeric(rownames(ca))
ages  <- as.numeric(colnames(ca))
ca<- as.data.frame(ca)
ca$year<-years
ca  <- tidyr::gather(ca,key = age, value = data,1:length(ages))
ca$age <- as.numeric(ca$age)
ca$yc<-ca$year-ca$age


g<- ggplot(ca, aes(x = year, y = age)) +
  geom_line(
    aes(group = factor(yc)),
    colour = "grey65",
    linewidth = 0.5
  ) +
  geom_point(
    aes(size = data^1.5, colour = factor(yc)),
    alpha = 0.85
  ) +
  scale_size_area(max_size = 12) +
  scale_colour_viridis_d(option = "turbo") +
  scale_x_continuous(
          name = "Year",
          breaks = sort(unique(ca$year))
              ) +
 scale_y_continuous(
          name = "Age",
          breaks = sort(unique(ca$age))
              ) +
    theme_bw() + 
    theme(legend.position = "none",axis.text.x = element_text(angle = 45, hjust = 1))            



png(paste('report/input_data/input_',var,'.png',sep=""),  width=2800, height=2300, res=400)
print(g)
dev.off()

###########################################################################################
# plot biological input

quants <- names(input.data)[!names(input.data) %in% c("surveys","residual.fleet")]

for (var in quants)

{
dats <- (input.data[[var]])

png(paste('report/input_data/input_',var,'.png',sep=""),  width=2800, height=2300, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
matplot(rownames(dats), dats, type="l", lty="solid", lwd=2,col=colours[1:dim(dats)[2]], xlab="Year", bty="l",ylab= var )
legend("topleft", legend=as.character(colnames(dats)), lwd=2, lty=1, bty="n",ncol=3,col=colours[1:dim(dats)[2]])
dev.off()
}




###########################################################################################
# plot surveys

surveys <- input.data$surveys

for (surv in names(surveys))

{
survey  <- surveys[[surv]]
years <- rownames(survey)
ages  <- colnames(survey)

survey<-array(t(survey),dim=c(length(ages),length(years)))
survey<-FLQuant(survey,iter=1)
dimnames(survey)$year<-years
names(dimnames(survey))[1]<-"age"
dimnames(survey)$age<-ages
survey<-FLIndex(index=survey,name=surv)

if(length(ages)>1) 
{
png(paste('report/input_data/input_',surv,'internal consistency.png',sep=""),  width=2800, height=2300, res=400)
plot(survey,type="internal")
dev.off()
}

png(paste('report/input_data/input_',surv,'.png',sep=""),  width=2800, height=2300, res=400)
print(plot(index(survey),type="b"))
dev.off()

}


