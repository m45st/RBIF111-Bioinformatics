

#####################
#### Week 8 code ####
#####################

##################################################################
####  Week 8 Notes Part 1 Advanced Statistical Modeling       ####
##################################################################
######################
#### Code Chunk 1 ####
######################
install.packages(c("lme4", "ggplot2", "gee", "MatchIt", "WeightIt",
                   "mediation", "mice", "pROC", "ivreg", "metafor", "mgcv"))

######################
#### Code Chunk 2 ####
######################
set.seed(1234)
n.batch <- 7 # number of batches
n.reps <- 3 # n replicated measurements in each batch
sd.batch <- 1.0 # sd of random effect term (sigma_r)
sd.rep <- 0.2 # sd of measurement error, epsilon
mu <- 1.0 # grand mean
# now we will generate 21 measurements: 3 per batch, 7 batches:
# sample 7 distinct values for alpha_i; replicate 3 times:
batch.eff <- rep(rnorm(n.batch, sd=sd.batch), n.reps) # alpha-term
rep.eff <- rnorm(n.reps*n.batch, sd=sd.rep) # sample measurement err
re.df <- data.frame(batch=rep(paste("b", 1:n.batch), n.reps),
                    y=mu+batch.eff+rep.eff)
boxplot(y~batch, re.df)
library(lme4)
lmer(y~(1|batch), re.df)

######################
#### Code Chunk 3 ####
######################
library(lme4)
library(ALL); data(ALL)
set.seed(42)
# Anchor each patient's random intercept to their real expression value
# for one gene, then simulate a longitudinal on-treatment trajectory:
gene.names     <- rownames(exprs(ALL))
biomarker.gene <- gene.names[75]
baseline.expr  <- exprs(ALL)[biomarker.gene, ]
n.patients <- length(baseline.expr)
n.times    <- 3
patient.id <- rep(1:n.patients, each=n.times)
time.pts   <- rep(c(0, 14, 28), times=n.patients)
treatment  <- rep(sample(c(0,1), n.patients, replace=TRUE), each=n.times)
b0.i       <- rep(baseline.expr, each=n.times)             # real per-patient baseline
mu.true    <- -0.02*time.pts + 0.05*treatment*time.pts     # simulated on-treatment drift
noise      <- rnorm(n.patients*n.times, sd=0.3)
outcome    <- b0.i + mu.true + noise
long.df <- data.frame(patient=factor(patient.id), time=time.pts,
                       treatment=factor(treatment), outcome=outcome)
lme.fit <- lmer(outcome ~ time * treatment + (1|patient), data=long.df)
summary(lme.fit)

######################
#### Code Chunk 4 ####
######################
library(ggplot2)
ggplot(long.df, aes(x=time, y=outcome, group=patient, color=treatment)) +
  geom_line(alpha=0.4) +
  stat_summary(aes(group=treatment), fun=mean, geom="line", linewidth=1.5) +
  labs(title="Simulated biomarker-gene trajectories by treatment group",
       x="Time (days)", y="Gene expression (log2)") +
  theme_minimal()

######################
#### Code Chunk 5 ####
######################
library(gee)
long.df$patient.num <- as.numeric(long.df$patient)
long.df.sorted <- long.df[order(long.df$patient.num),]
gee.fit <- gee(outcome ~ time * treatment,
               id=patient.num,
               data=long.df.sorted,
               corstr="exchangeable")
summary(gee.fit)$coefficients

######################
#### Code Chunk 6 ####
######################
library(mgcv)
library(ALL); data(ALL)
# Adjust a gene's real expression for a possibly nonlinear age effect
# while estimating a real BT-subtype effect, using real ALL clinical data:
gene.names <- rownames(exprs(ALL))
adj.gene   <- gene.names[300]
bt.two     <- substring(as.character(pData(ALL)$BT), 1, 1)  # collapse to B/T
treat.bin  <- as.integer(bt.two == "T")
sex.bin    <- as.integer(pData(ALL)$sex == "M")
valid <- !is.na(pData(ALL)$age) & !is.na(bt.two) & !is.na(sex.bin)
adj.df <- data.frame(outcome = exprs(ALL)[adj.gene, valid],
                      age     = pData(ALL)$age[valid],
                      treat   = factor(treat.bin[valid]),
                      sex     = factor(sex.bin[valid]))

# Model 1: linear covariate adjustment (standard ANCOVA approach):
lm.adj <- lm(outcome ~ age + treat + sex, data=adj.df)

# Model 2: GAM with smooth age adjustment:
gam.adj <- gam(outcome ~ s(age) + treat + sex, data=adj.df, method="REML")

cat("=== Linear adjustment (ANCOVA) ===\n")
print(summary(lm.adj)$coefficients)

cat("\n=== GAM adjustment (smooth age + linear treatment/sex) ===\n")
print(summary(gam.adj)$p.table)    # parametric (linear) terms
cat("\nSmooth terms:\n")
print(summary(gam.adj)$s.table)    # smooth terms

######################
#### Code Chunk 7 ####
######################
# Visualize the age effect the GAM estimated on the gene's expression:
par(mfrow=c(1,2))
plot(gam.adj, select=1, shade=TRUE, shade.col="lightblue",
     xlab="Age", ylab="Smooth effect of age f(age)",
     main="GAM: smooth age adjustment")
abline(h=0, lty=2, col="gray")
# Compare the linear and GAM age adjustment:
age.seq <- seq(min(adj.df$age), max(adj.df$age), length.out=200)
pred.lm.age  <- coef(lm.adj)["(Intercept)"] + coef(lm.adj)["age"] * age.seq
pred.gam.age <- predict(gam.adj,
                         newdata=data.frame(age=age.seq,
                                            treat=factor(0, levels=c(0,1)),
                                            sex=factor(0, levels=c(0,1))))
plot(adj.df$age, adj.df$outcome, pch=16, col="gray70", cex=0.7,
     xlab="Age", ylab="Gene expression (log2)",
     main="Linear vs. GAM age adjustment")
lines(age.seq, pred.lm.age + mean(adj.df$outcome) - mean(pred.lm.age),
      col="red", lwd=2, lty=2)
lines(age.seq, pred.gam.age, col="steelblue", lwd=2)
legend("bottomright", c("Linear adjustment","GAM smooth"),
       col=c("red","steelblue"), lwd=2, lty=c(2,1))
