


getssbfbar <- function(fit, year=NULL){
  years <- fit$data$years   
  if(is.null(year)){
    year <- max(years)
  }
  yidx <- which(years==year)
  idxssb <- which(names(fit$sdrep$value)=="logssb")[yidx]
  idxfbar <- which(names(fit$sdrep$value)=="logfbar")[yidx]
  idx <- c(idxfbar,idxssb)
  est <- fit$sdrep$value[idx]
  cov <- fit$sdrep$cov[idx,idx]
  return(list(est=est, cov=cov))
}

.CI.reg<-function (x, level = 0.95, npoints = 100, col = "blue", border = 0, 
                   density = 20, lwd = 0.1 * par("lwd"), ...) {
    t.quan <- sqrt(qchisq(level, 2))
    centre <- x[5:6]
    x <- matrix(x[1:4], 2, 2)
    r <- x[1, 2]
    scale <- sqrt(diag(x))
    if (scale[1] > 0) {
        r <- r/scale[1]
    }
    if (scale[2] > 0) {
        r <- r/scale[2]
    }
    r <- min(max(r, -1), 1)
    d <- acos(r)
    a <- seq(0, 2 * pi, len = npoints)
    polygon(matrix(c(t.quan * scale[1] * cos(a + d/2) + centre[1], 
        t.quan * scale[2] * cos(a - d/2) + centre[2]), npoints, 
        2), col = col, border = border, density = density, lwd = lwd, 
        ...)
}

 
 
 # fbarssb <-getssbfbar(fit, year=2016)
#  civec <- c(as.vector(fbarssb$cov),fbarssb$est)
#  plot(civec[5:6],xlim=c(civec[5]+c(-4,4)*sqrt(civec[1])),
#       ylim=c(civec[6]+c(-4,4)*sqrt(civec[4])), 
#       type='n', xlab=expression(log(bar(F)[4-8])), ylab='log(SSB)')
#  .CI.reg(civec, col='black',lwd=3,border=TRUE,density=0,lty=1)
#  points(civec[5],civec[6],pch=4,cex=2,lwd=2)
#
#
#  fbarssb <-getssbfbar(fit, year=2015)
#  civec <- c(as.vector(fbarssb$cov),fbarssb$est)
#  .CI.reg(civec, col='red',lwd=3,border=TRUE,density=0,lty=1)
#  points(civec[5],civec[6],pch=4,cex=2,lwd=2, col="red")
#
#
#
#  fbarssb <-getssbfbar(fit, year=2014)
#  civec <- c(as.vector(fbarssb$cov),fbarssb$est)
#  .CI.reg(civec, col='blue',lwd=3,border=TRUE,density=0,lty=1)
#  points(civec[5],civec[6],pch=4,cex=2,lwd=2, col="blue")
#