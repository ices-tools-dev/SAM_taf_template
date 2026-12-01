#-------------------------------------------------------------------------------#
#some functions
#
#NB: compute_FbarW() used to also be defined here, byte-identical to the copy
#in utils.r. Since utils.r is sourced by every script in this pipeline
#(data.R/model.R/output.R/report.R/forecast.R) while this file is only
#sourced by data.R/forecast.R/WD_update_maturity.R, the utils.r copy is kept
#as the single source of truth and this one was removed.
#-------------------------------------------------------------------------------#



#------------------------------------------------------------------------------#
#Extracts stock numbers-at-age from a simulation matrix (nsim rows x age
#columns, e.g. forecast_last[[1]]$sim). Depends on `fit` being available in
#the calling environment (not passed as an argument).
#
#NB: SAM_forecast_from_GIT.R also defines a getN() - twice, in fact - but
#those are LOCAL helpers nested inside forecastBio()/forecast_XSAM() with a
#different input shape (they index a single state VECTOR, x[1:nsize], not a
#simulation MATRIX, x[,1:nsize]). Same name, different purpose - do not
#"deduplicate" them together.
#------------------------------------------------------------------------------#
getN <- function(x){
  idx <- fit$conf$keyLogFsta[1,]+1
  nsize <- length(idx)
  ret <- exp(x[,1:nsize])
  ret
}



SAMforecast_output <- function(simlist){
  fit_ <- attributes(simlist)$fit
  
  collect <- function(x){
    quan <- quantile(x, c(.50,.025,.975))
    c(median=quan[1], low=quan[2], high=quan[3])
  }
  
  
  #Add last year of F
  fbarW<-compute_FbarW(fit_)[,1:3]
  last <- collect(simlist[[1]]$fbar)
  names(last)<-names(fbarW)
  fbarW<-rbind(fbarW,last)
    
  out <- data.frame(
    'ssb'=exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logssb']),
    ssblow = exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logssb'])-2*(fit_$sdrep$sd[names(fit_$sdrep$value)=='logssb'])*exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logssb']),
    ssbhigh = exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logssb'])+2*(fit_$sdrep$sd[names(fit_$sdrep$value)=='logssb'])*exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logssb']),
    'fbar'= fbarW$Estimate,  
    fbarlow = fbarW$Low,
    fbarhigh = fbarW$High,
    'recruitment'=exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logR']),
    recruitmentlow = exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logR'])-2*(fit_$sdrep$sd[names(fit_$sdrep$value)=='logR'])*exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logR']),
    recruitmenthigh = exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logR'])+2*(fit_$sdrep$sd[names(fit_$sdrep$value)=='logR'])*exp(fit_$sdrep$value[names(fit_$sdrep$value)=='logR']),
    'year' = fit_$data$years
  )
  
  
  
  out<-out[!out$year == max(out$year),]
  for(i in 1:length(simlist)){
    ssb <- collect(simlist[[i]]$ssb)
    fbar <- collect(simlist[[i]]$fbar)
    rec <- collect(simlist[[i]]$rec)
    if(i == 1){
      out_tmp <- data.frame(
        year = max(out$year)+(i),
        # ssb = ssb[1],
        ssb = mean(simlist[[i]]$ssb),
        ssblow = ssb[2],
        ssbhigh = ssb[3],
        fbar = fbar[1],
        fbarlow = fbar[2],
        fbarhigh = fbar[3],
        recruitment = rec[1],
        recruitmentlow = rec[2],
        recruitmenthigh = rec[3]
      )
      
    }else{
      out_tmp <- data.frame(
        year = max(out$year)+1,
        # ssb = ssb[1],
        ssb = mean(simlist[[i]]$ssb),
        ssblow = ssb[2],
        ssbhigh = ssb[3],
        fbar = fbar[1],
        fbarlow = fbar[2],
        fbarhigh = fbar[3],
        recruitment = rec[1],
        recruitmentlow = rec[2],
        recruitmenthigh = rec[3]
      )
    }
    out <- rbind(out,out_tmp)
  }
  return(out)
}

