

#####################
#### Week 6 code ####
#####################

#########################################
####  Week 6 Notes Part 1 Resampling ####
#########################################
######################
#### Code Chunk 1 ####
######################
library(ALL); data(ALL)
x.age <- pData(ALL)$age                         # extract observations for age and sex
x.sex <- pData(ALL)$sex
x.keep <- !is.na(x.age)&!is.na(x.sex)
x.age <- x.age[x.keep]                          # remove NA’s from the data
x.sex <- x.sex[x.keep]
diff.ori <- mean(x.age[x.sex=="M"]) -
  mean(x.age[x.sex=="F"])                       # difference in original sample
diff.sim <- numeric()
for ( i in 1:10000 ) {
  x.tmp <- sample(x.age)                        # in this call, sample() simply reshuffles
  diff.sim[i] <- mean(x.tmp[x.sex=="M"]) - 
    mean(x.tmp[x.sex=="F"])                     # difference in reshuffled
}
sum(abs(diff.sim) >= abs(diff.ori)) / 10000     # brute-force p-value
t.test(x.age[x.sex=="M"],
       x.age[x.sex=="F"],var.equal=T)$p.value

######################
#### Code Chunk 2 ####
######################
# random sample from normal; this is our “measured data”:
x <- rnorm(100)
v <- numeric(10000)         # reserve the vector of length 10K
for ( n in 1:10000 ) {      # resamplings: bootstrap 10K times
  # new sample x1: resampling with replacement; the size of the sample,
  # and thus its statistical power, is going to be the same, but due
  # to replacement a few randomly chosen points from the original data
  # will be dropped and replaced by additional copies of other points
  x1 <- sample(x,replace=T)
  v[n] <- mean(x1)          # calculate the mean of bootstrapped sample
}
sd(v)                       # standard deviation of our resampled mean estimates (SEM)
sd(x)/10

######################
#### Code Chunk 3 ####
######################
library(boot)
MF.age.diff <- function(x,i) {
  age.m <- x[i,"age"][x[i,"sex"]=="M"]
  age.f <- x[i,"age"][x[i,"sex"]=="F"]
  mean(age.m)-mean(age.f)
}
x.df.tmp <- data.frame(age=x.age,sex=x.sex)
boot.res <- boot(x.df.tmp,
                 statistic=MF.age.diff,10000,strata=x.sex)
boot.ci(boot.res,type="norm")$normal
t.test(x.age[x.sex=="M"],
       x.age[x.sex=="F"],var.equal=T)$conf.int

###############################################
####  Week 6 Notes Part 2 Multiple Testing ####
###############################################
######################
#### Code Chunk 1 ####
######################
pvals.200.same <- numeric()
pvals.200.diff <- numeric()
for (i in 1:200) {
  x <- rnorm(10)
  y <- rnorm(10) # x/y: control/disease measurements for no-change genes
  w <- rnorm(10) # w/z: control/disease measurements for changing genes
  z <- rnorm(10,mean=1)
  pvals.200.same[i] <- t.test(x,y)$p.value
  pvals.200.diff[i] <- t.test(w,z)$p.value
}
oldpar <- par(mfrow=c(3,1))
hist(pvals.200.same,breaks=20,xlim=c(0,1))
hist(pvals.200.diff,breaks=20,xlim=c(0,1))
hist(c(pvals.200.same,pvals.200.diff),breaks=20,xlim=c(0,1))
par(oldpar)

######################
#### Code Chunk 2 ####
######################
oldpar <- par(mfrow=c(3,1))
pval.cutoff <- seq(0,1,by=0.05)
n.same <- sapply(pval.cutoff,function(x) sum(pvals.200.same<x))
n.diff <- sapply(pval.cutoff,function(x) sum(pvals.200.diff<x))
qval <- n.same/(n.same+n.diff)
plot(pval.cutoff,n.same,pch=19,type='b',xlab="P-value cutoff",
     ylab="# false positives",main="")
plot(pval.cutoff,n.diff,pch=19,type='b',xlab="P-value cutoff",
     ylab="# true positives",main="")
plot(pval.cutoff,qval,pch=19,type='b',xlab="P-value cutoff",
     ylab="Q-value",main="")
par(oldpar)

######################
#### Code Chunk 3 ####
######################
pval.cutoff <- c(pvals.200.same,pvals.200.diff)
n.same <- sapply(pval.cutoff,function(x) sum(pvals.200.same<x))
n.diff <- sapply(pval.cutoff,function(x) sum(pvals.200.diff<x))
qval <- n.same/(n.same+n.diff)
plot(pval.cutoff,qval,xlab="t-test pvalue",
     ylab="q-value",cex.axis=1.7,cex.lab=1.7,cex=0.8)

