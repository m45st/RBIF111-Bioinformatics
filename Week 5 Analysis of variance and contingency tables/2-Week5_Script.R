

#####################
#### Week 5 code ####
#####################

####################################
####  Week 5 Notes Part 1 ANOVA ####
####################################
######################
#### Code Chunk 1 ####
######################
library(ALL); data(ALL)
y<-20+10*1:20+5*(1:20)*(1:20)+rnorm(20,0,200)
x<-1:20 # x,y as in homework 3
anova(lm(y~x+I(x^2)))
anova(lm(y~I(x^2)+x))

######################
#### Code Chunk 2 ####
######################
fp.df <- data.frame(fp=pData(ALL)[,"fusion protein"],
                    g=exprs(ALL)["1970_s_at",])
table(fp.df$fp)
stripchart(fp.df$g~fp.df$fp,vertical=T,
           ylab="1970_s_at expression",method='jitter',cex.lab=1.7,cex.axis=1.7)

######################
#### Code Chunk 3 ####
######################
coef(lm(g~fp,fp.df))
mean(fp.df$g[!is.na(fp.df$fp)])
mean(fp.df$g[!is.na(fp.df$fp)&fp.df$fp=="p190"])
mean(fp.df$g[!is.na(fp.df$fp)&fp.df$fp=="p190/p210"])
mean(fp.df$g[!is.na(fp.df$fp)&fp.df$fp=="p210"])
17*(3.866913-3.7052303)^2+ # SSbetween
  8*(3.866913-3.7052303-0.3614408)^2+ 8*(3.866913-3.7052303-0.3054996)^2
anova(lm(g~fp,fp.df))

######################
#### Code Chunk 4 ####
######################
fp.df <- data.frame(fp=pData(ALL)[,"fusion protein"],
                    g=exprs(ALL)["41682_s_at",])
table(fp.df$fp)
mean(fp.df$g[!is.na(fp.df$fp)])
coef(lm(g~fp,fp.df))
17*(4.161295-4.14767131)^2+ # SSbetween
  8*(4.161295-4.14767131-0.04215518)^2+ 8*(4.161295-4.14767131-0.01404192)^2
anova(lm(g~fp,fp.df))

######################
#### Code Chunk 5 ####
######################
# how many measurements (patients) do we have in each group defined
# by combinations of the two variables? :
table(pData(ALL)[,c("sex","relapse")])
df.tmp <- data.frame(
  expr.158.at=exprs(ALL)["158_at",],
  sex=pData(ALL)$sex,
  relapse=pData(ALL)$relapse)
# run linear model with interaction term and apply anova() -
# this will give us two-way ANOVA, just that simple:
anova(lm(expr.158.at~sex*relapse,df.tmp))
boxplot(expr.158.at~sex+relapse,df.tmp) # stratify by sex/relapse
boxplot(expr.158.at~relapse,df.tmp) # stratify by relapse only

######################
#### Code Chunk 6 ####
######################
model.matrix(lm(expr.158.at~sex*relapse,df.tmp))[1:5,]
model.matrix(lm(expr.158.at~sex*relapse,df.tmp))[40:45,]
summary(lm(expr.158.at~sex*relapse,df.tmp))$coef
mean(df.tmp$expr.158.at[df.tmp$sex=="F" & df.tmp$relapse==F],na.rm=T)
mean(df.tmp$expr.158.at[df.tmp$sex=="M" & df.tmp$relapse==F],na.rm=T)

######################
#### Code Chunk 7 ####
######################
library(limma)
b.mask <- !is.na(pData(ALL)$sex)&!is.na(pData(ALL)$relapse)
sex.wo.na <- pData(ALL)$sex[b.mask]
relapse.wo.na <- pData(ALL)$relapse[b.mask]
exprs.wo.na <- exprs(ALL)[,b.mask]
design <- model.matrix(~sex.wo.na*relapse.wo.na)
design[1:5,]
limma.fit.e <- eBayes(lmFit(exprs.wo.na,design))
#note that we ask for most significant cross-terms below:
topTable(limma.fit.e,"sex.wo.naM:relapse.wo.naTRUE",5)
# we have looked at 158_at already, let's check other hits from topTable:
boxplot(exprs(ALL)["35808_at",]~sex+relapse,df.tmp)
boxplot(exprs(ALL)["33700_at",]~sex+relapse,df.tmp)

######################
#### Code Chunk 8 ####
######################
df.tmp <- data.frame(
  expr.1803.at=exprs(ALL)["1803_at",],
  sex=pData(ALL)$sex,
  relapse=pData(ALL)$relapse)