forecast_exploitation_plot <- function(tt,fit){
  
  FF <- faytable(fit)
  FF<-tail(FF,7)
  for(i in 1:nrow(FF)){
    FF[i,]<-FF[i,]/max(FF[i,])
  }
  FF<-reshape2::melt(FF)
  
  
  ff_tmp <- data.frame(Var1 = max(FF$Var1)+1,
                       Var2 = 2:12,
                       value= rowMeans(tt[[2]]$fatage)
  )
  ff_tmp$value = ff_tmp$value/max(ff_tmp$value)
  
  #add predicted F
  FF <- rbind(FF,ff_tmp)
  p<-ggplot(FF,aes(x=Var2,y=value,colour=as.factor(Var1)))+geom_line()+  # Specify the size range of the points
    theme(
      panel.background = element_rect(fill = "white"),  # Set background to white
      panel.grid.major = element_blank(),  # Remove grid
      panel.grid.minor = element_blank(),
      panel.border = element_blank(),
      text = element_text(size=8)
    )+
    guides(colour = guide_legend(title = 'Year '))+
    xlab('year')+ylab('Selection')
  return(p)
}


#Function to grab all relevant data from the fit object
read_all_data_from_fit <- function(fit){
  sw <- reshape2::melt(fit$data$stockMeanWeight)
  names(sw)<-c('year','age','sw')
  cw <- reshape2::melt(fit$data$catchMeanWeight[,,1])
  names(cw)<-c('year','age','cw')
  propMat<-reshape2::melt(fit$data$propMat)
  names(propMat)<-c('year','age','propMat')
  R <- as.data.frame(rectable(fit))
  R$year <- as.numeric(rownames(R))
  rownames(R)<-NULL
  R$age<-2
  R$yc <- R$year-R$age
  R$age <- NULL
  R$year <- NULL
  weight_table <- plyr::join(plyr::join(sw,cw),propMat)
  weight_table$yc <- weight_table$year-weight_table$age
  weight_table <- plyr::join(weight_table,R)
  weight_table <- weight_table[!is.na(weight_table$Estimate),]
  weight_table$logN <- log(weight_table$Estimate)
  return(weight_table)
}



get_mopred <-function(fit,digits=1){
  #------------------------------------------------------------------------------#
  #Grab all needed data from the fit object
  #------------------------------------------------------------------------------#
  weight_data<-read_all_data_from_fit(fit)
  
  
  #------------------------------------------------------------------------------#
  #Start on the density dependent maturity model
  #------------------------------------------------------------------------------#
  weight_data$propMat[weight_data$propMat==0]<-0.0001
  weight_data$propMat[weight_data$propMat==1]<-0.9999
  weight_data$Low<-NULL
  weight_data$High<-NULL
  
  forecast_mo <- expand.grid(year = ( max(fit$data$years)+1):(max(fit$data$years)+sim_years),
                             age = min(fit$data$minAgePerFleet):max(fit$data$maxAgePerFleet))
  forecast_mo$yc <- forecast_mo$year - forecast_mo$age
  
  forecast_mo<-plyr::join(forecast_mo,unique(weight_data[weight_data$yc%in%forecast_mo$yc,c('yc','Estimate','logN')]))
  
  recpars <- partable(fit)[row.names(partable(fit)) %in% c('rec_pars_0','logSdLogN_0'),1]
  forecast_mo[is.na(forecast_mo$logN),]$logN <- as.numeric(recpars[2])
  forecast_mo[is.na(forecast_mo$Estimate),]$Estimate <- exp(as.numeric(recpars[2]))
  forecast_mo$sw <- NA
  forecast_mo$cw <- NA
  forecast_mo$propMat <- NA
  
  # forecast_data<-weight_data
  forecast_data <- rbind(weight_data,forecast_mo)
  forecast_data[forecast_data$year%in%tail(unique(weight_data$year),5),]$propMat = NA
  
  
  # Fit model to your data
  fit_maturity <- fit_density_dependent_model(forecast_data[!is.na(forecast_data$propMat),], 
                                              age_col = "age", density_col = "Estimate", response_col = "propMat")
  
  # fit_maturity <- fit_density_dependent_model(weight_data, age_col = "age", density_col = "Estimate", response_col = "propMat")
  # Extract parameters
  params <- coef(fit_maturity)
  # Predict maturity on the same data
  forecast_data$mo_pred <- predict_maturity(forecast_data, params, age_col = "age", density_col = "Estimate")
  
  
  mo_pred<-make_predicted_maturity_table(data=forecast_data,digits = digits)

  return(list(mo_pred=mo_pred,forecast_data = forecast_data))
}