par(mfrow=c(1,1))

######################
#### Code Chunk 8 ####
######################
# Step 1: Fit a GAM with smooth terms for all continuous covariates.
# Check the edf of each smooth term:
cat("Smooth term edf (estimated degrees of freedom):\n")
cat("  s(age):", round(summary(gam.adj)$s.table[,"edf"], 2), "\n")
cat("  edf = 1 means linear; higher = more nonlinear\n\n")

# Step 2: Compare AIC of linear vs. GAM adjustment:
cat("AIC comparison:\n")
cat("  Linear model AIC:", round(AIC(lm.adj), 2), "\n")
cat("  GAM AIC:         ", round(AIC(gam.adj), 2), "\n")
cat("  Delta AIC:       ", round(AIC(lm.adj) - AIC(gam.adj), 2),
    "(positive = GAM fits better)\n\n")

# Step 3: Formal test -- is the smooth significantly nonlinear?
# The p-value for s(age) in the GAM summary tests H0: f(age) is linear
cat("GAM smooth term p-value:\n")
print(summary(gam.adj)$s.table[, c("edf","F","p-value")])

# Step 4: If edf ≈ 1 for a covariate, simplify to linear:
# Fit an alternative with linear age (to confirm it's inadequate here):
gam.linear.age <- gam(outcome ~ age + treat + sex, data=adj.df, method="REML")
cat("\nAIC with linear age:", round(AIC(gam.linear.age), 2),
    "(vs GAM smooth:", round(AIC(gam.adj), 2), ")\n")

######################
#### Code Chunk 9 ####
######################
# Compare treatment effect estimates from linear vs. GAM adjustment:
treat.lm  <- summary(lm.adj)$coefficients["treat1", ]
treat.gam <- summary(gam.adj)$p.table["treat1", ]

cat("Treatment effect estimate:\n")
cat("  Linear adjustment: est =", round(treat.lm["Estimate"], 3),
    "  SE =", round(treat.lm["Std. Error"], 3),
    "  p =", round(treat.lm["Pr(>|t|)"], 4), "\n")
cat("  GAM adjustment:    est =", round(treat.gam["Estimate"], 3),
    "  SE =", round(treat.gam["Std. Error"], 3),
    "  p =", round(treat.gam["Pr(>|t|)"], 4), "\n")

#######################
#### Code Chunk 10 ####
#######################
library(ALL); data(ALL)
library(MatchIt)
bt.bin <- as.integer(grepl("^B", pData(ALL)$BT))
sex.bin <- as.integer(pData(ALL)$sex == "M")
fusion <- as.integer(!is.na(pData(ALL)$"fusion protein"))
date.cr.chr <- as.character(pData(ALL)$date.cr)
diag.chr <- as.character(pData(ALL)$diagnosis)
valid <- !is.na(date.cr.chr) & !is.na(diag.chr) &
         date.cr.chr != "" & diag.chr != "" &
         !is.na(sex.bin) & !is.na(bt.bin)
date.cr.t <- strptime(date.cr.chr[valid], "%m/%d/%Y")
diag.t    <- strptime(diag.chr[valid],    "%m/%d/%Y")
d2r       <- as.numeric(date.cr.t - diag.t)
ps.df <- data.frame(treat=bt.bin[valid], sex=sex.bin[valid],
                    fusion=fusion[valid], d2r=d2r)
ps.df <- ps.df[!is.na(ps.df$d2r) & !is.na(ps.df$sex),]
ps.model <- glm(treat ~ sex + fusion, data=ps.df, family="binomial")
ps.df$propensity.score <- predict(ps.model, type="response")
par(mfrow=c(1,2))
boxplot(propensity.score ~ treat, data=ps.df,
        names=c("T-cell","B-cell"), col=c("tomato","steelblue"),
        main="Propensity scores before matching", ylab="P(B-cell | covariates)")
match.out <- matchit(treat ~ sex + fusion, data=ps.df, method="nearest", ratio=1)
summary(match.out)
matched.df <- match.data(match.out)
boxplot(propensity.score ~ treat, data=matched.df,
        names=c("T-cell","B-cell"), col=c("tomato","steelblue"),
        main="Propensity scores after matching", ylab="P(B-cell | covariates)")
par(mfrow=c(1,1))

#######################
#### Code Chunk 11 ####
#######################
t.test(d2r ~ treat, data=matched.df)

#######################
#### Code Chunk 12 ####
#######################
library(WeightIt)
ipw.out <- weightit(treat ~ sex + fusion, data=ps.df, method="ps", estimand="ATE")
ps.df$ipw.weight <- ipw.out$weights
ipw.model <- lm(d2r ~ treat, data=ps.df, weights=ipw.weight)
summary(ipw.model)$coefficients

#######################
#### Code Chunk 13 ####
#######################
library(ivreg)
set.seed(7)
n.mr <- 200
# Z: a simulated cis-eQTL genotype (0/1 carrier of a variant allele) that
# shifts expression of a biomarker gene; genotype is fixed at conception,
# so it satisfies the instrument's independence assumption by design:
Z <- rbinom(n.mr, 1, 0.5)
U <- rnorm(n.mr)                       # unmeasured confounder (e.g. cell composition)
# T: expression of the biomarker gene, driven by the eQTL and the confounder:
T.mr <- 0.8*Z + 0.6*U + rnorm(n.mr, sd=0.5)
# Y: clinical outcome, driven by gene expression (true causal effect = 2)
# and independently by the same unmeasured confounder:
Y.mr <- 2*T.mr - 1.5*U + rnorm(n.mr)
mr.df <- data.frame(Y=Y.mr, T=T.mr, Z=Z)
cat("Naive OLS estimate (biased):", round(coef(lm(Y ~ T, data=mr.df))["T"], 3), "\n")
mr.fit <- ivreg(Y ~ T | Z, data=mr.df)
cat("Mendelian randomization estimate (2SLS):", round(coef(mr.fit)["T"], 3), "\n")
summary(mr.fit)$coefficients