anova(lm(expr.1803.at~sex*relapse,df.tmp))
boxplot(expr.1803.at~sex+relapse,df.tmp)

######################
#### Code Chunk 9 ####
######################
#### load data (shown in previous notes) ####
ALL.pdat <- pData(ALL)
date.cr.chr <- as.character(ALL.pdat$date.cr)
diag.chr <- as.character(ALL.pdat$diagnosis)
date.cr.t <- strptime(date.cr.chr,"%m/%d/%Y")
diag.t <- strptime(diag.chr,"%m/%d/%Y")
days2remiss <- as.numeric(date.cr.t - diag.t)
x.d2r <- as.numeric(days2remiss)
exprs.34852 <- exprs(ALL)["34852_g_at",]
d2r.34852 <- data.frame(G=exprs.34852,D2R=x.d2r)
fus.prot <- pData(ALL)[,"fusion protein"]  # BCR/ABL1 fusion protein status
################################################
df.41690.fp <- data.frame(D2R=x.d2r,
                          G=exprs(ALL)["41690_at",],
                          FP=as.character(fus.prot))
summary(lm(D2R~G+FP,df.41690.fp))$coef # fit without interaction
anova(lm(D2R~G+FP,df.41690.fp))
summary(lm(D2R~G*FP,df.41690.fp))$coef # fit with interaction
anova(lm(D2R~G*FP,df.41690.fp))

################################################
####  Week 5 Notes Part 2 Contingency Table ####
################################################
######################
#### Code Chunk 1 ####
######################
library(ALL); data(ALL)
ALL.pdat <- pData(ALL)
date.cr.chr <- as.character(ALL.pdat$date.cr)
diag.chr <- as.character(ALL.pdat$diagnosis)
date.cr.t <- strptime(date.cr.chr,"%m/%d/%Y")
diag.t <- strptime(diag.chr,"%m/%d/%Y")
days2remiss <- as.numeric(date.cr.t - diag.t)
##############################################
d2r.df.34852 <- data.frame(
  G=exprs(ALL)["34852_g_at",],
  D2R=as.numeric(days2remiss))
lm.34852 <- lm(D2R~G,d2r.df.34852)
anova(lm.34852)
y <- d2r.df.34852$D2R; y <- y[!is.na(y)]
y.hat <- predict(lm.34852)
y.hat.wo.G <- predict(lm(D2R~1,d2r.df.34852))
range(y.hat.wo.G-mean(y))
eps <- resid(lm.34852)
range(y.hat+eps-y)
sum((y.hat-y.hat.wo.G)^2)  # SSbetween
sum(resid(lm.34852)^2)     # SSwithin
sum((y.hat-y.hat.wo.G)^2)/(sum(resid(lm.34852)^2)/94) # F

######################
#### Code Chunk 2 ####
######################
library(ALL); data(ALL)
# Contingency table: patient sex vs. remission status
ct <- table(pData(ALL)$sex, pData(ALL)$remission)
print(ct)
# Expected cell counts under independence:
cat("\nExpected cell counts:\n")
print(chisq.test(ct)$expected)
# Chi-square test WITH Yates' continuity correction (default for 2x2):
cat("\nChi-square test (with Yates' correction, default):\n")
chisq.test(ct)
# Chi-square test WITHOUT Yates' correction:
cat("\nChi-square test (without Yates' correction):\n")
chisq.test(ct, correct=FALSE)

######################
#### Code Chunk 3 ####
######################
# Larger table: BT type (multiple levels) vs. sex
bt.sex <- table(pData(ALL)$BT, pData(ALL)$sex)
print(bt.sex)
cat("\nDegrees of freedom:", (nrow(bt.sex)-1)*(ncol(bt.sex)-1), "\n")
# Chi-square handles larger tables naturally:
chisq.test(bt.sex)

######################
#### Code Chunk 4 ####
######################
# Fisher's exact test on the same sex vs. remission table:
cat("Fisher's exact test:\n")
fisher.test(table(pData(ALL)$sex, pData(ALL)$remission))
# Fisher's test is also used for gene set overlap analysis.
# Example: does the set of relapsed patients over-represent B-cell ALL?
relapsed <- !is.na(pData(ALL)$relapse) & pData(ALL)$relapse == TRUE
b.cell   <- grepl("^B", pData(ALL)$BT)
overlap.tbl <- table(relapsed, b.cell)
print(overlap.tbl)
cat("\nFisher's test for relapse vs. B-cell type overlap:\n")
fisher.test(overlap.tbl)