#------------------------------------------------------------------------------#
#Builds the management-plan harvest-control-rule F curve: F=0.05 for SSB
#below blim, a linear ramp from 0.05 up to ftarget between blim and bpa, and
#a constant F=ftarget for SSB at or above bpa. Returns a data.frame(ssb,F)
#used to look up the F to apply for a given SSB in the MP scenario.
#------------------------------------------------------------------------------#
scenario <- function(blim,bpa,ftarget){
  MP<- c()
  MP$ssb<-c(seq(0,blim),seq(blim,bpa),seq(bpa,12000))
  MP$F <-c(rep(0.05,length(seq(0,blim))),
           (seq(blim,bpa)-blim)*(ftarget-0.05)/(bpa-blim)+0.05,
           rep(ftarget,length(seq(bpa,12000))))
  MP <- data.frame(MP)
  return(MP)
}



#------------------------------------------------------------------------------#
#Runs a single fixed-F forecast scenario the same way as forecast.R's Fpa/
#Flim/SQ blocks: a first forecast_XSAM() call at the target F to get the
#implied catch per year, then a second forecast_XSAM() call re-run at that
#fixed catch (fBarW=NA) to get the final stochastic result. Each call is
#preceded by its own set.seed(seed_value), matching every other scenario in
#forecast.R, so results stay reproducible regardless of what ran before.
#Saves tt_stochastic to save_file (as forecast.R's own scenario blocks do)
#and also returns it invisibly.
#------------------------------------------------------------------------------#
run_F_scenario <- function(fit2, F_target, nation_quota, ave.years, rec.years,
                           rec_from_par, switch_year_range, seed_value, save_file){
  set.seed(seed_value)
  tt <- forecast_XSAM(fit2, fBarW = c(NA,F_target,F_target,F_target),
                      catchval.exact = c(nation_quota,NA,NA,NA),
                      ave.years = ave.years,
                      rec.years = rec.years,
                      deterministic = F,
                      bias_correct = F,
                      rec_from_par = rec_from_par,
                      switch_year_range = switch_year_range)

  set.seed(seed_value)
  tt_stochastic <- forecast_XSAM(fit2, fBarW = c(NA,NA,NA,NA),
                                 catchval.exact = c(median(tt[[1]]$catch),
                                                    median(tt[[2]]$catch),
                                                    median(tt[[3]]$catch),
                                                    median(tt[[4]]$catch)),
                                 ave.years = ave.years,
                                 deterministic = F,
                                 rec.years = rec.years,
                                 rec_from_par = rec_from_par,
                                 switch_year_range = switch_year_range,
                                 bias_correct = F)
  save(tt_stochastic,file=save_file)
  invisible(tt_stochastic)
}