#######################
#### Code Chunk 14 ####
#######################
library(mediation)
library(ALL); data(ALL)
set.seed(99)
# A: presence of a BCR/ABL fusion transcript (real fusion protein status)
fusion.status  <- as.integer(!is.na(pData(ALL)$"fusion protein"))
# M: expression of a gene downstream of BCR/ABL kinase signaling (illustrative)
gene.names     <- rownames(exprs(ALL))
mediator.gene  <- gene.names[500]
relapse.status <- pData(ALL)$relapse
valid.med <- !is.na(fusion.status) & !is.na(relapse.status)
med.df <- data.frame(A = fusion.status[valid.med],
                      M = exprs(ALL)[mediator.gene, valid.med],
                      Y = as.integer(relapse.status[valid.med]))
med.model <- lm(M ~ A, data=med.df)
out.model <- glm(Y ~ A + M, data=med.df, family="binomial")
med.out <- mediate(med.model, out.model, treat="A", mediator="M",
                   sims=500, boot=TRUE)
summary(med.out)

#######################
#### Code Chunk 15 ####
#######################
library(mice)
library(ALL); data(ALL)
bt.bin2 <- as.integer(grepl("^B", pData(ALL)$BT))
sex.bin2 <- as.integer(pData(ALL)$sex == "M")
date.cr.chr2 <- as.character(pData(ALL)$date.cr)
diag.chr2    <- as.character(pData(ALL)$diagnosis)
valid2 <- !is.na(diag.chr2) & diag.chr2 != ""
date.cr.t2  <- strptime(date.cr.chr2[valid2], "%m/%d/%Y")
diag.t2     <- strptime(diag.chr2[valid2],    "%m/%d/%Y")
d2r2        <- as.numeric(date.cr.t2 - diag.t2)
mi.df <- data.frame(bt=bt.bin2[valid2], sex=sex.bin2[valid2], d2r=d2r2)
set.seed(55)
mi.df$sex[sample(nrow(mi.df), floor(0.2*nrow(mi.df)))] <- NA
mi.df$d2r[sample(nrow(mi.df), floor(0.2*nrow(mi.df)))] <- NA
cat("Missing values per variable:\n"); colSums(is.na(mi.df))
imp <- mice(mi.df, m=5, method="pmm", seed=100, printFlag=FALSE)
fit.imp <- with(imp, lm(d2r ~ bt + sex))
summary(pool(fit.imp))

#######################
#### Code Chunk 16 ####
#######################
library(mice)
library(ALL); data(ALL)
set.seed(42)
# Anchor the trial to a real gene-expression biomarker: patients above the
# cohort median for this gene are "biomarker-positive."
gene.names     <- rownames(exprs(ALL))
biomarker.gene <- gene.names[900]
biomarker.expr <- exprs(ALL)[biomarker.gene, ]
biomarker.pos  <- as.integer(biomarker.expr > median(biomarker.expr))
n.trial    <- length(biomarker.pos)
rand.group <- rbinom(n.trial, 1, 0.5)
# Biomarker-positive patients comply more consistently with assigned treatment:
comply.prob  <- ifelse(biomarker.pos==1, 0.9, 0.65)
complied     <- ifelse(rand.group==1, rbinom(n.trial, 1, comply.prob), 1)
actual.treat <- rand.group * complied
# Biomarker-positive patients also show a larger true treatment effect:
treat.effect <- ifelse(biomarker.pos==1, -3, -0.5)
true.outcome <- 10 + actual.treat*treat.effect + rnorm(n.trial, sd=2)
# Informative dropout: sicker patients more likely to drop out:
dropout.prob <- plogis(-2 + 0.15*true.outcome)
outcome.obs <- ifelse(rbinom(n.trial, 1, dropout.prob), NA, true.outcome)
trial.df2 <- data.frame(rand.group=rand.group, complied=complied,
                         actual.treat=actual.treat, outcome=outcome.obs,
                         biomarker=factor(biomarker.pos))
cat("Enrolled:", n.trial, " | Non-compliant:", sum(rand.group==1 & complied==0),
    " | Missing outcome:", sum(is.na(outcome.obs)), "\n\n")
# Complete-case ITT, overall and within the biomarker-positive subgroup:
cc.itt <- lm(outcome ~ rand.group,
             data=trial.df2[!is.na(trial.df2$outcome),])
cat("Complete-case ITT (overall):           ", round(coef(cc.itt)["rand.group"], 3), "\n")
cc.itt.bpos <- lm(outcome ~ rand.group,
                   data=trial.df2[!is.na(trial.df2$outcome) & trial.df2$biomarker==1,])
cat("Complete-case ITT (biomarker-positive):", round(coef(cc.itt.bpos)["rand.group"], 3), "\n")
# Complete-case per-protocol:
pp.mask <- trial.df2$complied==1 & !is.na(trial.df2$outcome)
cc.pp <- lm(outcome ~ actual.treat, data=trial.df2[pp.mask,])
cat("Complete-case PP (overall):            ", round(coef(cc.pp)["actual.treat"], 3), "\n")
# Multiple imputation ITT (recommended primary analysis), overall:
imp.trial <- mice(trial.df2[,c("rand.group","outcome","biomarker")], m=10,
                  method="pmm", seed=99, printFlag=FALSE)
pooled.mitt <- pool(with(imp.trial, lm(outcome ~ rand.group)))
cat("MI-ITT (overall):                      ", round(summary(pooled.mitt)$estimate[2], 3), "\n")

#######################
#### Code Chunk 17 ####
#######################
library(ALL); data(ALL)
library(pROC)
b.mask <- !is.na(pData(ALL)$relapse)
relapse.wo.na <- pData(ALL)$relapse[b.mask]
ge <- exprs(ALL)["1584_at", b.mask]
glm.fit <- glm(relapse.wo.na ~ ge, family="binomial")
pred.prob <- predict(glm.fit, type="response")
roc.obj <- roc(relapse.wo.na, pred.prob, quiet=TRUE)
plot(roc.obj, col="steelblue", lwd=2,
     main=paste0("ROC Curve: gene 1584_at predicting relapse\nAUC = ",
                  round(auc(roc.obj), 3)))
abline(a=0, b=1, lty=2, col="gray")