######################
#### Code Chunk 5 ####
######################
compare_tests <- function(Nw, Nb, Nd, title) {
  p.chi.corr   <- numeric()
  p.chi.nocorr <- numeric()
  p.fish       <- numeric()
  for (Nwd in 0:min(Nw, Nd)) {
    x.df <- data.frame(
      C = c(rep("W", Nw), rep("B", Nb)),
      D = c(rep("Y", Nwd), rep("N", Nw-Nwd),
            rep("Y", Nd-Nwd), rep("N", Nb-Nd+Nwd)))
    x.tbl <- table(x.df)
    p.chi.corr[Nwd+1]   <- tryCatch(chisq.test(x.tbl, correct=TRUE)$p.value,
                                     warning=function(w) NA)
    p.chi.nocorr[Nwd+1] <- tryCatch(chisq.test(x.tbl, correct=FALSE)$p.value,
                                     warning=function(w) NA)
    p.fish[Nwd+1]       <- fisher.test(x.tbl, alternative="two.sided")$p.value
  }
  x.axis <- 0:min(Nw, Nd)
  plot(x.axis, p.fish, type="l", col="steelblue", lwd=2,
       xlab="White balls selected (Nwd)", ylab="p-value",
       main=title, ylim=c(0,1))
  lines(x.axis, p.chi.nocorr, col="tomato", lwd=2)
  lines(x.axis, p.chi.corr,   col="tomato", lwd=2, lty=2)
  abline(h=0.05, lty=3, col="gray")
  legend("topright",
         c("Fisher exact", "Chi-sq (no correction)", "Chi-sq (Yates)"),
         col=c("steelblue","tomato","tomato"), lwd=2, lty=c(1,1,2))
}

par(mfrow=c(1,2))
compare_tests(Nw=5, Nb=5, Nd=5,   title="Small sample (n=10)")
compare_tests(Nw=25, Nb=25, Nd=25, title="Moderate sample (n=50)")
par(mfrow=c(1,1))

######################
#### Code Chunk 6 ####
######################
# Example: testing all genes' association with sex using chi-square
# (median-split each gene to create a binary "high/low" variable)
library(ALL); data(ALL)
sex <- pData(ALL)$sex
valid.sex <- !is.na(sex)
# Test 50 genes for association with sex (for illustration):
set.seed(42)
gene.subset <- sample(rownames(exprs(ALL)), 50)
pvals <- sapply(gene.subset, function(g) {
  expr.bin <- ifelse(exprs(ALL)[g, valid.sex] >
                     median(exprs(ALL)[g, valid.sex]), "High", "Low")
  tbl <- table(sex[valid.sex], expr.bin)
  if (min(chisq.test(tbl)$expected) >= 5) {
    chisq.test(tbl, correct=FALSE)$p.value
  } else {
    fisher.test(tbl)$p.value  # fall back to Fisher when expected counts are small
  }
})
cat("Raw p-values below 0.05:", sum(pvals < 0.05), "out of", length(pvals), "\n")
padj <- p.adjust(pvals, method="BH")
cat("After BH correction, below 0.05:", sum(padj < 0.05), "\n")

#################################################################
####  Week 5 Notes Part 3 GLM, Survival, and Equivalence     ####
#################################################################
######################
#### Code Chunk 1 ####
######################
library(ALL); data(ALL)
b.mask <- !is.na(pData(ALL)$relapse)
relapse.wo.na <- pData(ALL)$relapse[b.mask]
exprs.wo.na <- exprs(ALL)[,b.mask]
# save expr. levels into variable with a short name (pure convenience):
ge <- exprs.wo.na["1584_at",] # we pick a gene here, just an example
br <- seq(min(ge),max(ge),by=(max(ge)-min(ge))/10)
cnt.1 <- hist(ge[relapse.wo.na],breaks=br)$counts
cnt.0 <- hist(ge[!relapse.wo.na],breaks=br)$counts
glm.1584.at <- glm(relapse.wo.na~ge, family="binomial")
summary(glm.1584.at)
old.par<-par(ps=16)
plot(ge,relapse.wo.na, xlab="1584_at",ylab="Relapse")
points((br[1:10]+br[2:11])/2,
       cnt.1/(cnt.0+cnt.1),pch=19,col='red',cex=1.2)
segments(br[1:10], cnt.1/(cnt.0+cnt.1),
         br[2:11], cnt.1/(cnt.0+cnt.1),col='red')
y.pred <- predict(glm.1584.at)
points(ge, exp(y.pred)/(1+exp(y.pred)),col="blue",pch='+')
par(old.par)