######################
#### Code Chunk 4 ####
######################
library(qvalue)
oldpar <- par(mfrow=c(3,2))
plot(hist(pvals.200.same,plot=F,breaks=20),xlab="t-test p-value",
     main="Both samples from N(0,1)")
plot(hist(pvals.200.diff,plot=F,breaks=20),
     xlab="t-test p-value",main="One from N(0,1), another - N(1,1)")
plot(sort(qvalue(pvals.200.same)$qvalues),ylab="FDR")
# qvalue(pvals.200.diff)
# [1] "ERROR: The estimated pi0 <= 0. Check that you have valid p-values
# or use another lambda method."
# [1] 0
plot(sort(qvalue(pvals.200.diff,lambda=0.5)$qvalues),ylab="FDR")

######################
#### Code Chunk 5 ####
######################
# just reproducing old code:
pval.cutoff <- c(pvals.200.same,pvals.200.diff)
n.same <- sapply(pval.cutoff,function(x) sum(pvals.200.same<x))
n.diff <- sapply(pval.cutoff,function(x) sum(pvals.200.diff<x))
qval <- n.same/(n.same+n.diff) # exact q-values, we know the truth!
# here new part starts: estimation; suppose we do not know the
# truth and just ran qvalue on the whole dataset:
qval1 <- qvalue(pval.cutoff)$qvalues
oldpar=par(mfrow=c(1,2))
plot(pval.cutoff,qval1,xlab="p-value",ylab="q-value",cex=0.8)
plot(qval,qval1,xlab="Exact q-value",ylab="Estimated q-value")
abline(a=0,b=1,col='red')

########################################################
####  Week 6 Notes Part 3 Adverse Event Detection    ####
########################################################
######################
#### Code Chunk 1 ####
######################
set.seed(99)
n.events <- 20
n.treatment <- 150; n.placebo <- 150
# simulate event counts: most events occur at similar rates in both arms;
# events 1 and 2 are simulated with a real elevated rate in the treatment arm
true.rate.treatment <- c(0.15, 0.10, runif(n.events-2, 0.02, 0.08))
true.rate.placebo   <- c(0.05, 0.04, runif(n.events-2, 0.02, 0.08))
events.treatment <- rbinom(n.events, n.treatment, true.rate.treatment)
events.placebo   <- rbinom(n.events, n.placebo, true.rate.placebo)
ae.pvals <- sapply(1:n.events, function(i) {
  tbl <- matrix(c(events.treatment[i], n.treatment-events.treatment[i],
                   events.placebo[i], n.placebo-events.placebo[i]), nrow=2)
  fisher.test(tbl)$p.value
})
ae.df <- data.frame(event=paste0("AE_", 1:n.events),
                     rate.treatment=round(events.treatment/n.treatment, 3),
                     rate.placebo=round(events.placebo/n.placebo, 3),
                     p.value=round(ae.pvals, 4))
ae.df[order(ae.df$p.value),]

######################
#### Code Chunk 2 ####
######################
ae.df$q.value <- round(p.adjust(ae.pvals, method="BH"), 4)
ae.df[order(ae.df$q.value),]

######################
#### Code Chunk 3 ####
######################
# Example reporting database counts (illustrative numbers):
# a = reports of Drug X with Event Y; b = reports of Drug X without Event Y
# c = reports of other drugs with Event Y; d = reports of other drugs without Event Y
a <- 45; b <- 1955; c <- 320; d <- 97680
ror <- (a/b) / (c/d)
ror
# approximate 95% CI for the log(ROR), using the standard error formula for a log odds ratio:
log.ror <- log(ror)
se.log.ror <- sqrt(1/a + 1/b + 1/c + 1/d)
exp(log.ror + c(-1.96, 1.96) * se.log.ror)

#####################################################################
####  Week 6 Notes Part 4 Interim Analysis and Group Sequential  ####
#####################################################################
######################
#### Code Chunk 1 ####
######################
install.packages("gsDesign")

######################
#### Code Chunk 2 ####
######################
set.seed(42)
n.sim <- 10000  # number of simulated trials
n.total <- 200  # total planned sample size per arm
looks <- c(0.25, 0.50, 0.75, 1.00)  # interim look fractions
alpha.nom <- 0.05  # naive threshold at each look
# For each simulated trial, check if p<0.05 at ANY interim look:
false.positive.any <- mean(sapply(1:n.sim, function(i) {
  # Generate null data (no true treatment effect):
  control <- rnorm(n.total, mean=0, sd=1)
  treat   <- rnorm(n.total, mean=0, sd=1)
  any(sapply(looks, function(frac) {
    n.look <- floor(frac * n.total)
    p.val  <- t.test(treat[1:n.look], control[1:n.look])$p.value
    p.val < alpha.nom
  }))
}))
cat("Nominal alpha at each look:", alpha.nom, "\n")
cat("Actual Type I error with 4 looks at p<0.05:", round(false.positive.any, 3), "\n")
cat("Inflation factor:", round(false.positive.any / alpha.nom, 2), "x\n")