#------------------------------------------------------------------------------#
#Finds the constant F (applied to all forecast years after the intermediate
#year) that makes the REALISED median(tt[[3]]$ssb) hit target_ssb, via an
#outer uniroot() search over F - used for the SSB=Blim/SSB=Bpa scenarios
#instead of forecast_XSAM()'s own nextssb= option.
#
#Why not just use nextssb=: forecast_XSAM()'s internal nextssb search (see
#SAM_forecast_from_GIT.R) targets SSB one year ahead using a one-step-ahead
#projection that reuses the CURRENT forecast year's maturity/weight/natMor
#(mo/sw/nm) instead of fetching next year's own values. For most stocks
#this is harmless, since those are usually held at a fixed multi-year
#average across all forecast years - but this assessment feeds forecast_XSAM
#a maturity-at-age that genuinely varies year to year (the density-dependent
#prediction appended to fit2$data$propMat in this script, chapter 3), so the
#internal search is calibrated against the wrong year's maturity and
#converges a few percent off target (confirmed empirically: ~2-5% realised
#deviation, persisting even with deterministic=TRUE, i.e. not just Monte
#Carlo noise).
#
#This function sidesteps that entirely by using fval= (a plain constant F)
#instead of nextssb=, and searching from the OUTSIDE for the F that makes
#the actual downstream reported SSB (the same tt[[3]]$ssb build_output_row()
#reads) hit the target - so whatever forecast_XSAM does internally to get
#there no longer matters.
#
#target_ssb: the SSB level to hit (blim or msy_btrigger).
#interval: bounds for uniroot()'s F search.
#tol: uniroot() convergence tolerance on F.
#seed: if given, set.seed() before every forecast_XSAM() call inside the
#search, so the search itself is reproducible (though what actually matters
#for reproducibility is seeding the final confirmation run, done by the
#caller after this function returns).
#------------------------------------------------------------------------------#
find_F_for_target_ssb <- function(fit2,target_ssb,nation_quota,ave.years,rec.years,
                                  rec_from_par,switch_year_range,nosim=1000,
                                  interval=c(0.001,2),tol=0.001,seed=NULL){
  objective <- function(Fval){
    if(!is.null(seed)) set.seed(seed)
    tt <- forecast_XSAM(fit2,
                        fBarW = c(NA,NA,NA,NA),
                        catchval.exact = c(nation_quota,NA,NA,NA),
                        fval = c(NA,Fval,Fval,Fval),
                        ave.years = ave.years,
                        rec.years = rec.years,
                        deterministic = FALSE,
                        rec_from_par = rec_from_par,
                        switch_year_range = switch_year_range,
                        nosim = nosim,
                        bias_correct = FALSE)
    median(tt[[3]]$ssb) - target_ssb
  }
  uniroot(objective,interval,tol=tol)$root
}



#------------------------------------------------------------------------------#
#Builds one row of forecast.R's catch-options output table (out_table) from a
#saved scenario .Rda file - same calculation forecast.R's 7 output-table
#blocks (MP, MSY, Zero catch, Fpa, Blim, Bpa, SQ) all repeated with only the
#rationale/basis/target changing.
#
#basis/finn default to NULL, in which case they fall back to the scenario's
#own realised fbarw (paste0('F=',fbarw) / fbarw) - this reproduces what the
#Blim/Bpa blocks did inline, since their basis/F aren't known constants but
#depend on what the forecast actually converged to.
#
#target is only set for the Blim/Bpa scenarios: forecast.R solves for the F
#that makes simulated SSB hit `target` (via nextssb=). ssb below is always
#the REALISED median(tt_stochastic[[3]]$ssb), computed here and returned
#as-is - this function does no validation against target, it just supplies
#the number. When target is given, it also re-centres the simulated SSB
#distribution on itself before computing risc (the probability of falling
#below blim) - SAM's forecast is precise enough in the median to solve for
#F, but the tails/simulation noise mean the distribution isn't perfectly
#centred on the target, so risc is computed relative to the intended
#target rather than the (very slightly off) realised median.
#See forecast.R's SSB=Blim/SSB=Bpa call sites for the check of how close
#ssb_pred actually landed to target, and what happens if it didn't.
#------------------------------------------------------------------------------#
build_output_row <- function(rda_file, rationale, blim, TAC, nation_quota, basis_row,
                             basis=NULL, finn=NULL, target=NULL){
  load(rda_file)

  Catches <- median(tt_stochastic[[2]]$catch)*1000
  fbarw <- round(median(tt_stochastic[[2]]$fbar),digits = 3)
  fbarw_q <- as.numeric(round(quantile(tt_stochastic[[2]]$fbar, probs = c(0.05, 0.95)),digits=3))

  if(is.null(basis)) basis <- paste0('F=',fbarw)
  if(is.null(finn)) finn <- fbarw

  ssb <- round(median(tt_stochastic[[3]]$ssb),digits = 3)
  ssb_q <- as.numeric(round(quantile(tt_stochastic[[3]]$ssb, probs = c(0.05, 0.95)),digits=3))

  if(is.null(target)){
    risc <- mean(tt_stochastic[[3]]$ssb<blim)
  }else{
    risc <- mean((tt_stochastic[[3]]$ssb-(median(tt_stochastic[[3]]$ssb)-target))<blim)
  }

  ssbchange <- (ssb-basis_row$SSB_forecast)/basis_row$SSB_forecast*100
  TACchange <- round((Catches-TAC)/TAC*100,digits = 1)
  Catchchange <- round((Catches/1000-nation_quota)/nation_quota*100,digits = 1)

  data.frame(Rationale = rationale,
            Catches = Catches,
            Basis = basis,
            Finn = finn,
            FW  = paste0(fbarw,'(',fbarw_q[1],',',fbarw_q[2],')'),
            ssb  = paste0(ssb,'(',ssb_q[1],',',ssb_q[2],')'),
            ssb_pred = ssb,
            risc = risc,
            ssbchange = ssbchange,
            TACchange = TACchange,
            Catchchange = Catchchange
  )
}



