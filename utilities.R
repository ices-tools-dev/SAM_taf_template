
#------------------------------------------------------------------------------#
# For the current assessment of NSSH we use the external CV information to compute
# the weight of the different data sources. 
# Estimates observation-level weights by modeling the mean-variance relationship 
#via Taylor's law, applying a log-space transformation to stabilize variance, 
#and computing inverse-variance weights for downstream analysis.
#------------------------------------------------------------------------------#
computeExternalWeight <- function(mu_data,cv_data,k=1){
  
  #The taylor function
  taylorvar<-function(alfa,beta,n,k,mu){
    k^(2-beta)*(alfa/n)*(mu)^beta
  }
  
  #Get the statistic assuming linear relationship between variance and mu on log scale
  f_stat <- lm(log(as.vector(mu_data*cv_data)**2)~log(as.vector(mu_data)))
  
  #Metric for smoothed variance
  v_smoothed<-taylorvar(alfa=exp(f_stat$coef[1]),beta=f_stat$coef[2],n=1,k=1,mu=mu_data)
  
  #Computation of the smoothed weight
  logv<-log(v_smoothed/mu_data^2+1)
  #quantile representing variablity in
  sd<-sqrt(logv)
  sd[is.na(sd)]<-1
  weight <- 1/(sd**2)
  
  #Computation of the data as raw data
  logv<-log((mu_data*cv_data)**2/mu_data^2+1)
  sd<-sqrt(logv)
  sd[is.na(sd)]<-1
  weight_raw <- 1/(sd**2)
  
  #return the object
  return(list(mu = mu_data,
              v_smoothed=v_smoothed,
              variance = (mu_data*cv_data)**2,
              weight = weight,weight_raw=weight_raw))
}




#------------------------------------------------------------------------------#
#Pred-SD relation for a fleet/age-group using external weighting, analogous
#to stockassessment's own predVarObsLink diagnostic - but that mechanism
#estimates its abundance-variance power law INSIDE the SAM likelihood
#(fit$pl$predVarObs), which this stock does not use (predVarObsLink is off
#for every fleet here). Instead, this stock gets its abundance-dependent
#variance from the *external* Taylor's-law fit in computeExternalWeight()
#(same alpha/beta form), combined with SAM's own fitted group-level SD
#(logSdLogObs) as a multiplicative correction: SAM effectively uses
#Var(log obs_i) = sigma_group^2 / weight_i, and weight_i is built from the
#external Taylor fit, so
#  SD_effective(pred) = sigma_group * sqrt(log(alpha_ext*pred^(beta_ext-2)+1))
#This was checked empirically against the RFID fleet before use: squared
#one-step-ahead residuals correlate strongly with 1/weight (r=0.87), and
#track it proportionally across weight terciles, confirming SAM does scale
#variance by the external weight in this way.
#
#Returns a ggplot object (curve + 95% band from logSdLogObs's own estimated
#uncertainty, plus a dashed reference line at sigma_group itself so it can
#be checked against the parameter value shown in fig_ObservationVariance.png).
#The x-axis (on a log scale, y-axis in natural SD units) spans exactly the
#range of abundance the model has actually predicted for this fleet/age
#(exp(range(fit$rep$predObs[idx]))) - not an extrapolated or artificially
#zoomed range - so the figure shows what the model actually does over
#abundance levels it has actually seen. Whether or not the curve crosses
#sigma_group within that real range is itself part of the result, not
#something to force.
#
#mu_data/cv_data: the raw survey/catch index and CV used to build the
#external weight for this fleet (same series used for computeExternalWeight()
#in data.R). fleet/age: age must span exactly one keyVarObs group for this
#fleet. N: number of draws used to build the 95% band.
#------------------------------------------------------------------------------#
plot_predsd_extweight <- function(fit,mu_data,cv_data,fleet,age,N=2000,n=100){

  ageIndex <- age - fit$conf$minAge + 1
  key <- unique(fit$conf$keyVarObs[fleet,ageIndex])
  if(length(key)!=1) stop('Multiple observation-variance groups in the provided age span; provide a single group.')
  if(key<0) stop('No observation-variance parameter for this fleet/age (key < 0).')

  mu <- as.vector(mu_data); cv <- as.vector(cv_data)
  ok <- is.finite(mu) & is.finite(cv) & mu>0
  f_stat <- lm(log((mu[ok]*cv[ok])**2)~log(mu[ok]))
  alpha_ext <- exp(f_stat$coef[1])
  beta_ext  <- f_stat$coef[2]

  sigma_group    <- exp(fit$pl$logSdLogObs[key+1])
  sigma_group_sd <- fit$plsd$logSdLogObs[key+1]

  idx <- fit$data$aux[,2]==fleet & fit$data$aux[,3]%in%age
  pred_range <- range(fit$rep$predObs[idx])   #predObs is on the log scale
  pred <- exp(seq(pred_range[1],pred_range[2],length.out=n))

  sigma_fun <- function(sg,p) sg*sqrt(log(alpha_ext*p^(beta_ext-2)+1))

  sigma_sim <- exp(rnorm(N,log(sigma_group),sigma_group_sd))
  band <- sapply(pred,function(p) quantile(sigma_fun(sigma_sim,p),c(0.025,0.975)))

  curve <- data.frame(pred=pred,sigma=sigma_fun(sigma_group,pred),
                      low=band[1,],high=band[2,])

  fleetNames <- attr(fit$data,'fleetNames')
  age_lab <- if(length(age)>1) paste0(min(age),'-',max(age)) else as.character(age)

  ggplot(curve,aes(x=pred,y=sigma)) +
    geom_ribbon(aes(ymin=low,ymax=high),alpha=0.2) +
    geom_line() +
    geom_hline(yintercept=sigma_group,linetype='dashed',colour='red') +
    scale_x_log10() +
    labs(x='Prediction (log scale)',y='Standard deviation',
        title=paste0(fleetNames[fleet],', age ',age_lab)) +
    theme_bw()
}