######################
#### Code Chunk 3 ####
######################
library(gsDesign)
# Design a 3-look group sequential trial:
# - 2 interim analyses + 1 final analysis
# - O'Brien-Fleming efficacy boundaries
# - Overall one-sided alpha = 0.025 (two-sided alpha = 0.05)
# - 90% power to detect a standardized effect size of 0.3
gs.design <- gsDesign(
  k     = 3,           # number of analyses (2 interim + 1 final)
  test.type = 1,       # 1 = one-sided (upper boundary only)
  alpha = 0.025,       # one-sided alpha
  beta  = 0.10,        # 1 - power (power = 90%)
  delta = 0.3,         # target standardized effect size
  sfu   = sfLDOF       # O'Brien-Fleming spending function (Lan-DeMets approximation)
)
print(gs.design)
# Plot the boundaries:
plot(gs.design, main="O'Brien-Fleming Group Sequential Boundaries")

######################
#### Code Chunk 4 ####
######################
# Visualize alpha-spending across information fraction:
t.seq <- seq(0.01, 1, by=0.01)
alpha.total <- 0.025
# O'Brien-Fleming spending (Lan-DeMets):
alpha.spent.OF <- sapply(t.seq, function(t) sfLDOF(alpha=alpha.total, t=t)$spend)
# Pocock spending:
alpha.spent.PK <- sapply(t.seq, function(t) sfLDPocock(alpha=alpha.total, t=t, param=NULL)$spend)
plot(t.seq, alpha.spent.OF, type="l", col="steelblue", lwd=2,
     xlab="Information fraction (t = n_k / N)",
     ylab="Cumulative alpha spent",
     main="Alpha-spending functions: O'Brien-Fleming vs. Pocock",
     ylim=c(0, alpha.total))
lines(t.seq, alpha.spent.PK, col="tomato", lwd=2)
abline(h=alpha.total, lty=2, col="gray")
legend("topleft", c("O'Brien-Fleming (sfLDOF)", "Pocock (sfLDPocock)", "Total alpha budget"),
       col=c("steelblue","tomato","gray"), lwd=c(2,2,1), lty=c(1,1,2))

######################
#### Code Chunk 5 ####
######################
# Design with both efficacy AND futility boundaries:
gs.both <- gsDesign(
  k         = 3,
  test.type = 2,      # 2 = one-sided with futility
  alpha     = 0.025,
  beta      = 0.10,
  delta     = 0.3,
  sfu       = sfLDOF, # O'Brien-Fleming efficacy spending
  sfl       = sfLDPocock  # Pocock futility spending
)
plot(gs.both,
     main="Group Sequential Design: Efficacy and Futility Boundaries")

######################
#### Code Chunk 6 ####
######################
# Compare fixed vs. group sequential sample size requirements:
# Fixed sample design:
n.fixed <- ceiling(power.t.test(delta=0.3, sd=1, sig.level=0.05, power=0.90)$n)
cat("Fixed-sample design (no interim looks): n =", n.fixed, "per arm\n")
# Group sequential design (3 looks, O'Brien-Fleming):
cat("Group sequential design (3 looks, O'Brien-Fleming):\n")
cat("  Max n:", ceiling(gs.design$n.I[3]), "per arm (if trial runs to completion)\n")
cat("  Expected n under H1 (treatment works):",
    round(gs.design$en[2], 0), "per arm\n")
cat("  Expected n under H0 (treatment doesn't work):",
    round(gs.design$en[1], 0), "per arm\n")

#####################################################################
####  Week 6 Notes Part 5 Permutation-Based FDR at Scale          ####
#####################################################################
######################
#### Code Chunk 1 ####
######################
library(ALL); data(ALL)
library(limma)

# Focus on the sex comparison: which genes differ between male and female patients?
sex     <- pData(ALL)$sex
valid   <- !is.na(sex)
exprs.v <- exprs(ALL)[, valid]
sex.v   <- sex[valid]

# Use a subset of genes for speed (first 500 genes):
set.seed(42)
gene.subset <- sample(rownames(exprs.v), 500)
exprs.sub   <- exprs.v[gene.subset, ]

# Step 1: Observed t-statistics for all 500 genes at once using limma:
design.obs <- model.matrix(~ sex.v)
fit.obs    <- eBayes(lmFit(exprs.sub, design.obs))
t.obs      <- fit.obs$t[, "sex.vM"]  # observed t-statistics