#------------------------------------------------------------------------------#
#One SSB or FbarW panel for forecast.R's Fig.4.8.1.2 (management-plan vs. MSY
#3-year-projection comparison): a ribbon+line+point series with a shaded
#red/green background split at `threshold`, a horizontal line at that same
#threshold, and a vertical line marking the last assessment year. Used for
#all 4 panels (SSB/mgt, SSB/msy, FbarW/mgt, FbarW/msy) - only the data,
#column names, threshold, shading colours, title and y-label differ between
#them.
#------------------------------------------------------------------------------#
plot_forecast_panel <- function(data, y_col, low_col, high_col, threshold,
                                below_colour, above_colour, title, ylab, ref_year){
  ggplot(data=data, aes(x=year, y=as.numeric(.data[[y_col]]),
                        ymin=.data[[low_col]], ymax=.data[[high_col]])) +
    annotate("rect", xmin=-Inf, xmax=Inf, ymin=-Inf, ymax=threshold,
            fill=below_colour, alpha=0.1) +
    annotate("rect", xmin=-Inf, xmax=Inf, ymin=threshold, ymax=Inf,
            fill=above_colour, alpha=0.1) +
    geom_ribbon(alpha=0.4) +
    geom_line() +
    geom_point() +
    geom_hline(yintercept=threshold) +
    geom_vline(xintercept=ref_year) +
    ggtitle(title) +
    ylab(ylab) +
    theme_bw()
}



#------------------------------------------------------------------------------#
#Builds one SSB+FbarW comparison series (assessment years + forecast years)
#from a saved scenario .Rda file - used by forecast.R's "Plot 3 year
#projection" section for both the management-plan and MSY scenarios, which
#otherwise repeated this ~25-line block with only the file/facet label
#differing. Returns list(ssb=..., fbar=...); `ssb$facet` is set to
#facet_label so the two scenarios' ssb series can be rbind()ed and still
#told apart (see plot_forecast_panel()'s data=ssb[ssb$facet==...,] usage).
#------------------------------------------------------------------------------#
build_forecast_series <- function(rda_file, fit2, fit, facet_label){
  load(rda_file)
  sam_forecast <- SAMforecast_output(tt_stochastic)
  sam_forecast <- merge(sam_forecast, data.frame(
    'year'=tt_stochastic[[1]]$year:tt_stochastic[[4]]$year,
    'CatchSAM'=sapply(tt_stochastic[1:4], function(x) mean(x$catch))))
  sam_forecast$assessment_year <- max(fit$data$years)

  ssb <- as.data.frame(stockassessment::ssbtable(fit2))
  ssb$year <- as.numeric(rownames(ssb))
  names(ssb) <- c('ssb','ssblow','ssbhigh','year')
  dd <- sam_forecast[,c('year','ssb','ssblow','ssbhigh')]
  ssb_out <- rbind(ssb, dd[dd$year>max(ssb$year),])
  ssb_out$facet <- facet_label

  fbar <- compute_FbarW(fit2)
  names(fbar) <- c('fbar','fbarlow','fbarhigh','year')
  fbar <- rbind(fbar, sam_forecast[,c('year','fbar','fbarlow','fbarhigh')])

  list(ssb=ssb_out, fbar=fbar)
}