#######################
#### Code Chunk 18 ####
#######################
sex.var <- as.integer(pData(ALL)$sex[b.mask] == "M")
complete.mask <- !is.na(sex.var)
relapse.cc   <- relapse.wo.na[complete.mask]
ge.cc        <- ge[complete.mask]
sex.cc       <- sex.var[complete.mask]
glm.fit.cc   <- glm(relapse.cc ~ ge.cc, family="binomial")
pred.prob.cc <- predict(glm.fit.cc, type="response")
roc.obj.cc   <- roc(relapse.cc, pred.prob.cc, quiet=TRUE)
glm.fit2     <- glm(relapse.cc ~ ge.cc + sex.cc, family="binomial")
pred.prob2   <- predict(glm.fit2, type="response")
roc.obj2     <- roc(relapse.cc, pred.prob2, quiet=TRUE)
plot(roc.obj.cc, col="steelblue", lwd=2, main="ROC Curve Comparison")
lines(roc.obj2, col="tomato", lwd=2)
legend("bottomright",
       legend=c(paste0("Gene only (AUC=", round(auc(roc.obj.cc),3),")"),
                paste0("Gene + Sex (AUC=", round(auc(roc.obj2),3),")")),
       col=c("steelblue","tomato"), lwd=2)
roc.test(roc.obj.cc, roc.obj2)

#######################
#### Code Chunk 19 ####
#######################
best.coords <- coords(roc.obj.cc, "best", best.method="youden")
print(best.coords)

#######################
#### Code Chunk 20 ####
#######################
library(metafor)
# Simulate meta-analysis of a gene's age-association across 8 independent datasets,
# analogous to what Tyshkovskiy et al. do across 96 datasets genome-wide:
set.seed(55)
n.studies <- 8
mu.true  <- 0.45    # true pooled log-fold-change per unit age
tau.sq   <- 0.04    # between-study variance (strain/tissue heterogeneity)
study.effects <- rnorm(n.studies, mean=mu.true, sd=sqrt(tau.sq))
study.se      <- c(0.08, 0.12, 0.18, 0.10, 0.22, 0.09, 0.15, 0.20)
study.obs     <- study.effects + rnorm(n.studies, 0, study.se)
study.df <- data.frame(
  study     = paste0("Dataset_", LETTERS[1:n.studies]),
  yi        = study.obs,
  sei       = study.se,
  n.samples = c(120, 65, 35, 95, 28, 110, 50, 40)
)
print(study.df)
# Fit random-effects meta-analysis with REML:
meta.re <- rma.uni(yi=yi, sei=sei, data=study.df, method="REML")
summary(meta.re)

#######################
#### Code Chunk 21 ####
#######################
# Forest plot -- the standard meta-analysis visualization:
forest(meta.re, slab=study.df$study,
       xlab="Log fold-change per unit age",
       main="Random-effects meta-analysis across 8 datasets",
       header=TRUE)

#######################
#### Code Chunk 22 ####
#######################
meta.fe <- rma.uni(yi=yi, sei=sei, data=study.df, method="FE")
cat("Fixed-effects estimate:", round(meta.fe$b, 3),
    "  95% CI: [", round(meta.fe$ci.lb, 3), ",", round(meta.fe$ci.ub, 3), "]\n")
cat("Random-effects estimate:", round(meta.re$b, 3),
    "  95% CI: [", round(meta.re$ci.lb, 3), ",", round(meta.re$ci.ub, 3), "]\n")
cat("I-squared:", round(meta.re$I2, 1), "%\n")
cat("tau-squared:", round(meta.re$tau2, 4), "\n")

#######################
#### Code Chunk 23 ####
#######################
install.packages("brms")
# brms requires RStan; follow installation instructions at https://mc-stan.org/rstan/

#######################
#### Code Chunk 24 ####
#######################
library(brms)
library(ALL); data(ALL)

# Reconstruct days-to-remission dataset (as in Weeks 3 and 7):
ALL.pdat  <- pData(ALL)
date.cr.t <- strptime(as.character(ALL.pdat$date.cr), "%m/%d/%Y")
diag.t    <- strptime(as.character(ALL.pdat$diagnosis), "%m/%d/%Y")
d2r       <- as.numeric(date.cr.t - diag.t)
gene.expr <- exprs(ALL)["34852_g_at", ]
valid     <- !is.na(d2r)
bayes.df  <- data.frame(D2R = d2r[valid], G = gene.expr[valid])

# Bayesian linear regression with weakly informative priors:
# Prior on intercept: normal centered at the sample mean D2R, wide SD
# Prior on slope: normal centered at 0 (skeptical prior; no assumed direction)
# Prior on sigma: half-normal (must be positive)
bayes.lm <- brm(
  formula = D2R ~ G,
  data    = bayes.df,
  family  = gaussian(),
  prior   = c(
    prior(normal(40, 50),  class = Intercept),
    prior(normal(0, 20),   class = b),
    prior(normal(0, 30),   class = sigma, lb = 0)
  ),
  chains  = 4,
  iter    = 2000,
  warmup  = 1000,
  seed    = 42,
  refresh = 0    # suppress iteration output
)
summary(bayes.lm)

#######################
#### Code Chunk 25 ####
#######################
# Visualize posterior distributions:
plot(bayes.lm, variable = c("b_Intercept", "b_G", "sigma"))

#######################
#### Code Chunk 26 ####
#######################
# Posterior predictive check: does the model generate data that look like the real data?
pp_check(bayes.lm, ndraws = 50,
         type = "dens_overlay") +
  ggplot2::labs(title = "Posterior predictive check: D2R ~ gene expression")

#######################
#### Code Chunk 27 ####
#######################
library(lme4)
library(ALL); data(ALL)
# Reuse the gene-expression longitudinal trial simulation from earlier in
# this Note (real per-patient baseline, simulated on-treatment trajectory):
set.seed(42)
gene.names     <- rownames(exprs(ALL))
biomarker.gene <- gene.names[75]
baseline.expr  <- exprs(ALL)[biomarker.gene, ]
n.patients <- length(baseline.expr); n.times <- 3
patient.id <- rep(1:n.patients, each = n.times)
time.pts   <- rep(c(0, 14, 28), times = n.patients)
treatment  <- rep(sample(c(0, 1), n.patients, replace = TRUE), each = n.times)
b0.i       <- rep(baseline.expr, each = n.times)
outcome    <- b0.i - 0.02*time.pts + 0.05*treatment*time.pts +
              rnorm(n.patients * n.times, sd = 0.3)