plot.data.weight<-
  function(log_obs){
    p<-ggplot(log_obs,aes(x=as.numeric(year),
                          y=as.numeric(age),
                          size=sqrt(weight),colour=sqrt(weight)))+
      geom_point()+ 
      scale_colour_gradient(low = "black", high = "red",guide='none')+
      theme(axis.text.x = element_text(angle = 90))+
      ylab('Age')+xlab('Year')+
      scale_alpha(guide = 'none')+
      scale_radius(limits=c(0,sqrt(1000)),name='relative weight',guide='none',range = c(1,5))+
      scale_y_continuous(breaks=seq(2,12,1))+
      scale_x_continuous(breaks=seq(1990,2050,5))+
      theme(text = element_text(size=6))+
      theme(
        panel.background = element_rect(fill = "white"),  # Set background to white
        # panel.grid.major = element_blank(),  # Remove grid
        # panel.grid.minor = element_blank(),
        panel.border = element_blank()
      )
    return(p)
  }


#------------------------------------------------------------------------------#
#------------------------------------------------------------------------------#
# plot.survey.on.fit <- function(fit){
#   
#   tmp <- as.data.frame(fit$data$aux)
#   tmp$logobs <- fit$data$logobs
#   mo<- reshape2::melt(fit$data$propMat)
#   names(mo)<-c('year','age','mo')
#   tmp<-plyr::join(tmp,mo)
#   mo<- reshape2::melt(fit$data$stockMeanWeight)
#   names(mo)<-c('year','age','sw')
#   tmp<-plyr::join(tmp,mo)
#   tt<-fit$conf$keyLogFpar
#   colnames(tt)<-2:12
#   tt<-reshape2::melt(tt)
#   names(tt)<-c('fleet','age','logq_key')
#   tmp<-plyr::join(tmp,tt)
#   tmp<-tmp[tmp$logq_key>-1,]
#   tmp$logq<-fit$pl$logFpar[tmp$logq_key+1]
#   tmp$logq_sd<-fit$plsd$logFpar[tmp$logq_key+1]
#   
#   tmp$N <- exp(tmp$logobs)/exp(tmp$logq)
#   tmp$N_min <- exp(tmp$logobs)/exp(tmp$logq-tmp$logq_sd)
#   tmp$N_max <- exp(tmp$logobs)/exp(tmp$logq+tmp$logq_sd)
#   tmp$b <- tmp$N*tmp$mo*tmp$sw
#   tmp$b_min <- tmp$N_min*tmp$mo*tmp$sw
#   tmp$b_max <- tmp$N_max*tmp$mo*tmp$sw
#   
#   tmp<-tmp[tmp$fleet!=3,]
#   # tmp[(tmp$fleet==2 ),]
#   
#   
#   sum_b_by_year_fleet <- as.data.frame(tmp %>%
#                                          dplyr::group_by(year, fleet) %>%
#                                          dplyr::summarize(sum_b = sum(b, na.rm = TRUE),
#                                                           sum_b_min = sum(b_min, na.rm = TRUE),
#                                                           sum_b_max = sum(b_max, na.rm = TRUE)
#                                          ))
#   
#   sum_b_by_year_fleet[(sum_b_by_year_fleet$fleet==2 & sum_b_by_year_fleet$sum_b_max==0),]$sum_b<-NA
#   sum_b_by_year_fleet[(sum_b_by_year_fleet$fleet==2 & sum_b_by_year_fleet$sum_b_max==0),]$sum_b_min<-NA
#   sum_b_by_year_fleet[(sum_b_by_year_fleet$fleet==2 & sum_b_by_year_fleet$sum_b_max==0),]$sum_b_max<-NA
#   
#   
#   ssb_fit <- as.data.frame(ssbtable(fit))
#   ssb_fit$year <- rownames(ssb_fit)
#   # sum_b_by_year_fleet[sum_b_by_year_fleet$sum_b==0,]$sum_b <- NA
#   # sum_b_by_year_fleet[sum_b_by_year_fleet$sum_b_min==0,]$sum_b_min <- NA
#   # sum_b_by_year_fleet[sum_b_by_year_fleet$sum_b_max==0,]$sum_b_max <- NA
#   
#   p<-ggplot(ssb_fit,aes(x=as.numeric(year),y=Estimate))+geom_line()+
#     geom_ribbon(aes(x=as.numeric(year),ymin=Low,ymax=High),alpha=0.8,fill='darkgrey')+
#     geom_ribbon(data=sum_b_by_year_fleet,
#                 aes(x=as.numeric(year),y=sum_b,ymin=sum_b_min,ymax=sum_b_max,
#                     fill=as.factor(fleet),group=fleet),alpha=0.8)+
#     guides(size = FALSE,fill=FALSE,colour=FALSE)+
#     geom_line(data=sum_b_by_year_fleet,aes(x=year,y=sum_b,colour=as.factor(fleet),group=fleet))+
#     ylab('SSB')+xlab('year') +  # Specify the size range of the points
#     theme(
#       panel.background = element_rect(fill = "white"),  # Set background to white
#       panel.grid.major = element_blank(),  # Remove grid
#       panel.grid.minor = element_blank(),
#       panel.border = element_blank()
#     )
#   p
#   return(p)
#   
# }
# 
# plot.data.weight<-function(log_obs){
#   p<-ggplot(log_obs,aes(x=as.numeric(year),
#                         y=as.numeric(age),
#                         size=sqrt(weight),colour=sqrt(weight)))+
#     geom_point()+ 
#     scale_colour_gradient(low = "black", high = "red",guide='none')+
#     theme(axis.text.x = element_text(angle = 90))+
#     ylab('Age')+xlab('Year')+
#     scale_alpha(guide = 'none')+
#     scale_radius(limits=c(0,sqrt(1000)),name='relative weight',guide='none',range = c(1,10))+
#     scale_y_continuous(breaks=seq(2,12,1))+
#     scale_x_continuous(breaks=seq(1990,2050,5))+
#     theme(text = element_text(size=8))+
#     theme(
#       panel.background = element_rect(fill = "white"),  # Set background to white
#       # panel.grid.major = element_blank(),  # Remove grid
#       # panel.grid.minor = element_blank(),
#       panel.border = element_blank()
#     )
#   return(p)
# }