#------------------------------------------------------------------------------#
#ICES rounding rule used for the %change columns in forecast.R's catch-
#options table: icesAdvice::icesRound() below 100 (adds appropriate
#significant-figure rounding for small percentages), plain round() at or
#above 100 (icesRound() isn't intended for values that large).
#------------------------------------------------------------------------------#
ices_round_capped <- function(x){
  ifelse(x>=100, round(x), icesAdvice::icesRound(x))
}



#================================================================================#
#FIGURE FUNCTIONS
#Each function below builds the data a single forecast.R figure needs (data
#massaging that isn't reused anywhere else), draws it, and saves it to
#`outfile` - so forecast.R's own code is just one function call per figure.
#================================================================================#



#------------------------------------------------------------------------------#
#fig_predicted_maturity.png - observed vs. model-predicted maturity at age
#(density-dependent model, see get_mopred()/DD_model.r), ages 3-8. Points
#show the predicted values for the forecast years specifically (>=2026).
#`tmp` is get_mopred()'s own return value (list(mo_pred=...,
#forecast_data=...)) - passed through as-is so forecast.R doesn't need to
#unpack it just to plot it.
#------------------------------------------------------------------------------#
plot_predicted_maturity <- function(tmp, outfile){
  forecast_data <- tmp$forecast_data
  mo_pred <- tmp$mo_pred

  p <- ggplot(forecast_data[forecast_data$age%in%c(3:8),],aes(y=propMat,x=log(Estimate)))+
    geom_point()+
    facet_wrap(~age)+
    geom_line(aes(y=mo_pred,x=log(Estimate)),colour='blue')+
    geom_point(data=forecast_data[forecast_data$year>=2026 & forecast_data$age%in%c(3:8),],
              aes(x=log(Estimate),y=round(mo_pred,digits = 1),colour=as.factor(year)))+
    theme_bw()+
    labs(colour = "Year")

  ggsave(outfile, p, width = 8, height = 6, dpi = 600)
  invisible(p)
}



#------------------------------------------------------------------------------#
#Fig.4.8.1.1.png - exploitation pattern (relative F-at-age by year, plus the
#forecast year). Thin wrapper: forecast_exploitation_plot() (above) already
#does the data work, this just adds the load()+ggsave() so forecast.R only
#needs one call.
#------------------------------------------------------------------------------#
plot_fig_4_8_1_1 <- function(rda_file, fit2, outfile){
  load(rda_file)
  p <- forecast_exploitation_plot(tt=tt_stochastic,fit=fit2)
  ggsave(filename = outfile, plot = p, height=8, width=15, units="cm",
        dpi = 300, bg = "transparent")
  invisible(p)
}



#------------------------------------------------------------------------------#
#Fig.4.8.1.2.png - SSB and FbarW over the 3-year forecast under the
#management plan (2 panels). Builds the series via build_forecast_series(),
#then one panel each via plot_forecast_panel().
#------------------------------------------------------------------------------#
plot_fig_4_8_1_2 <- function(rda_mgt, fit2, fit, msy_btrigger, fmp, outfile){
  mgt <- build_forecast_series(rda_mgt, fit2, fit, 'mgt')

  ref_year <- max(fit$data$years)
  plot_ssb  <- plot_forecast_panel(mgt$ssb, 'ssb','ssblow','ssbhigh',
                                   msy_btrigger, 'red','green',
                                   'SSB from 3 year forecast', 'SSB', ref_year)
  plot_fbar <- plot_forecast_panel(mgt$fbar, 'fbar','fbarlow','fbarhigh',
                                   fmp, 'green','red',
                                   'fbar from 3 year forecast', 'FbarW', ref_year)

  png(outfile, width = 2000, height = 1000, res = 150)
  gridExtra::grid.arrange(plot_ssb,plot_fbar,ncol=2)
  dev.off()
}