long.df    <- data.frame(patient   = factor(patient.id),
                          time      = time.pts,
                          treatment = factor(treatment),
                          outcome   = outcome)

# Bayesian mixed-effects model, same formula as lmer:
bayes.lme <- brm(
  formula = outcome ~ time * treatment + (1 | patient),
  data    = long.df,
  family  = gaussian(),
  prior   = c(
    prior(normal(0, 10),  class = Intercept),
    prior(normal(0, 5),   class = b),
    prior(normal(0, 3),   class = sd,    lb = 0),
    prior(normal(0, 2),   class = sigma, lb = 0)
  ),
  chains  = 4,
  iter    = 2000,
  warmup  = 1000,
  seed    = 7,
  refresh = 0
)

# Compare fixed effects: Bayesian vs. REML (lmer):
lme.fit  <- lmer(outcome ~ time * treatment + (1|patient), data = long.df)
cat("=== Fixed effects comparison ===\n")
cat("Parameter         | Bayesian (mean)  | REML\n")
cat("--------------------------------------------------\n")
bayes.fe <- fixef(bayes.lme)[, "Estimate"]
reml.fe  <- fixef(lme.fit)
for (nm in names(reml.fe)) {
  b.val <- bayes.fe[nm]
  r.val <- reml.fe[nm]
  if (!is.na(b.val))
    cat(sprintf("%-18s | %8.3f         | %8.3f\n", nm, b.val, r.val))
}

# Posterior for random effect SD:
cat("\nPosterior for random effect SD (sigma_b):\n")
print(VarCorr(bayes.lme))

#######################
#### Code Chunk 28 ####
#######################
# Demonstrate Bayesian Ridge (normal prior) vs. Bayesian Lasso (Laplace prior)
# on a small gene expression prediction problem:
set.seed(42)
n.small  <- 40
p.small  <- 20
X.small  <- matrix(rnorm(n.small * p.small), nrow = n.small)
colnames(X.small) <- paste0("G", 1:p.small)
# Only first 3 genes have true effects:
y.small <- 2*X.small[,1] - 1.5*X.small[,2] + X.small[,3] + rnorm(n.small)
small.df <- as.data.frame(cbind(y = y.small, X.small))

# Bayesian Ridge (normal prior, tau=1):
bayes.ridge <- brm(
  formula = y ~ .,
  data    = small.df,
  prior   = prior(normal(0, 1), class = b),
  chains  = 2, iter = 1500, warmup = 500, seed = 1, refresh = 0
)

# Bayesian Lasso (Laplace prior):
bayes.lasso <- brm(
  formula = y ~ .,
  data    = small.df,
  prior   = prior(double_exponential(0, 1), class = b),
  chains  = 2, iter = 1500, warmup = 500, seed = 1, refresh = 0
)

# Compare posterior means for all coefficients:
ridge.coefs <- fixef(bayes.ridge)[, "Estimate"]
lasso.coefs <- fixef(bayes.lasso)[, "Estimate"]
coef.comp   <- data.frame(
  gene        = names(ridge.coefs[-1]),
  ridge       = round(ridge.coefs[-1], 3),
  lasso       = round(lasso.coefs[-1], 3)
)
cat("Coefficient comparison (true effects: G1=2, G2=-1.5, G3=1, rest=0):\n")
print(coef.comp)

##################################################
####  Week 8 Notes Part 2 NLME                ####
##################################################
######################
#### Code Chunk 1 ####
######################
install.packages("nlme")   # if not already installed

######################
#### Code Chunk 2 ####
######################
library(nlme)

set.seed(42)
n.patients <- 20
dose       <- 100    # mg, same for all patients
# True population parameters:
V.pop  <- 10.0      # L, volume of distribution
ke.pop <- 0.15      # 1/hr, elimination rate constant
# Between-patient variability (log-normal):
V.sd   <- 0.3       # SD of log(V) across patients
ke.sd  <- 0.25      # SD of log(ke) across patients

# Sampling times for all patients:
times <- c(0.5, 1, 2, 4, 6, 8, 12, 24)

# Generate individual patient parameters and observations:
pk.data <- do.call(rbind, lapply(1:n.patients, function(i) {
  V.i  <- V.pop  * exp(rnorm(1, sd = V.sd))
  ke.i <- ke.pop * exp(rnorm(1, sd = ke.sd))
  conc <- (dose / V.i) * exp(-ke.i * times)
  conc.obs <- conc * exp(rnorm(length(times), sd = 0.15))  # proportional residual error
  data.frame(patient = factor(i), time = times, dose = dose,
             conc = conc.obs, V.true = V.i, ke.true = ke.i)
}))

cat("Dataset dimensions:", nrow(pk.data), "observations from",
    n.patients, "patients\n")
cat("Time points per patient:", length(times), "\n")

# Visualize raw concentration-time profiles:
library(ggplot2)
ggplot(pk.data, aes(x = time, y = conc, group = patient, color = patient)) +
  geom_line(alpha = 0.6) + geom_point(size = 1.5) +
  scale_y_log10() +
  labs(x = "Time (hours)", y = "Concentration (log scale, mg/L)",
       title = "Individual PK profiles: one-compartment model") +
  theme_minimal() + theme(legend.position = "none")

######################
#### Code Chunk 3 ####
######################
# Fit NLME one-compartment model:
# The model function: C(t) = (dose/V) * exp(-ke * t)
# Fixed effects: log(V) and log(ke) at population level
# Random effects: patient-specific deviations in both log(V) and log(ke)

pk.nlme <- nlme(
  conc ~ (dose / V) * exp(-ke * time),
  data   = pk.data,
  fixed  = V + ke ~ 1,                    # both parameters have fixed effects
  random = V + ke ~ 1 | patient,          # both vary randomly across patients
  start  = c(V = 10, ke = 0.15),          # starting values close to truth
  control = nlmeControl(maxIter = 100, tolerance = 1e-4)
)

summary(pk.nlme)

######################
#### Code Chunk 4 ####
######################
# Extract population parameter estimates:
pop.params <- fixed.effects(pk.nlme)
cat("\nPopulation parameter estimates:\n")
cat("  V (volume of distribution): ", round(pop.params["V"], 3), "L",
    "  (true:", V.pop, ")\n")