######################
#### Code Chunk 2 ####
######################
library(survival) # load survival analysis library
# copying old code here: extract days-to-remission:
ALL.pdat <- pData(ALL)
date.cr.chr <- as.character(ALL.pdat$date.cr)
diag.chr <- as.character(ALL.pdat$diagnosis)
date.cr.t <- strptime(date.cr.chr,"%m/%d/%Y")
diag.t <- strptime(diag.chr,"%m/%d/%Y")
d2r <- as.numeric(date.cr.t - diag.t)
# start the survival analysis:
d2r.ind <-as.numeric(!is.na(d2r)) # T at positions where d2r has data
d2r.surv <- Surv(d2r,d2r.ind)
plot(survfit(d2r.surv~sex,data=pData(ALL)),
     col=c(2,4),xlab="Days",
     ylab="1-p(remission)")
legend(100,0.8,legend=c('M','F'),lwd=1,col=c('blue','red'))

######################
#### Code Chunk 3 ####
######################
coxph(Surv(d2r,as.numeric(!is.na(d2r)))~sex, data=pData(ALL))

######################
#### Code Chunk 4 ####
######################
set.seed(7)
new.formulation <- rnorm(50, mean=10.1, sd=2)
standard.drug   <- rnorm(50, mean=10.0, sd=2)
delta.margin <- 1.0  # pre-specified equivalence margin, chosen on clinical grounds
t.result <- t.test(new.formulation, standard.drug, var.equal=TRUE)
t.result$conf.int

######################
#### Code Chunk 5 ####
######################
# Non-inferiority test: is new.formulation not worse than standard.drug by more than delta.margin?
# Equivalent to testing whether (new.formulation + delta.margin) > standard.drug
t.test(new.formulation + delta.margin, standard.drug, alternative="greater", var.equal=TRUE)

#####################################################################
####  Week 5 Notes Part 4 Clinical Trial Interpretation          ####
#####################################################################
######################
#### Code Chunk 1 ####
######################
# Clinical risk metrics calculator:
calc_risk_metrics <- function(events.control, n.control, events.treat, n.treat,
                               label="Outcome") {
  p.c <- events.control / n.control
  p.t <- events.treat   / n.treat
  arr <- p.c - p.t
  rrr <- arr / p.c
  nnt <- 1 / arr
  cat("===", label, "===\n")
  cat("Control event rate:     ", round(p.c * 100, 2), "%\n")
  cat("Treatment event rate:   ", round(p.t * 100, 2), "%\n")
  cat("ARR:                    ", round(arr * 100, 2), "percentage points\n")
  cat("RRR:                    ", round(rrr * 100, 1), "%\n")
  cat("NNT:                    ", round(nnt, 1), "patients\n\n")
  invisible(list(p.c=p.c, p.t=p.t, arr=arr, rrr=rrr, nnt=nnt))
}

# Example 1: Low baseline risk (drug for primary prevention)
m1 <- calc_risk_metrics(events.control=2,   n.control=1000,
                         events.treat=1,     n.treat=1000,
                         label="Primary prevention (low baseline risk)")

# Example 2: High baseline risk (drug for secondary prevention)
m2 <- calc_risk_metrics(events.control=200, n.control=1000,
                         events.treat=100,   n.treat=1000,
                         label="Secondary prevention (high baseline risk)")

# Same RRR, dramatically different NNT:
cat("Both trials have RRR =", round(m1$rrr*100,0), "%\n")
cat("But NNT in trial 1 =", round(m1$nnt, 0),
    "vs. NNT in trial 2 =", round(m2$nnt, 0), "\n")

######################
#### Code Chunk 2 ####
######################
calc_risk_metrics_ci <- function(events.control, n.control, events.treat, n.treat,
                                   conf=0.95, label="Outcome") {
  p.c <- events.control / n.control
  p.t <- events.treat   / n.treat
  arr <- p.c - p.t
  rrr <- arr / p.c
  nnt <- 1 / arr
  # Standard error of the risk difference:
  se.arr <- sqrt((p.c*(1-p.c)/n.control) + (p.t*(1-p.t)/n.treat))
  z <- qnorm(1 - (1 - conf)/2)
  ci.arr.lo <- arr - z * se.arr
  ci.arr.hi <- arr + z * se.arr
  # NNT CI: reciprocal of ARR CI bounds (note reversal):
  ci.nnt.lo <- 1 / ci.arr.hi
  ci.nnt.hi <- 1 / ci.arr.lo
  cat("===", label, "===\n")
  cat("ARR:", round(arr*100, 2), "pp",
      "  95% CI: [", round(ci.arr.lo*100, 2), ",", round(ci.arr.hi*100, 2), "]\n")
  cat("RRR:", round(rrr*100, 1), "%\n")
  cat("NNT:", round(nnt, 1),
      "  95% CI: [", round(ci.nnt.lo, 1), ",", round(ci.nnt.hi, 1), "]\n\n")
}