#------------------------------------------------------------------------------#
#Fig.4.8.1.3.png - predicted age distribution in the catch under the
#management plan: a correlation-style heatmap of relative catch-at-age
#across years (last few assessment years + the forecast years), plus the
#age composition (% of catch) in the single most recent forecast year.
#------------------------------------------------------------------------------#
plot_fig_4_8_1_3 <- function(rda_file, outfile){
  load(rda_file)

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
  rownames(data_matrix) <- data_matrix$age
  data_matrix$age <- NULL
  data_matrix <- as.matrix(data_matrix)

  one_step <- reshape2::melt(t(head(tail(t(data_matrix),n=3),n=1)))
  names(one_step)<-c('age','year','prop')
  one_step$prop<-one_step$prop/sum(one_step$prop)*100

  png(outfile, width = 2000, height = 1200, res = 150)

  p1 <- as.ggplot(function() {
    corrplot::corrplot(data_matrix, method = "color",
                       cl.lim = c(0.7, 1), is.corr = FALSE)
  })

  p2 <- ggplot(one_step, aes(x = age, y = prop)) +
    geom_line() +
    ylab("Proportion in catch (%)") +
    xlab("Age") +
    theme_bw() +
    facet_wrap(~year) +
    scale_x_continuous(breaks = seq(min(one_step$age), max(one_step$age), by = 1))

  print(p1 | p2)
  dev.off()
}