cat("  ke (elimination rate):       ", round(pop.params["ke"], 4), "1/hr",
    "  (true:", ke.pop, ")\n")
cat("  Half-life (ln2/ke):          ", round(log(2)/pop.params["ke"], 1), "hr\n")

# Between-patient variability (random effect SDs):
cat("\nBetween-patient variability (SD of random effects):\n")
print(VarCorr(pk.nlme))

# Individual patient parameter estimates (empirical Bayes / BLUP):
ind.params <- ranef(pk.nlme)
cat("\nIndividual V estimates (first 5 patients):\n")
print(round(head(pop.params["V"] + ind.params$V, 5), 3))

# Diagnostic: observed vs. predicted:
pk.data$pred <- fitted(pk.nlme)
ggplot(pk.data, aes(x = pred, y = conc)) +
  geom_point(alpha = 0.6, color = "steelblue") +
  geom_abline(intercept = 0, slope = 1, color = "red", lty = 2) +
  labs(x = "Predicted concentration", y = "Observed concentration",
       title = "NLME fit: observed vs. predicted") +
  theme_minimal()

######################
#### Code Chunk 5 ####
######################
set.seed(7)
n.pd    <- 15
doses   <- c(0, 1, 3, 10, 30, 100, 300)   # mg/kg
# True population PD parameters:
Emax.pop  <- 80     # maximum effect
EC50.pop  <- 30     # mg/kg
gamma.pop <- 1.5    # Hill coefficient
E0.pop    <- 5      # baseline

# Generate individual patient PD curves:
pd.data <- do.call(rbind, lapply(1:n.pd, function(i) {
  Emax.i <- Emax.pop  * exp(rnorm(1, sd = 0.2))
  EC50.i <- EC50.pop  * exp(rnorm(1, sd = 0.3))
  E.true <- E0.pop + Emax.i * doses^gamma.pop /
            (EC50.i^gamma.pop + doses^gamma.pop)
  E.obs  <- E.true + rnorm(length(doses), sd = 3)
  data.frame(patient = factor(i), conc.dose = doses,
             effect = E.obs, Emax.true = Emax.i, EC50.true = EC50.i)
}))

# Plot individual dose-response curves:
ggplot(pd.data, aes(x = conc.dose + 0.1, y = effect,
                     group = patient, color = patient)) +
  geom_point(size = 2) + geom_line(alpha = 0.5) +
  scale_x_log10() +
  labs(x = "Dose (mg/kg, log scale)", y = "Effect (%)",
       title = "Individual dose-response curves: Emax model") +
  theme_minimal() + theme(legend.position = "none")

######################
#### Code Chunk 6 ####
######################
# Fit NLME Emax model:
# Fix gamma and E0 as population constants (no random effects on these);
# allow Emax and EC50 to vary between patients.
pd.nlme <- nlme(
  effect ~ E0 + Emax * conc.dose^gamma / (EC50^gamma + conc.dose^gamma),
  data   = pd.data,
  fixed  = Emax + EC50 + gamma + E0 ~ 1,
  random = Emax + EC50 ~ 1 | patient,
  start  = c(Emax = 80, EC50 = 25, gamma = 1.5, E0 = 5),
  control = nlmeControl(maxIter = 200, tolerance = 1e-3)
)

summary(pd.nlme)

pop.pd <- fixed.effects(pd.nlme)
cat("\nPopulation PD parameter estimates:\n")
cat("  Emax:  ", round(pop.pd["Emax"], 2),  "  (true:", Emax.pop,  ")\n")
cat("  EC50:  ", round(pop.pd["EC50"], 2),  "  (true:", EC50.pop,  ")\n")
cat("  gamma: ", round(pop.pd["gamma"], 3), "  (true:", gamma.pop, ")\n")
cat("  E0:    ", round(pop.pd["E0"], 2),    "  (true:", E0.pop,    ")\n")

######################
#### Code Chunk 7 ####
######################
# Visualize population fit vs. individual data:
dose.seq <- exp(seq(log(0.5), log(300), length.out = 100))
pop.curve <- data.frame(
  conc.dose = dose.seq,
  effect = pop.pd["E0"] + pop.pd["Emax"] * dose.seq^pop.pd["gamma"] /
           (pop.pd["EC50"]^pop.pd["gamma"] + dose.seq^pop.pd["gamma"])
)

ggplot(pd.data, aes(x = conc.dose + 0.1, y = effect)) +
  geom_point(aes(color = patient), alpha = 0.6, size = 2) +
  geom_line(data = pop.curve, aes(x = conc.dose, y = effect),
            color = "black", lwd = 1.5) +
  scale_x_log10() +
  labs(x = "Dose (mg/kg, log scale)", y = "Effect (%)",
       title = "NLME Emax fit: individual data + population curve") +
  theme_minimal() + theme(legend.position = "none") +
  annotate("text", x = 100, y = 20,
           label = paste0("EC50 = ", round(pop.pd["EC50"], 1), " mg/kg\n",
                          "Emax = ", round(pop.pd["Emax"], 1), "%"),
           size = 4, hjust = 0)

######################
#### Code Chunk 8 ####
######################
# Refit PK model with proportional residual error:
pk.nlme.prop <- nlme(
  conc ~ (dose / V) * exp(-ke * time),
  data    = pk.data,
  fixed   = V + ke ~ 1,
  random  = V + ke ~ 1 | patient,
  start   = c(V = 10, ke = 0.15),
  weights = varPower(form = ~ fitted(.)),   # proportional error model
  control = nlmeControl(maxIter = 100, tolerance = 1e-3)
)

# Compare AIC: additive vs. proportional error model
cat("AIC comparison:\n")
cat("  Additive error:      ", round(AIC(pk.nlme), 2), "\n")
cat("  Proportional error:  ", round(AIC(pk.nlme.prop), 2), "\n")
cat("  Lower AIC preferred\n")

##################################################
####  Week 8 Notes Part 4 FDA                  ####
##################################################
######################
#### Code Chunk 1 ####
######################
install.packages("fda")

######################
#### Code Chunk 2 ####
######################
library(fda)

# Simulate dose-response curves for 30 patients.
# Each patient has an Emax curve with individual Emax and EC50 values,
# observed at 10 dose levels with measurement noise.
set.seed(42)
n.subj  <- 30
doses   <- c(0, 0.3, 1, 3, 10, 30, 100, 300, 1000, 3000)
log.doses <- log10(doses + 0.1)   # log scale for smooth basis representation