# Example: rapamycin extending lifespan in mice (illustrative numbers):
calc_risk_metrics_ci(events.control=85, n.control=100,
                      events.treat=70,  n.treat=100,
                      label="Rapamycin: mortality by 24 months")

# Example: adverse event (elevated blood glucose):
calc_risk_metrics_ci(events.control=5,  n.control=100,
                      events.treat=15,  n.treat=100,
                      label="Adverse event: elevated glucose (NNH)")

######################
#### Code Chunk 3 ####
######################
# Convert HR to NNT given a baseline event rate and time horizon:
hr_to_nnt <- function(hr, p.baseline, label="") {
  # Approximate risk in treatment group given HR and baseline risk:
  # Uses: p_t ≈ 1 - (1 - p_c)^HR (exact for constant hazard)
  p.t <- 1 - (1 - p.baseline)^hr
  arr <- p.baseline - p.t
  nnt <- 1 / arr
  cat(label, "\n")
  cat("  Hazard ratio:", hr, "\n")
  cat("  Baseline risk:", round(p.baseline*100, 1), "%\n")
  cat("  Treatment risk:", round(p.t*100, 1), "%\n")
  cat("  ARR:", round(arr*100, 2), "pp  |  NNT:", round(nnt, 1), "\n\n")
}

# Same HR, different baseline populations:
hr_to_nnt(hr=0.75, p.baseline=0.40, label="HR=0.75, High-risk population (40% baseline)")
hr_to_nnt(hr=0.75, p.baseline=0.05, label="HR=0.75, Low-risk population (5% baseline)")

######################
#### Code Chunk 4 ####
######################
library(ALL); data(ALL)
set.seed(42)
n <- 200
# Simulate a clinical trial with a subgroup (sex):
sex    <- rbinom(n, 1, 0.5)          # 0=female, 1=male
treat  <- rbinom(n, 1, 0.5)          # 0=control, 1=treatment
# True model: treatment works in both sexes, but slightly better in males:
outcome <- 10 + 2*treat + 1.5*sex + 1.2*(treat*sex) + rnorm(n, sd=3)
trial.df <- data.frame(outcome=outcome, treat=factor(treat), sex=factor(sex))
# WRONG approach: test separately in each subgroup:
cat("=== WRONG: Separate tests per subgroup ===\n")
m.female <- lm(outcome ~ treat, data=trial.df[trial.df$sex==0,])
m.male   <- lm(outcome ~ treat, data=trial.df[trial.df$sex==1,])
cat("Females: treat effect =", round(coef(m.female)["treat1"], 2),
    "  p =", round(summary(m.female)$coef["treat1","Pr(>|t|)"], 3), "\n")
cat("Males:   treat effect =", round(coef(m.male)["treat1"], 2),
    "  p =", round(summary(m.male)$coef["treat1","Pr(>|t|)"], 3), "\n\n")
# RIGHT approach: interaction test in the full model:
cat("=== RIGHT: Interaction test in full model ===\n")
m.int <- lm(outcome ~ treat * sex, data=trial.df)
summary(m.int)$coefficients

######################
#### Code Chunk 5 ####
######################
# ANOVA decomposition to formally assess the interaction:
anova(lm(outcome ~ treat + sex, data=trial.df),   # without interaction
      lm(outcome ~ treat * sex, data=trial.df))   # with interaction

######################
#### Code Chunk 6 ####
######################
# Compute group means for interaction plot:
group.means <- aggregate(outcome ~ treat + sex, data=trial.df, FUN=mean)
group.means$sex.label   <- ifelse(group.means$sex==0, "Female", "Male")
group.means$treat.label <- ifelse(group.means$treat==0, "Control", "Treatment")
# Interaction plot:
interaction.plot(
  x.factor     = trial.df$treat,
  trace.factor  = trial.df$sex,
  response      = trial.df$outcome,
  fun           = mean,
  type          = "b",
  pch           = c(16, 17),
  col           = c("steelblue", "tomato"),
  xlab          = "Treatment (0=Control, 1=Treatment)",
  ylab          = "Mean outcome",
  main          = "Treatment effect by sex: interaction plot",
  trace.label   = "Sex (0=F, 1=M)"
)