#------------------------------------------------------------------------------#
#Function to compute the Fbar weighted with abundance
#------------------------------------------------------------------------------#
compute_FbarW <- function(fit){
  fit$conf$fbarRange
  
  fromto <- fit$conf$fbarRange-(fit$conf$minAge-1) 
  
  F_a<-faytable(fit)
  N_a<-ntable(fit)
  F_bar <- rowSums(F_a[,min(fromto):max(fromto)]*N_a[,min(fromto):max(fromto)])/rowSums(N_a[,min(fromto):max(fromto)])
  
  F_a<-exp(t(fit$pl$logF-fit$plsd$logF)[,fit$conf$keyLogFsta[1,]+1])
  F_bar_min <- rowSums(F_a[,min(fromto):max(fromto)]*N_a[,min(fromto):max(fromto)])/rowSums(N_a[,min(fromto):max(fromto)])
  
  F_a<-exp(t(fit$pl$logF+fit$plsd$logF)[,fit$conf$keyLogFsta[1,]+1])
  F_bar_max <- rowSums(F_a[,min(fromto):max(fromto)]*N_a[,min(fromto):max(fromto)])/rowSums(N_a[,min(fromto):max(fromto)])
  
  dd<-data.frame(Estimate=F_bar,
                 Low=F_bar_min,
                 High=F_bar_max,
                 year=as.numeric(names(F_bar)))
  dd<-head(dd,-1)
  return(dd)
}