Emax.pop <- 80;  EC50.pop <- 30;  gamma.pop <- 1.5;  E0.pop <- 5

# Individual parameters (log-normal variation):
Emax.ind <- Emax.pop * exp(rnorm(n.subj, sd = 0.25))
EC50.ind <- EC50.pop * exp(rnorm(n.subj, sd = 0.35))

# Generate observed curves (10 dose points per patient, with noise):
obs.matrix <- matrix(NA, nrow = length(doses), ncol = n.subj)
for (i in 1:n.subj) {
  curve.i <- E0.pop + Emax.ind[i] * doses^gamma.pop /
             (EC50.ind[i]^gamma.pop + doses^gamma.pop)
  obs.matrix[, i] <- curve.i + rnorm(length(doses), sd = 4)
}

# Plot the raw observed curves:
matplot(log.doses, obs.matrix, type = "l", lty = 1,
        col = adjustcolor("steelblue", alpha.f = 0.4),
        xlab = "log10(Dose + 0.1)", ylab = "Effect (%)",
        main = "Raw observed dose-response curves (30 patients)")
lines(log.doses, rowMeans(obs.matrix), col = "black", lwd = 3)
legend("topleft", c("Individual curves", "Sample mean"),
       col = c("steelblue", "black"), lty = 1, lwd = c(1, 3), bty = "n")

######################
#### Code Chunk 3 ####
######################
# Represent each curve as a smooth function using a B-spline basis:
# 8 basis functions on the log-dose domain with order 4 (cubic splines)
dose.range <- range(log.doses)
n.basis    <- 8
bspline.basis <- create.bspline.basis(rangeval = dose.range,
                                       nbasis   = n.basis,
                                       norder   = 4)

# Smooth each patient's observations to get functional data object:
# lambda controls smoothness (selected by GCV in practice)
lambda  <- 0.01
fdPar.obj <- fdPar(bspline.basis, Lfdobj = 2, lambda = lambda)

smooth.result <- smooth.basis(argvals = log.doses,
                               y       = obs.matrix,
                               fdParobj = fdPar.obj)
curves.fd <- smooth.result$fd

# Plot smoothed functional data:
plot(curves.fd,
     xlab = "log10(Dose + 0.1)", ylab = "Effect (%)",
     main = "Smoothed dose-response curves: B-spline representation",
     col  = adjustcolor("steelblue", alpha.f = 0.4), lty = 1)
lines(mean.fd(curves.fd), col = "black", lwd = 3)
legend("topleft", c("Smoothed curves", "Functional mean"),
       col = c("steelblue", "black"), lty = 1, lwd = c(1, 3), bty = "n")

######################
#### Code Chunk 4 ####
######################
# Functional mean and standard deviation:
mean.curve  <- mean.fd(curves.fd)
# Compute pointwise SD by evaluating all curves on a grid:
eval.grid   <- seq(dose.range[1], dose.range[2], length.out = 100)
eval.matrix <- eval.fd(eval.grid, curves.fd)
sd.curve    <- apply(eval.matrix, 1, sd)
mean.vals   <- eval.fd(eval.grid, mean.curve)[, 1]

# Plot mean ± 1 SD:
plot(eval.grid, mean.vals, type = "l", col = "black", lwd = 2,
     ylim = range(eval.matrix),
     xlab = "log10(Dose + 0.1)", ylab = "Effect (%)",
     main = "Functional mean ± 1 SD")
polygon(c(eval.grid, rev(eval.grid)),
        c(mean.vals + sd.curve, rev(mean.vals - sd.curve)),
        col = adjustcolor("steelblue", alpha.f = 0.2), border = NA)
lines(eval.grid, mean.vals + sd.curve, col = "steelblue", lty = 2)
lines(eval.grid, mean.vals - sd.curve, col = "steelblue", lty = 2)
legend("topleft", c("Mean curve", "Mean ± 1 SD"),
       col = c("black", "steelblue"), lty = c(1, 2), lwd = c(2, 1), bty = "n")

######################
#### Code Chunk 5 ####
######################
# Compute and visualize the covariance surface:
cov.bifd <- var.fd(curves.fd)
cov.matrix <- eval.bifd(eval.grid, eval.grid, cov.bifd)

# Surface plot:
persp(eval.grid, eval.grid, cov.matrix,
      xlab = "log10(Dose) s", ylab = "log10(Dose) t",
      zlab = "Cov(x(s), x(t))",
      main = "Covariance surface of dose-response curves",
      theta = 30, phi = 20, col = "steelblue", shade = 0.4,
      ticktype = "detailed")

######################
#### Code Chunk 6 ####
######################
# Functional PCA:
fpca.result <- pca.fd(curves.fd, nharm = 4)   # retain 4 FPCs

# Variance explained by each FPC:
var.explained <- fpca.result$varprop * 100
cat("Variance explained by each FPC:\n")
for (k in 1:4) {
  cat("  FPC", k, ":", round(var.explained[k], 1), "%",
      "  (cumulative:", round(sum(var.explained[1:k]), 1), "%)\n")
}

# Plot the eigenfunctions (FPCs):
par(mfrow = c(2, 2))
for (k in 1:4) {
  psi.k <- eval.fd(eval.grid, fpca.result$harmonics[k])
  plot(eval.grid, psi.k, type = "l", col = "steelblue", lwd = 2,
       xlab = "log10(Dose + 0.1)", ylab = "Weight",
       main = paste0("FPC ", k, ": ", round(var.explained[k], 1), "% variance"))
  abline(h = 0, lty = 2, col = "gray")
}
par(mfrow = c(1, 1))

######################
#### Code Chunk 7 ####
######################
# Interpret FPC 1 by showing mean ± perturbation along FPC 1:
# Subjects with positive FPC1 scores have curves that look like mean + c*FPC1;
# subjects with negative FPC1 scores look like mean - c*FPC1.
fpc1.vals <- eval.fd(eval.grid, fpca.result$harmonics[1])
mean.vals.v <- as.vector(mean.vals)
fpc1.vals.v <- as.vector(fpc1.vals)
scale.factor <- 2 * sd(fpca.result$scores[, 1])