######################
#### Code Chunk 7 ####
######################
# Compute subgroup-specific treatment effects and CIs for a forest plot:
subgroups <- list(
  "Overall"           = rep(TRUE, n),
  "Female (sex=0)"    = trial.df$sex == 0,
  "Male (sex=1)"      = trial.df$sex == 1,
  "Age < 50 (simulated)" = rbinom(n, 1, 0.5) == 0,
  "Age >= 50 (simulated)" = rbinom(n, 1, 0.5) == 1
)
set.seed(99)
subgroups[["Age < 50 (simulated)"]]  <- sample(c(TRUE,FALSE), n, replace=TRUE)
subgroups[["Age >= 50 (simulated)"]] <- !subgroups[["Age < 50 (simulated)"]]
forest.df <- do.call(rbind, lapply(names(subgroups), function(sg) {
  fit <- lm(outcome ~ treat, data=trial.df[subgroups[[sg]],])
  coef.row <- summary(fit)$coefficients["treat1",]
  data.frame(
    subgroup = sg,
    estimate = coef.row["Estimate"],
    se       = coef.row["Std. Error"],
    ci.lo    = coef.row["Estimate"] - 1.96 * coef.row["Std. Error"],
    ci.hi    = coef.row["Estimate"] + 1.96 * coef.row["Std. Error"]
  )
}))
# Simple forest plot:
n.rows <- nrow(forest.df)
par(mar=c(4, 12, 2, 2))
plot(forest.df$estimate, n.rows:1,
     xlim=c(-2, 8), ylim=c(0.5, n.rows+0.5),
     pch=15, cex=1.2, col="steelblue",
     xlab="Treatment effect (outcome units)", ylab="",
     main="Forest plot: subgroup analysis", yaxt="n")
axis(2, at=n.rows:1, labels=forest.df$subgroup, las=2, cex.axis=0.85)
segments(forest.df$ci.lo, n.rows:1, forest.df$ci.hi, n.rows:1,
         col="steelblue", lwd=2)
abline(v=0, lty=2, col="gray")
abline(h=n.rows-0.5, lty=3, col="gray")  # separator between overall and subgroups
par(mar=c(5,4,4,2))

######################
#### Code Chunk 8 ####
######################
# Demonstrate the multiple testing inflation with many subgroup tests:
set.seed(7)
n.subgroups <- 10
# Simulate 10 subgroup variables with NO true interaction:
null.p.interactions <- sapply(1:n.subgroups, function(i) {
  sg.var <- rbinom(n, 1, 0.5)
  m <- lm(outcome ~ treat * factor(sg.var), data=trial.df)
  summary(m)$coef["treat1:factor(sg.var)1", "Pr(>|t|)"]
})
cat("P-interactions across 10 null subgroup variables:\n")
print(round(null.p.interactions, 3))
cat("\nNumber 'significant' at p<0.05 by chance:", sum(null.p.interactions < 0.05),
    "out of 10\n")
cat("Apply Bonferroni correction (threshold =", round(0.05/n.subgroups, 3), "):",
    sum(null.p.interactions < 0.05/n.subgroups), "significant\n")

######################
#### Code Chunk 9 ####
######################
library(ALL); data(ALL)
date.cr.chr <- as.character(pData(ALL)$date.cr)
diag.chr    <- as.character(pData(ALL)$diagnosis)
valid <- !is.na(date.cr.chr) & date.cr.chr != "" &
         !is.na(diag.chr)    & diag.chr    != ""
d2r <- as.numeric(strptime(date.cr.chr[valid], "%m/%d/%Y") -
                  strptime(diag.chr[valid],    "%m/%d/%Y"))
bt.type <- grepl("^B", pData(ALL)$BT[valid])  # TRUE=B-cell, FALSE=T-cell
gene.expr <- exprs(ALL)["1866_g_at", valid]
complete <- !is.na(d2r)
analysis.df <- data.frame(
  d2r      = d2r[complete],
  gene     = gene.expr[complete],
  bt.type  = factor(bt.type[complete], labels=c("T-cell","B-cell"))
)
# Test for interaction between gene expression and BT type:
m.main <- lm(d2r ~ gene + bt.type, data=analysis.df)
m.int  <- lm(d2r ~ gene * bt.type, data=analysis.df)
cat("=== Main effects only ===\n")
print(round(summary(m.main)$coefficients, 4))
cat("\n=== With interaction ===\n")
print(round(summary(m.int)$coefficients, 4))
cat("\n=== Likelihood ratio test for interaction ===\n")
print(anova(m.main, m.int))

#####################################################################
####  Week 5 Notes Part 5 Survival Analysis Extensions            ####
#####################################################################
######################
#### Code Chunk 1 ####
######################
install.packages(c("cmprsk", "flexsurv"))