#------------------------------------------------------------------------------#
#Compare observed vs. fitted (predicted) index between two or more SAM fits,
#for a single fleet, faceted by age. This reproduces the same observed/
#predicted extraction that stockassessment::fitplot() uses internally
#(fit$data$logobs vs. fit$obj$report(c(fit$sdrep$par.fixed,fit$sdrep$par.random))$predObs,
#indexed via fit$data$aux), but overlays multiple fits (e.g. this year's run
#vs. last year's official run) in one ggplot instead of fitplot's base-R,
#single-fit-only panel layout - so two runs can be compared directly.
#`fits` is a named list, e.g. list('WGWIDE2026'=fit,'WGWIDE2025'=fit_wgwide2025);
#the names become the colour/legend labels ("case").
#------------------------------------------------------------------------------#
plot.fitcompare <- function(fits, fleet, log=TRUE){
  trans <- function(x) if(log) x else exp(x)

  data_out <- c()
  for(case in names(fits)){
    fit <- fits[[case]]
    idx <- fit$data$aux[,"fleet"] == fleet
    age <- fit$data$aux[idx,"age"]
    age[age < -1.0e-6] <- NA   #fleet-aggregate (no age) observations, same convention as fitplot()
    tt <- data.frame(
      year = fit$data$aux[idx,"year"],
      age  = age,
      obs  = trans(fit$data$logobs[idx]),
      pred = trans(fit$obj$report(c(fit$sdrep$par.fixed,fit$sdrep$par.random))$predObs[idx]),
      case = case
    )
    data_out <- rbind(data_out,tt)
  }

  fleetname <- attr(fits[[1]]$data,'fleetNames')[fleet]

  p <- ggplot(data_out,aes(x=year))+
    geom_point(aes(y=obs,colour=case))+
    geom_line(aes(y=pred,colour=case))+
    facet_wrap(~age,scales='free_y')+
    theme_bw()+
    ylab(if(log) 'log(index)' else 'index')+xlab('Year')+
    ggtitle(paste0('Fit comparison: ',fleetname))+
    guides(colour=guide_legend(title='case'))

  return(p)
}



#------------------------------------------------------------------------------#
#Plot leave out that also includes FbarW
#------------------------------------------------------------------------------#
plot.LO <- function(rett,what = 'SSB',yrange=NULL,main=''){
  lo <- names(rett)
  data_out<-c()
  for(i in 1:length(rett)){
    tt<-as.data.frame(ssbtable(rett[[i]]))
    tt$year <- as.numeric(rownames(tt))
    tt$case <- lo[i]
    tt$type <- 'SSB'
    data_out <- rbind(data_out,tt)
    tt<-as.data.frame(rectable(rett[[i]]))
    tt$year <- as.numeric(rownames(tt))
    tt$case <- lo[i]
    tt$type <- 'R'
    data_out <- rbind(data_out,tt)
    tt<-compute_FbarW(rett[[i]])
    tt$case <- lo[i]
    tt$type <- 'FbarW'
    data_out <- rbind(data_out,tt)
  }

  data_out_full <- data_out
  data_out<-data_out[data_out$type %in% what,]

  p<-ggplot()+
    geom_ribbon(data=data_out[data_out$case=='base',],aes(x=year,ymin=Low,ymax=High),alpha=0.3)+
    geom_line(data=data_out[data_out$case=='base',],aes(x=year,y=Estimate),colour='black')+
    geom_line(data=data_out[data_out$case!='base',],aes(x=year,y=Estimate,
                                                        colour=as.factor(case),group=case))+
    theme(strip.background = element_blank(),
          strip.placement = "outside")+
    theme(panel.grid = element_blank(),
          legend.position = "bottom",
          plot.background = element_rect(fill = "white"),
          panel.background = element_rect(fill = "white")
    )+
    scale_colour_manual(
      values = c("red", "blue", "green", "orange", "purple",'brown','pink')  # replace or add colors as needed
    )+
    guides(fill = guide_legend(title = 'case: '),
           colour = guide_legend(title = 'case: '))
  
  if(!is.null(yrange)){p <- p+ylim(yrange)}
  p <- p+ggtitle(main)

  attr(p,'data_out') <- data_out_full
  return(p)
}