cat("Observed statistics computed for", length(t.obs), "genes\n")
cat("Range of observed |t|:", round(min(abs(t.obs)), 3), "to",
    round(max(abs(t.obs)), 3), "\n")

######################
#### Code Chunk 2 ####
######################
# Step 2: Generate permutation null distribution.
# For each permutation, shuffle sex labels and recompute all t-statistics.
n.perm  <- 200   # 200 permutations (1000+ recommended in practice)
t.perm  <- matrix(NA, nrow = length(t.obs), ncol = n.perm)

set.seed(99)
for (b in 1:n.perm) {
  sex.perm     <- sample(sex.v)          # shuffle labels
  design.perm  <- model.matrix(~ sex.perm)
  fit.perm     <- eBayes(lmFit(exprs.sub, design.perm))
  t.perm[, b]  <- fit.perm$t[, "sex.permM"]
}

cat("Permutation matrix dimensions:", nrow(t.perm), "genes x",
    ncol(t.perm), "permutations\n")

######################
#### Code Chunk 3 ####
######################
# Step 3: Permutation p-values, pooled approach.
# The null distribution is the collection of ALL permuted |t| values across all genes.
# For each gene, p-value = fraction of null values >= observed |t|.
null.dist <- as.vector(abs(t.perm))   # pool all permuted statistics

pvals.perm <- sapply(abs(t.obs), function(t.obs.g) {
  mean(null.dist >= t.obs.g)
})
# Avoid exact zeros (floor at 1 / total permutations):
pvals.perm <- pmax(pvals.perm, 1 / length(null.dist))

# Compare to analytical p-values from limma:
pvals.analytical <- fit.obs$p.value[, "sex.vM"]

par(mfrow = c(1, 2))
hist(pvals.perm, breaks = 20, main = "Permutation p-values",
     xlab = "p-value", col = "steelblue", border = "white")
hist(pvals.analytical, breaks = 20, main = "Analytical p-values (limma)",
     xlab = "p-value", col = "tomato", border = "white")
par(mfrow = c(1, 1))

cat("Permutation p-values < 0.05:", sum(pvals.perm < 0.05), "\n")
cat("Analytical p-values < 0.05: ", sum(pvals.analytical < 0.05), "\n")

######################
#### Code Chunk 4 ####
######################
library(qvalue)

# FDR from permutation p-values:
qvals.perm       <- qvalue(pvals.perm)$qvalues

# FDR from analytical p-values:
qvals.analytical <- qvalue(pvals.analytical)$qvalues

# Comparison:
cat("=== FDR at q < 0.05 ===\n")
cat("Permutation-based:  ", sum(qvals.perm < 0.05),
    "genes significant\n")
cat("Analytical (limma): ", sum(qvals.analytical < 0.05),
    "genes significant\n")

cat("\n=== FDR at q < 0.20 ===\n")
cat("Permutation-based:  ", sum(qvals.perm < 0.20),
    "genes significant\n")
cat("Analytical (limma): ", sum(qvals.analytical < 0.20),
    "genes significant\n")

# Scatter plot: permutation vs. analytical q-values
plot(qvals.analytical, qvals.perm,
     pch = 16, cex = 0.5, col = "steelblue",
     xlab = "Analytical q-value (limma)",
     ylab = "Permutation q-value",
     main = "Analytical vs. Permutation FDR Estimates")
abline(0, 1, col = "red", lty = 2)

######################
#### Code Chunk 5 ####
######################
# Illustrate calibration: compare the null p-value distribution
# (from permuted data, where H0 is true by construction)
# to the uniform distribution it should follow if well-calibrated.

# Generate p-values from a single permutation (all H0 true):
sex.perm1   <- sample(sex.v)
design.p1   <- model.matrix(~ sex.perm1)
fit.p1      <- eBayes(lmFit(exprs.sub, design.p1))
pvals.null.analytical <- fit.p1$p.value[, "sex.perm1M"]

# Permutation null p-values for same permutation:
null.1perm <- as.vector(abs(t.perm[, 1]))  # use first permutation column as reference
pvals.null.perm <- sapply(abs(fit.p1$t[, "sex.perm1M"]), function(t) {
  mean(null.dist >= t)
})

par(mfrow = c(1, 2))
hist(pvals.null.analytical, breaks = 20,
     main = "Null analytical p-values\n(should be uniform)",
     xlab = "p-value", col = "tomato", border = "white")
abline(h = length(pvals.null.analytical) / 20, col = "black", lty = 2, lwd = 2)
hist(pvals.null.perm, breaks = 20,
     main = "Null permutation p-values\n(should be uniform)",
     xlab = "p-value", col = "steelblue", border = "white")
abline(h = length(pvals.null.perm) / 20, col = "black", lty = 2, lwd = 2)
par(mfrow = c(1, 1))