#------------------------------------------------------------------------------#
#Fig.4.8.3.1.png / Fig.4.8.3.2.png - comparison between last year's forecast
#(forecast_last, from boot/data/previous_assessment/forecast_2025.Rda) and this year's
#assessment/forecast, across 5 panels:
#  A/pp_1 - stock numbers at age (last year's forecast vs. this year's
#           assessment, for the years the forecast covered)
#  B/pp_2 - relative exploitation/selection pattern, old vs. new
#  C/pp_3 - predicted vs. observed catch at age (also saved standalone as
#           Fig.4.8.3.2.png)
#  D      - stock mean weight at age, old forecast input vs. updated
#  E      - catch mean weight at age, old forecast input vs. updated
#Fig.4.8.3.1.png is the combined A-E grid; Fig.4.8.3.2.png is just panel C.
#------------------------------------------------------------------------------#
plot_diagnostic_comparison <- function(rda_file, fit2, fit, fit_old, forecast_last,
                                       outfile_4831, outfile_4832){
  load(rda_file)

  #Panel A: stock numbers at age
  tmp <- data.frame(
    age = 2:12,
    value = as.numeric(head(tail(ntable(fit2),2),1)),
    case = paste0(max(fit2$data$years),' assessment'),
    year = max(fit2$data$years)-1
  )
  tmp <- rbind(tmp,data.frame(
    age = 2:12,
    value = as.numeric(apply(getN(forecast_last[[1]]$sim),2,median)),
    case =  paste0(forecast_last[[1]]$year,' forecast'),
    year = forecast_last[[1]]$year
  ))
  tmp <- rbind(tmp,data.frame(
    age = 2:12,
    value = as.numeric(apply(getN(forecast_last[[2]]$sim), 2, median)),
    case =  paste0(forecast_last[[1]]$year,' forecast'),
    year = forecast_last[[2]]$year
  ))
  tmp <- rbind(tmp,data.frame(
    age = 2:12,
    value = as.numeric(tail(ntable(fit2),1)),
    case = paste0(tt_stochastic[[1]]$year,' assessment'),
    year = tt_stochastic[[1]]$year
  ))
  pp_1 <- ggplot(tmp, aes(x = age, y = value, colour = case)) +
    geom_line() +theme_bw() +
    facet_wrap(~year) +
    ggtitle('Stock numbers') +
    scale_x_continuous(breaks = seq(3, max(tmp$age), by = 2))

  #Panel B: changes in exploitation pattern
  selection_compare <- data.frame(
    age=2:12,
    fay_old = apply(forecast_last[[1]]$fatage,1,median),
    fay_new = as.numeric(head(tail(faytable(fit),2),n=1)),
    year = forecast_last[[1]]$year
  )
  selection_compare$fay_old_rel <- selection_compare$fay_old/max(selection_compare$fay_old)
  selection_compare$fay_new_rel <- selection_compare$fay_new/max(selection_compare$fay_new)
  pp_2 <- ggplot(selection_compare,aes(x=age,y=fay_old_rel))+
    geom_line(aes(colour=paste0(forecast_last[[1]]$year,' forecast')))+
    geom_line(aes(y=fay_new_rel,colour=paste0(max(fit2$data$years),' assessment')))+
    ylab('Selection pattern')+
    xlab('Age')+theme_bw()+
    scale_x_continuous(breaks = seq(2, max(selection_compare$age), by = 1))

  #Panel C: differences in predicted and observed catch at age
  tmp<- data.frame(age=2:12,
                   caa_predicted = as.numeric(rowSums(forecast_last[[1]]$catchatage))/1000,
                   caa_observed = as.numeric(tail(read.ices(taf.data.path('sam_data', 'caa.txt')),1)),
                   year = forecast_last[[1]]$year,
                   case='Predicted')
  pp_3 <- ggplot(tmp,aes(x=age,y=caa_predicted))+
    geom_line(aes(colour=paste0(forecast_last[[1]]$year,' forecast')))+
    geom_line(aes(y=caa_observed,colour=paste0(max(fit2$data$years),' assessment')))+
    ylab('Catch at age')+theme_bw()+
    annotate("text", x = 4, y = 700,size=3, label = paste0('Expected: ',
                                                    round(unique(forecast_last[[1]]$catch)), ' kton'),
             color = "black")+
    annotate("text", x = 4, y = 650, size=3,label = paste0('Observed: ',
                                                    round(sum(tail(read.ices(taf.data.path('sam_data', 'caa.txt'))*read.ices(taf.data.path('sam_data', 'cw.txt')),1))), ' kton'),
             color = "black")+
    ggtitle('Predicted and observed catch at age')

  ggsave(filename = outfile_4832, plot = pp_3, height=15,width=20, units="cm",
        dpi = 300, bg = "transparent")

  #Panels D/E: stock/catch mean weight at age, old forecast input vs. updated
  sw <- reshape2::melt(colMeans(tail(fit_old$data$stockMeanWeight,3)))
  names(sw)<-'sw_old'
  sw$age <- rownames(sw)
  sw$sw_updated <- as.numeric(tail(fit$data$stockMeanWeight,1))
  sw$cw_old <- as.numeric(colMeans(tail(fit_old$data$catchMeanWeight[,,1],3)))
  sw$cw_updated <- as.numeric(tail(fit$data$catchMeanWeight[,,1],1))

  pp<-grid.arrange(
    pp_1+ theme(legend.position = "none")+
      scale_x_continuous(breaks = seq(2, max(tmp$age), by = 2))+
      ggtitle('A')+xlab('')+ylab('Stock Numbers'),

    arrangeGrob(pp_2+ theme(legend.position = "none")+ggtitle('B')+
                  scale_x_continuous(breaks = seq(2, max(tmp$age), by = 2))+xlab(''),

                pp_3+ theme(legend.position = "none")+ggtitle('C')+
                  scale_x_continuous(breaks = seq(2, max(tmp$age), by = 2))+xlab(''), ncol = 2),

    arrangeGrob(ggplot(sw,aes(x=as.numeric(age),y=sw_old))+
                  geom_line(aes(colour='Forecast'))+
                  geom_line(aes(y=sw_updated,colour='Updated'))+
                  theme_bw()+xlab('age')+ylab('stock mean weight')+
                  scale_x_continuous(breaks = seq(2, max(tmp$age), by = 2))+
                  theme(legend.position = "none")+ggtitle('D'),

                ggplot(sw,aes(x=as.numeric(age),y=cw_old))+
                  geom_line(aes(colour='Forecast'))+
                  geom_line(aes(y=cw_updated,colour='Updated'))+
                  theme_bw()+xlab('age')+ylab('catch mean weight')+
                  scale_x_continuous(breaks = seq(2, max(tmp$age), by = 2))+
                  theme(legend.position = "none")+ggtitle('E'),
                ncol=2
    ),
    ncol = 1
  )

  ggsave(filename = outfile_4831, plot=pp, height=20,width=20, units="cm",
        dpi = 300, bg = "transparent")
}

