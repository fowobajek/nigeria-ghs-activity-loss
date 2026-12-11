#!/usr/bin/env Rscript
# Use a private results directory or the reviewed aggregate display file.
study <- "F08"
a <- commandArgs(trailingOnly=TRUE)
if(length(a)!=2L) stop("Supply the results directory or aggregate CSV, then a new figure directory.")
dest <- a[2]
if(file.exists(dest) || !dir.create(dest,recursive=TRUE,mode="0700")) stop("Choose a new directory")
src <- function(file) read.csv(file,colClasses="character",check.names=FALSE,na.strings=NULL)
if(dir.exists(a[1])){
  loadcsv <- function(f) src(file.path(a[1],paste0(f,".csv")))
  s <- loadcsv("survey_estimates")
  # Freeze output schema so a row change cannot silently move an estimate.
  stopifnot(identical(s$measure,c("Primary: days lost per ill member","Stopped usual activities","Days among those who stopped activities","Days lost per 100 classified members","Days per ill member, age 0-14","Days per ill member, age 15-64","Days per ill member, age 65+","Days per ill member, response mode 1","Days per ill member, response mode 2","Days among directly Q5-confirmed illness","Population mean bound, unresolved assigned 0","Population mean bound, unresolved assigned 28","Day distribution: 0","Day distribution: 1","Day distribution: 2","Day distribution: 3","Day distribution: 4","Day distribution: 5","Day distribution: 6","Day distribution: 7","Day distribution: 8","Day distribution: 9","Day distribution: 10","Day distribution: 11","Day distribution: 12","Day distribution: 13","Day distribution: 14","Day distribution: 15","Day distribution: 16","Day distribution: 17","Day distribution: 18","Day distribution: 19","Day distribution: 20","Day distribution: 21","Day distribution: 22","Day distribution: 23","Day distribution: 24","Day distribution: 25","Day distribution: 26","Day distribution: 27","Day distribution: 28")))
  i <- seq_len(nrow(s))
  d <- data.frame(study=study,key=i,s[,c("measure","n","PSUs","unit","estimate","lower95","upper95","status")])
  d[d$status=="empty domain",c("n","PSUs")] <- ""
} else d <- src(a[1])
stopifnot(all(d$study==study),!anyDuplicated(d$key))
write.csv(d,file.path(dest,paste0(study,"_Aggregate.csv")),row.names=FALSE,na="")
ink <- "#132F42"; teal <- "#006D70"; pale <- "#D7E2E6"; warm <- "#A9471F"
pdf(file.path(dest,paste0(study,"_Figure_1.pdf")),width=7.1,height=4.8,pointsize=11,useDingbats=FALSE)
par(family="Helvetica",fg=ink,col.axis=ink,col.lab=ink,xaxs="i",yaxs="i",las=1)
s <- d[match(13:41,d$key),]
v <- as.numeric(s$estimate); l <- as.numeric(s$lower95); h <- as.numeric(s$upper95)
day <- 0:28
par(mar=c(3.7,4.2,.4,.7))
plot(day,v,type="n",xlim=c(-.7,28.7),ylim=c(-4,ceiling(max(h,na.rm=TRUE)/5)*5),axes=FALSE,xlab="",ylab="")
abline(h=seq(0,par("usr")[4],10),col=pale)
segments(day,l,day,h,col=teal,lwd=2)
points(day,v,pch=19,col=ink)
points(day[is.na(v)],rep(-2,sum(is.na(v))),pch=4,col=warm,lwd=1.7)
axis(1,at=seq(0,28,2),col=pale)
axis(2,at=seq(0,par("usr")[4],10),col=pale)
mtext("Days of usual activity lost in four weeks",side=1,line=2.4)
mtext("Weighted percentage",side=2,line=2.5,las=0)
invisible(dev.off())