plot(eval.grid, mean.vals.v, type = "l", col = "black", lwd = 2,
     ylim = range(c(mean.vals.v + scale.factor * fpc1.vals.v,
                    mean.vals.v - scale.factor * fpc1.vals.v)),
     xlab = "log10(Dose + 0.1)", ylab = "Effect (%)",
     main = "FPC 1 interpretation: mean ± 2 SD along FPC 1")
lines(eval.grid, mean.vals.v + scale.factor * fpc1.vals.v,
      col = "tomato", lwd = 2, lty = 2)
lines(eval.grid, mean.vals.v - scale.factor * fpc1.vals.v,
      col = "steelblue", lwd = 2, lty = 2)
legend("topleft",
       c("Mean curve", "High FPC1 score (+)", "Low FPC1 score (-)"),
       col = c("black", "tomato", "steelblue"), lty = c(1, 2, 2), lwd = 2, bty = "n")

######################
#### Code Chunk 8 ####
######################
# Scalar-on-function regression:
# Outcome: each patient's maximum effect (Emax), a scalar we want to predict
# from their full dose-response curve x_i(t).
# In practice, Emax would be an unknown clinical outcome; here we use the
# true simulated value as a demonstration target.
y.outcome <- Emax.ind   # scalar outcome: individual Emax values

# Set up functional regression:
# Beta function uses same B-spline basis as the predictor, with smoothing
beta.basis <- create.bspline.basis(rangeval = dose.range, nbasis = 8, norder = 4)
beta.fdPar <- fdPar(beta.basis, Lfdobj = 2, lambda = 0.1)

# Functional linear model:
flm.fit <- fRegress(y        = y.outcome,
                     xfdlist  = list(const = rep(1, n.subj),
                                     curve = curves.fd),
                     betalist = list(const  = fdPar(create.constant.basis(dose.range)),
                                     curve  = beta.fdPar))

cat("=== Functional linear model fit ===\n")
cat("Intercept:", round(eval.fd(0, flm.fit$betaestlist$const$fd), 2), "\n")

# Plot the estimated coefficient function beta(t):
beta.hat <- eval.fd(eval.grid, flm.fit$betaestlist$curve$fd)
plot(eval.grid, beta.hat, type = "l", col = "steelblue", lwd = 2,
     xlab = "log10(Dose + 0.1)",
     ylab = expression(hat(beta)(t)),
     main = expression(paste("Scalar-on-function regression: estimated ", beta(t))))
abline(h = 0, lty = 2, col = "gray")

######################
#### Code Chunk 9 ####
######################
# Fitted values and model assessment:
y.fitted <- flm.fit$yhatfdobj
r.squared <- cor(y.outcome, y.fitted)^2
cat("R-squared (functional linear model):", round(r.squared, 3), "\n")

# Compare to scalar regression using only FPC scores (two-step approach):
# Step 1: Extract FPC scores (already computed above)
fpc.scores <- fpca.result$scores[, 1:3]   # first 3 FPCs

# Step 2: Regress outcome on FPC scores:
fpc.df  <- data.frame(y = y.outcome, fpc.scores)
fpc.lm  <- lm(y ~ ., data = fpc.df)
r2.fpc  <- summary(fpc.lm)$r.squared
cat("R-squared (regression on first 3 FPC scores):", round(r2.fpc, 3), "\n")

# The two approaches give similar results; the FPC score approach is simpler
# and connects FDA directly to the standard linear models from earlier weeks.
plot(y.outcome, y.fitted, pch = 16, col = "steelblue",
     xlab = "Observed Emax", ylab = "Fitted Emax",
     main = paste0("Scalar-on-function regression fit\nR² = ",
                   round(r.squared, 3)))
abline(0, 1, col = "red", lty = 2, lwd = 2)

#######################
#### Code Chunk 10 ####
#######################
# Compare dose-response curves between two groups:
# Group 1: patients with high baseline (Emax.ind > median)
# Group 2: patients with low baseline (Emax.ind <= median)
group.label <- ifelse(Emax.ind > median(Emax.ind), "High Emax", "Low Emax")
idx.high    <- which(group.label == "High Emax")
idx.low     <- which(group.label == "Low Emax")

curves.high <- curves.fd[idx.high]
curves.low  <- curves.fd[idx.low]

mean.high <- eval.fd(eval.grid, mean.fd(curves.high))[, 1]
mean.low  <- eval.fd(eval.grid, mean.fd(curves.low))[, 1]
obs.diff  <- mean.high - mean.low

# Permutation test for difference in mean curves:
n.perm    <- 500
max.diff.perm <- numeric(n.perm)
set.seed(7)
for (b in 1:n.perm) {
  perm.idx     <- sample(n.subj)
  perm.high    <- curves.fd[perm.idx[1:length(idx.high)]]
  perm.low     <- curves.fd[perm.idx[(length(idx.high)+1):n.subj]]
  diff.b       <- eval.fd(eval.grid, mean.fd(perm.high))[,1] -
                  eval.fd(eval.grid, mean.fd(perm.low))[,1]
  max.diff.perm[b] <- max(abs(diff.b))
}

# Pointwise and global p-values:
p.pointwise <- sapply(obs.diff, function(d) mean(max.diff.perm >= abs(d)))
p.global    <- mean(max.diff.perm >= max(abs(obs.diff)))

# Plot group mean curves with difference:
par(mfrow = c(1, 2))
plot(eval.grid, mean.high, type = "l", col = "tomato", lwd = 2,
     ylim = range(c(mean.high, mean.low)),
     xlab = "log10(Dose + 0.1)", ylab = "Effect (%)",
     main = "Mean dose-response by Emax group")
lines(eval.grid, mean.low, col = "steelblue", lwd = 2)
legend("topleft", c("High Emax", "Low Emax"),
       col = c("tomato", "steelblue"), lwd = 2, bty = "n")

plot(eval.grid, obs.diff, type = "l", col = "darkgreen", lwd = 2,
     xlab = "log10(Dose + 0.1)", ylab = "Mean difference",
     main = paste0("Difference in mean curves\nGlobal p = ",
                   round(p.global, 3)))
abline(h = 0, lty = 2, col = "gray")
par(mfrow = c(1, 1))
cat("Global permutation p-value:", round(p.global, 3), "\n")