######################
#### Code Chunk 2 ####
######################
library(survival)
library(cmprsk)
library(ALL); data(ALL)

# Extract days-to-remission and construct a competing risks dataset.
# We simulate a competing event (death before remission) for illustration,
# since the ALL dataset does not contain mortality data.
ALL.pdat <- pData(ALL)
date.cr.chr <- as.character(ALL.pdat$date.cr)
diag.chr    <- as.character(ALL.pdat$diagnosis)
date.cr.t   <- strptime(date.cr.chr, "%m/%d/%Y")
diag.t      <- strptime(diag.chr,    "%m/%d/%Y")
d2r         <- as.numeric(date.cr.t - diag.t)

set.seed(42)
n <- length(d2r)
# Event indicator: 0 = censored, 1 = remission, 2 = competing event (death)
# Simulate ~10% of patients experiencing early death before remission:
event.type <- ifelse(!is.na(d2r), 1L, 0L)
death.idx  <- sample(which(event.type == 0), size = floor(0.10 * n))
event.type[death.idx] <- 2L
# For competing events, assign a plausible time:
time.obs <- ifelse(!is.na(d2r), d2r, runif(n, 5, 60))
time.obs[death.idx] <- runif(length(death.idx), 5, 50)

sex.bin <- as.integer(ALL.pdat$sex == "M")
valid   <- !is.na(sex.bin)
cr.df   <- data.frame(
  time   = time.obs[valid],
  event  = event.type[valid],
  sex    = sex.bin[valid]
)

# Cumulative incidence functions for each event type:
cif <- cuminc(ftime = cr.df$time, fstatus = cr.df$event,
              group = cr.df$sex, cencode = 0)

# Plot CIFs for remission (event=1) by sex:
plot(cif,
     curvnam = c("Remission: Female", "Remission: Male",
                 "Death: Female",     "Death: Male"),
     color   = c("steelblue", "tomato", "steelblue", "tomato"),
     lty     = c(1, 1, 2, 2),
     xlab    = "Days", ylab = "Cumulative Incidence",
     main    = "Competing Risks: Remission vs. Death before Remission")
legend("topleft",
       legend = c("Remission: Female", "Remission: Male",
                  "Death: Female",     "Death: Male"),
       col    = c("steelblue","tomato","steelblue","tomato"),
       lty    = c(1,1,2,2), lwd = 2)

######################
#### Code Chunk 3 ####
######################
# Fine-Gray subdistribution hazard model for remission (event=1),
# adjusting for sex as a covariate:
fg.fit <- crr(ftime   = cr.df$time,
              fstatus = cr.df$event,
              cov1    = cr.df$sex,
              failcode = 1,   # event of interest: remission
              cencode  = 0)
summary(fg.fit)

######################
#### Code Chunk 4 ####
######################
library(survival)

# Simulate a time-varying covariate: a biomarker measured at baseline
# and again at day 30, with values that change between assessments.
set.seed(7)
n.pat <- 80
patient.id  <- 1:n.pat
surv.time   <- round(runif(n.pat, 10, 120))
event.ind   <- rbinom(n.pat, 1, 0.6)
# Baseline biomarker:
biomarker.0 <- rnorm(n.pat, mean = 5, sd = 1.5)
# Updated biomarker at day 30 (only for patients still at risk at day 30):
still.at.risk.30 <- surv.time > 30
biomarker.30 <- biomarker.0 + rnorm(n.pat, mean = 0.5, sd = 0.8)

# Build counting process format:
# Interval 1: [0, min(30, surv.time)] with baseline biomarker
# Interval 2: [30, surv.time] with updated biomarker (only if surv.time > 30)
rows.1 <- data.frame(
  patient  = patient.id,
  tstart   = 0,
  tstop    = pmin(30, surv.time),
  event    = ifelse(surv.time <= 30, event.ind, 0),
  biomarker = biomarker.0
)
rows.2 <- data.frame(
  patient  = patient.id[still.at.risk.30],
  tstart   = 30,
  tstop    = surv.time[still.at.risk.30],
  event    = event.ind[still.at.risk.30],
  biomarker = biomarker.30[still.at.risk.30]
)
tv.df <- rbind(rows.1, rows.2)
tv.df <- tv.df[order(tv.df$patient, tv.df$tstart), ]

# Fit Cox model with time-varying biomarker:
cox.tv <- coxph(Surv(tstart, tstop, event) ~ biomarker, data = tv.df)
summary(cox.tv)