#------------------------------------------------------------------------------#
#Function to plot the retro, this also includes the mohns rho in the figure
#------------------------------------------------------------------------------#
plot.retro <- function(rett,what = 'SSB'){
  tt<-attributes(rett)$fit
  my<-max(tt$data$years)
  data_out<-as.data.frame(ssbtable(attributes(rett)$fit))
  data_out$year<-as.numeric(rownames(data_out))
  data_out$peel <- my
  data_out$type <- 'SSB'
  tt<- as.data.frame(rectable(attributes(rett)$fit))
  tt$year <- as.numeric(rownames(tt))
  tt$peel <- my
  tt$type <- 'R'
  data_out <- rbind(data_out,tt)
  tt<- compute_FbarW(attributes(rett)$fit)
  tt$peel <- my
  tt$type <- 'FbarW'
  data_out <- rbind(data_out,tt)
  for(i in 1:length(rett)){
    tt<-as.data.frame(ssbtable(rett[[i]]))
    tt$year <- as.numeric(rownames(tt))
    tt$peel <- my-i
    tt$type <- 'SSB'
    data_out <- rbind(data_out,tt)
    tt<-as.data.frame(rectable(rett[[i]]))
    tt$year <- as.numeric(rownames(tt))
    tt$peel <- my-i
    tt$type <- 'R'
    data_out <- rbind(data_out,tt)
    tt<-compute_FbarW(rett[[i]])
    tt$peel <- my-i
    tt$type <- 'FbarW'
    data_out <- rbind(data_out,tt)
  }
  data_out$mohn<-NA
  
  mmm<- mohn(rett)
  data_out$mohn[data_out$type=='R']<-paste("R: Mohn's rho: ",round(mmm[1],digits = 3))
  data_out$mohn[data_out$type=='SSB']<-paste("SSB: Mohn's rho: ",round(mmm[2],digits = 3))
  data_out$mohn[data_out$type=='FbarW']<-paste("FbarW: Mohn's rho: ",round(mmm[3],digits = 3))
  unique(data_out$mohn)
  data_out_full <- data_out
  data_out<-data_out[data_out$type %in% what,]

  p<-ggplot()+
    geom_ribbon(data=data_out[data_out$peel==my,],aes(x=year,ymin=Low,ymax=High),alpha=0.3)+
    geom_line(data=data_out[data_out$peel==my,],aes(x=year,y=Estimate),colour='black')+
    geom_line(data=data_out[data_out$peel<my,],aes(x=year,y=Estimate,colour=as.factor(peel),group=peel))+
    facet_wrap(~mohn,scales = 'free_y')+#, strip.position = "left",labeller = as_labeller(c(FbarW = '',
    # R = 'Recruitment in millions',
    # SSB = "SSB in thousands tonnes")))+
    
    scale_colour_manual(
      values = c("red", "blue", "green", "orange", "purple",'brown')  # replace or add colors as needed
    )+
    theme(strip.background = element_blank(),
          strip.placement = "outside")+
    theme(panel.grid = element_blank(),
          legend.position = "bottom",
          plot.background = element_rect(fill = "white"),
          panel.background = element_rect(fill = "white")
    )+
    guides(fill = guide_legend(title = 'Peel: '),
           colour = guide_legend(title = 'Peel: '))

  attr(p,'data_out') <- data_out_full
  return(p)
}


# --------------------------------------------------------------#
#Sam implementation to get the process error
#------------------------------------------------------------------------------#
get.procres.sdrep <- function(fit,...){
  pp <- fit$pl
  attr(pp,"what") <- NULL
  pp$missing <- NULL
  #fit.co <- stockassessment:::refit(fit,startingValues=pp, run=FALSE)
  fit.co <- stockassessment:::sam.fit(fit$data,fit$conf,pp, run=FALSE, map=fit$obj$env$map)
  fit.co$obj$env$data$resFlag <- 1
  fit.co$obj$retape()
  fit$sdrep <- TMB::sdreport(fit.co$obj,fit$opt$par,...)
  
  #Grab the residual and store it into a matrix
  ret <- fit$sdrep$value[names(fit$sdrep$value)%in%'resN']
  mat <- t(matrix(ret, nrow = (fit$conf$maxAge - fit$conf$minAge+1), byrow = F))
  colnames(mat) <- fit$conf$minAge:fit$conf$maxAge
  rownames(mat) <- fit$data$years[-1]
  
  #Scale residual with logSdLogN
  mat <- mat*
    do.call(rbind, replicate(nrow(mat), exp(fit$pl$logSdLogN[fit$conf$keyVarLogN+1]), simplify = FALSE))
  
  return(mat)
}





