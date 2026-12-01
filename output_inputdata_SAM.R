## write plots of input data

## Before: sam input data (csv) in data/
## After: plots (png) of assessment inputs in output/input_data

# Libraries
library(TAF)
library(stockassessment)

# Directories
mkdir("output/input_data")

# load fit
fit <- readRDS("model/assessment/fit.rds")

#define colours
colours<- palette.colors(palette="Okabe_Ito")

# functions
age_colours <- function(n) rep_len(colours, n)

plot_at_age <- function(name, x, ylab) {
  n <- ncol(x) - 1
  taf.png(file.path("output/input_data", name))
  par(mfrow = c(1, 1), mar = c(4, 4, 1, 1))
  matplot(x$Year, x[-1], type = "l", lty = "solid", lwd = 2,
          col = age_colours(n), xlab = "Year", bty = "l", ylab = ylab)
  legend("topleft", legend = names(x)[-1], lwd = 2, lty = 1, bty = "n",
         ncol = 3, col = age_colours(n))
  dev.off()
}

#==================================================================
# Make plots - data
#==================================================================

# Data availability
taf.png("output/input_data/dataplot")
dataplot(fit)
dev.off()

# Biologicals
# plot input stock weights at age
sw <- read.taf("data/wstock.csv")*1000
sw <- as.matrix(sw[-1])
png(paste('output/input_data/input_stock_weights.png',sep=""),  width=2800, height=2300, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
matplot(fit$data$years, sw, type="l", lty="solid", lwd=2,col=colours[1:dim(sw)[2]], xlab="Year", bty="l",ylab="Stock weights (g)")
legend("topleft", legend=as.character(colnames(sw)), lwd=2, lty=1, bty="n",ncol=3,col=colours[1:dim(sw)[2]])
dev.off()

#plot input maturity
mat <- read.taf("data/maturity.csv")
mat <- as.matrix(mat[-1])
png(paste('output/input_data/input_maturity.png',sep=""),  width=2800, height=2300, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
matplot(fit$data$years, mat, type="l", lty="solid", lwd=2, col=colours[1:dim(mat)[2]], xlab="Year", bty="l",ylab="Proportion mature") 
legend("topleft", legend=as.character(colnames(mat)), lwd=2, lty=1, bty="n",ncol=3, col=colours[1:dim(mat)[2]])

dev.off()

#plot input natural mortality
mor <- read.taf("data/natmort.csv")
mor <- as.matrix(mor[-1])
png(paste('output/input_data/input_natural_mortality.png',sep=""),  width=2800, height=2300, res=400)
par(mfrow=c(1,1),mar = c(4,4,1,1))
matplot(fit$data$years, mor, type="l", lty="solid", lwd=2, col=colours[1:dim(mor)[2]], xlab="Year", bty="l",ylab="Natural mortality") 
legend("topleft", legend=as.character(colnames(mor)), lwd=2, lty=1, bty="n",ncol=3, col=colours[1:dim(mor)[2]])
dev.off()

# Surveys
# Survey indices by year, by cohort, and internal consistency between ages
for (file in dir("data", pattern = "^survey_.*\\.csv$")) {
  survey <- read.taf(file.path("data", file))
  name <- sub("\\.csv$", "", file)
  idx <- as.matrix(survey[-1])
  idx[idx <= 0] <- NA
  ages <- as.numeric(colnames(idx))
  
  plot_at_age(paste0(name, "_year"), cbind(survey[1], log(idx)), "log(index)")
  
  taf.png(file.path("output/input_data", paste0(name, "_cohort")))
  par(mfrow = c(1, 1), mar = c(4, 4, 1, 1))
  cohort <- outer(survey$Year, ages, "-")
  plot(range(cohort), range(log(idx), na.rm = TRUE), type = "n",
       xlab = "Cohort", ylab = "log(index)", bty = "l")
  for (a in seq_along(ages)) {
    lines(cohort[, a], log(idx[, a]), lwd = 2, col = age_colours(length(ages))[a])
  }
  legend("topleft", legend = ages, lwd = 2, lty = 1, bty = "n", ncol = 3,
         col = age_colours(length(ages)))
  dev.off()
  
  if (length(ages) > 1) {
    by_cohort <- tapply(log(as.vector(idx)),
                        list(as.vector(cohort), rep(ages, each = nrow(idx))),
                        mean)
    taf.png(file.path("output/input_data", paste0(name, "_consistency")))
    pairs(by_cohort, labels = paste("Age", ages), gap = 0.3,
          panel = function(x, y) {
            points(x, y, pch = 16, col = adjustcolor(colours[6], 0.6))
            ok <- is.finite(x) & is.finite(y)
            if (sum(ok) > 2) abline(lm(y[ok] ~ x[ok]), col = colours[7], lwd = 2)
          })
    dev.off()
  }
}


# Catch
# Catch numbers at age, bubble size proportional to catch
catage <- read.taf("data/catage.csv")
cn <- as.matrix(catage[-1])
taf.png("output/input_data/input_catage")
par(mfrow = c(1, 1), mar = c(4, 4, 1, 1))
symbols(rep(catage$Year, ncol(cn)), rep(as.numeric(colnames(cn)), each = nrow(cn)),
        circles = sqrt(as.vector(cn) / max(cn, na.rm = TRUE)), inches = 0.12,
        bg = adjustcolor(colours[7], 0.5), fg = colours[7],
        xlab = "Year", ylab = "Age", bty = "l")
dev.off()

# Catch, landing and discard weights at age
plot_at_age("input_catchweights", read.taf("data/wcatch.csv"), "Catch weights (kg)")
plot_at_age("input_landingweights", read.taf("data/wlandings.csv"), "Landing weights (kg)")
plot_at_age("input_discardweights", read.taf("data/wdiscards.csv"), "Discard weights (kg)")

# Proportion discarded at age, by year and as a distribution by age
landfrac <- read.taf("data/landfrac.csv")
propdis <- landfrac
propdis[-1] <- ifelse(cn > 0, 1 - as.matrix(landfrac[-1]), NA)
plot_at_age("input_propdiscarded", propdis, "Proportion discarded")
taf.png("output/input_data/input_propdiscarded_age")
par(mfrow = c(1, 1), mar = c(4, 4, 1, 1))
boxplot(propdis[-1], xlab = "Age", ylab = "Proportion discarded", bty = "l",
        col = adjustcolor(colours[3], 0.5))
dev.off()