######################
#### Code Chunk 5 ####
######################
# Compare to naive Cox model using only baseline value:
baseline.df <- data.frame(
  surv.time  = surv.time,
  event      = event.ind,
  biomarker  = biomarker.0
)
cox.baseline <- coxph(Surv(surv.time, event) ~ biomarker, data = baseline.df)
cat("Time-varying biomarker HR:", round(exp(coef(cox.tv)), 3),
    " p =", round(summary(cox.tv)$coefficients[, "Pr(>|z|)"], 4), "\n")
cat("Baseline-only biomarker HR:", round(exp(coef(cox.baseline)), 3),
    " p =", round(summary(cox.baseline)$coefficients[, "Pr(>|z|)"], 4), "\n")

######################
#### Code Chunk 6 ####
######################
# Test proportional hazards assumption using Schoenfeld residuals:
ph.test <- cox.zph(cox.baseline)
print(ph.test)
plot(ph.test, main = "Schoenfeld Residuals: Test of Proportional Hazards")
abline(h = coef(cox.baseline), lty = 2, col = "red")

######################
#### Code Chunk 7 ####
######################
library(flexsurv)
library(ALL); data(ALL)

# Reconstruct days-to-remission dataset:
ALL.pdat  <- pData(ALL)
date.cr.t <- strptime(as.character(ALL.pdat$date.cr), "%m/%d/%Y")
diag.t    <- strptime(as.character(ALL.pdat$diagnosis), "%m/%d/%Y")
d2r       <- as.numeric(date.cr.t - diag.t)
event.ind <- as.integer(!is.na(d2r))
time.obs  <- ifelse(!is.na(d2r), d2r, max(d2r, na.rm=TRUE))
sex.bin   <- as.integer(ALL.pdat$sex == "M")
valid     <- !is.na(sex.bin)

param.df <- data.frame(
  time  = time.obs[valid],
  event = event.ind[valid],
  sex   = sex.bin[valid]
)

# Fit Weibull, log-normal, and Cox models for comparison:
fit.weibull  <- flexsurvreg(Surv(time, event) ~ sex, data = param.df,
                             dist = "weibull")
fit.lognorm  <- flexsurvreg(Surv(time, event) ~ sex, data = param.df,
                             dist = "lognormal")
fit.cox      <- coxph(Surv(time, event) ~ sex, data = param.df)

cat("=== Weibull model ===\n")
print(fit.weibull)
cat("\n=== Log-normal model ===\n")
print(fit.lognorm)
cat("\n=== Cox model ===\n")
print(summary(fit.cox)$coefficients)

######################
#### Code Chunk 8 ####
######################
# Compare model fit using AIC:
cat("AIC comparison:\n")
cat("  Weibull:    ", round(glance(fit.weibull)$AIC, 2), "\n")
cat("  Log-normal: ", round(glance(fit.lognorm)$AIC, 2), "\n")

# Visualize fitted survival curves vs. Kaplan-Meier:
km.fit <- survfit(Surv(time, event) ~ 1, data = param.df)
plot(km.fit, conf.int = FALSE, col = "gray50", lwd = 2,
     xlab = "Days", ylab = "Survival probability",
     main = "Parametric vs. Kaplan-Meier: Days to Remission")
lines(fit.weibull, col = "steelblue", lwd = 2, ci = FALSE)
lines(fit.lognorm, col = "tomato",    lwd = 2, ci = FALSE)
legend("topright",
       legend = c("Kaplan-Meier", "Weibull", "Log-normal"),
       col    = c("gray50", "steelblue", "tomato"),
       lwd    = 2)

######################
#### Code Chunk 9 ####
######################
# Extract Weibull shape parameter:
weibull.coefs <- fit.weibull$coefficients
shape <- exp(weibull.coefs["shape"])
cat("Weibull shape parameter (rho):", round(shape, 3), "\n")
if (shape > 1) {
  cat("  rho > 1: hazard increases over time (patients at greater risk as time progresses)\n")
} else if (shape < 1) {
  cat("  rho < 1: hazard decreases over time (early events are more likely)\n")
} else {
  cat("  rho ≈ 1: approximately constant hazard (exponential distribution)\n")
}

# Predict median survival time for a new patient (female):
newdata.f <- data.frame(sex = 0)
pred.f <- summary(fit.weibull, newdata = newdata.f, type = "median")
cat("\nPredicted median time to remission (female):",
    round(pred.f[[1]]$est, 1), "days\n")
cat("95% CI: [", round(pred.f[[1]]$lcl, 1), ",",
    round(pred.f[[1]]$ucl, 1), "] days\n")
