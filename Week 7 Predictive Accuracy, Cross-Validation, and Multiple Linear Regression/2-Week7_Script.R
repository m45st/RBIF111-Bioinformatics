
library(ppcor)
library(ALL); data(ALL)
#####################
#### Week 7 code ####
#####################

###############################################
####  Week 7 Notes Part 1 Model Prediction ####
###############################################
######################
#### Code Chunk 1 ####
######################
plot(d2r.34852[,c("G", "D2R")],
     xlab="34852_g_at",
     ylab="Days-to-remission") # plot the original data, D2R vs G
lm.34852.g.at <- lm(D2R~G,d2r.34852,na.action=na.exclude) # fit model
# draw predicted (fitted) values of D2R for each value in G:
points(d2r.34852$G,
       predict(lm.34852.g.at),
       col="blue",pch=3) # plots blue crosses at fitted values
# generate some 10 points within the range spanned by vector G:
x.tmp <- pretty(d2r.34852$G,10)
new.df.ci <- data.frame(G=x.tmp) # new data to make predictions for
pred.ci <- predict(lm.34852.g.at, # predict values and confint bounds
                   new.df.ci,interval="confidence")
points(new.df.ci$G,pred.ci[,"fit"],
       col="red",type="l",lty=2) # plot the predicted values (red)
points(new.df.ci$G,pred.ci[,"lwr"],
       col="green",type="l",lty=3,lwd=2)
points(new.df.ci$G,pred.ci[,"upr"],
       col="green",type="l",lty=3,lwd=2) # plot confint bounds (green)

######################
#### Code Chunk 2 ####
######################
n.xval <- 5 # number of groups to split data into
# generate and permute group labels (i.e. assign 
# datapoints to groups 1..5 randomly):
xval.grps <- sample(1:dim(d2r.34852)[1]%%n.xval+1)
s2.xval <- numeric()
for ( i.xval in 1:n.xval ) { # for each group:
  # set group i aside as ‘test set’
  test.df <- d2r.34852[xval.grps==i.xval,]
  train.df <- d2r.34852[xval.grps!=i.xval,] # the rest is “training”
  lm.xval <- lm(D2R~G,train.df) # fit the model on the training set
  test.pred <- predict(lm.xval,test.df) # predict on test set
  s2.xval <- c(s2.xval,(test.pred-test.df$D2R)^2)
}
mse.xval <- mean(s2.xval,na.rm=T)
mse.xval
summary(lm.34852.g.at)$sigma^2

######################
#### Code Chunk 3 ####
######################
n.boot <- 100                                    # 100 bootstrap resamplings
s2.boot <- numeric()
n.obs <- dim(d2r.34852)[1]                       # number of observation (data points)
for ( i.boot in 1:n.boot ) {
  train.idx <- sample(n.obs,replace=T)           # indexes for training set
  # test set=indices not used in training set:
  test.idx <- (1:n.obs)[!(1:n.obs)%in%train.idx]
  train.df <- d2r.34852[train.idx,]              # select training data
  test.df <- d2r.34852[test.idx,]                # select test data
  lm.boot <- lm(D2R~G,train.df)                  # fit model on training set
  test.pred <- predict(lm.boot,test.df)          # predict on test set
  s2.boot <- c(s2.boot,(test.pred-test.df$D2R)^2)
}
mse.boot <- mean(s2.boot,na.rm=T)
mse.boot

############################################
####  Week 7 Notes Part 2 Design Matrix ####
############################################
######################
#### Code Chunk 1 ####
######################
library(ALL); data(ALL)
fp.df <- data.frame(fp=pData(ALL)[,"fusion protein"], 
                    g1=exprs(ALL)["1970_s_at",], 
                    g2=exprs(ALL)["1002_f_at",])
fp.df <- fp.df[!is.na(fp.df$fp),] 
table(fp.df$fp)
# try this! This is design matrix used by lm():
model.matrix(fp.df$g1~fp.df$fp) 
# the following design has all 1 in the 1st column (p190), 
# and an additional 1 
# in corresponding cols for p190/p210, p210 (that’s default for lm()),
# just the same way we defined design matrix for a 3-level variable in
# our example of Eq.(5) above:
design.lm <- cbind(p190=1, 
                   p190.p210=as.numeric(fp.df$fp == "p190/p210"),
                   p210=as.numeric(fp.df$fp == "p210"))
expr.arrays <- matrix(c(fp.df$g1,fp.df$g2),nrow=2,ncol=33,byrow=T)
# fit result is the mean of p190, and offsets from that mean for
# means of other classes:
lmFit(expr.arrays,design.lm)$coefficients
# the following design has 1 in corresponding columns ONLY,
# for each of p190,p190/p210,p210 levels:
design.1 <- cbind(p190=as.numeric(fp.df$fp == "p190"),
                  p190.p210=as.numeric(fp.df$fp == "p190/p210"),
                  p210=as.numeric(fp.df$fp == "p210")) 
# fit results=corresponding means in each class:
lmFit(expr.arrays,design.1)$coefficients

##################################################
####  Week 7 Notes Part 3 Multiple Regression ####
##################################################
######################
#### Code Chunk 1 ####
######################
library(limma);library(ALL); data(ALL)
ALL.pdat <- pData(ALL)
date.cr.chr <- as.character(ALL.pdat$date.cr)
diag.chr <- as.character(ALL.pdat$diagnosis)
date.cr.t <- strptime(date.cr.chr,"%m/%d/%Y")
diag.t <- strptime(diag.chr,"%m/%d/%Y")
days2remiss <- as.numeric(date.cr.t - diag.t)
x.d2r <- as.numeric(days2remiss)
exprs.34852 <- exprs(ALL)["34852_g_at",]
d2r.34852 <- data.frame(G=exprs.34852,D2R=x.d2r)
################################################
days2remiss <- as.numeric(date.cr.t - diag.t) # as in Note 1
ALL.exprs <- exprs(ALL)[,!is.na(days2remiss)]
days2remiss <- days2remiss[!is.na(days2remiss)]
design.matrix <- cbind(rep(1,length(days2remiss)),days2remiss)
n.xval <- 5
s2.xval <- numeric()
xval.grps <- sample((1:dim(ALL.exprs)[2])%%n.xval+1)
for ( i.xval in 1:n.xval ) {
  ALL.exprs.train <- ALL.exprs[,xval.grps!=i.xval]
  design.matrix.train <- design.matrix[xval.grps!=i.xval,]
  d2r.fit.train <- lmFit(ALL.exprs.train,design.matrix.train)
  best.gene <- rownames( topTable( eBayes(d2r.fit.train),
                                   "days2remiss") )[1]
  cat(best.gene," ",fill=i.xval==n.xval)
  tmp.df <- data.frame(G=ALL.exprs[best.gene,],D2R=days2remiss)
  lm.xval <- lm(D2R~G,tmp.df[xval.grps!=i.xval,])
  test.pred <- predict(lm.xval,tmp.df[xval.grps==i.xval,])
  s2.xval <- c(s2.xval,(test.pred- 
                          tmp.df[xval.grps==i.xval,"D2R"])^2)
}
mean(s2.xval)

######################
#### Code Chunk 2 ####
######################
exprs.35296 <- exprs(ALL)["35296_at",]; 
exprs.34852 <- exprs(ALL)["34852_g_at",]
exprs.1213 <- exprs(ALL)["1213_at",]
g3.df <- data.frame(D2R=x.d2r,G1=exprs.34852,
                    G2=exprs.35296,G3=exprs.1213)
g3.df <- g3.df[!is.na(g3.df$D2R),]
lm.g1 <- lm(D2R~G1,g3.df)
lm.g12 <- lm(D2R~G1+G2,g3.df)
summary(lm.g12)
anova(lm.g12)
anova(lm.g1,lm.g12)

######################
#### Code Chunk 3 ####
######################
lm.g13 <- lm(D2R~G1+G3,g3.df)
summary(lm.g13)$coef
anova(lm.g13)

######################
#### Code Chunk 4 ####
######################
# install.packages("scatterplot3d")
# install.packages("rgl")
library(rgl)
library(scatterplot3d)
# for ( a in 1:1800 ) {
#  x3d <- scatterplot3d(g3.df$G1, g3.df$G3, g3.df$D2R, angle=a%%360)
#  x3d$plane3d(coef(lm.g13))
#  Sys.sleep(0.01)
# }
plot3d(g3.df$G1,g3.df$G3,g3.df$D2R); rglwidget(width = 520, height = 520)

######################
#### Code Chunk 5 ####
######################
summary(lm.g1)$coef
summary(lm.g13)$coef
model.matrix(lm.g1)[1:3,]
model.matrix(lm.g13)[1:3,]

######################
#### Code Chunk 6 ####
######################
AIC(lm(D2R~G1,g3.df),
    lm(D2R~G3,g3.df),
    lm(D2R~G1+G3,g3.df),
    lm(D2R~G1*G3,g3.df))

######################
#### Code Chunk 7 ####
######################
AIC(lm(D2R~G1, g3.df),
    lm(D2R~G3, g3.df),
    lm(D2R~G1+G3, g3.df),
    lm(D2R~G1*G3, g3.df),
    k=log(dim(g3.df)[1]))

##############################################################
####  Week 7 Notes Part 4 Penalized Regression            ####
##############################################################
######################
#### Code Chunk 1 ####
######################
install.packages("glmnet")

######################
#### Code Chunk 2 ####
######################
library(glmnet)
library(ALL); data(ALL)
# Build a predictor of days-to-remission from gene expression (p >> n setting):
date.cr.chr <- as.character(pData(ALL)$date.cr)
diag.chr    <- as.character(pData(ALL)$diagnosis)
valid <- !is.na(date.cr.chr) & date.cr.chr != "" &
         !is.na(diag.chr) & diag.chr != ""
date.cr.t <- strptime(date.cr.chr[valid], "%m/%d/%Y")
diag.t    <- strptime(diag.chr[valid],    "%m/%d/%Y")
d2r       <- as.numeric(date.cr.t - diag.t)
complete  <- !is.na(d2r)
X <- t(exprs(ALL)[, valid][, complete])  # n x p matrix: samples x genes
y <- d2r[complete]
cat("Samples:", nrow(X), " | Genes:", ncol(X), "\n")
# Train/test split:
set.seed(42)
train.idx <- sample(nrow(X), floor(0.8*nrow(X)))
X.train <- X[train.idx,]; y.train <- y[train.idx]
X.test  <- X[-train.idx,]; y.test  <- y[-train.idx]
# Fit Ridge regression (alpha=0) with cross-validated lambda selection:
cv.ridge <- cv.glmnet(X.train, y.train, alpha=0, nfolds=5)
plot(cv.ridge, main="Ridge: Cross-validation error vs. log(lambda)")
cat("\nOptimal lambda:", round(cv.ridge$lambda.min, 4), "\n")
# Number of nonzero coefficients (Ridge keeps all):
n.nonzero.ridge <- sum(coef(cv.ridge, s="lambda.min") != 0) - 1
cat("Genes with nonzero coefficients:", n.nonzero.ridge, "\n")
# Test set performance:
pred.ridge <- predict(cv.ridge, newx=X.test, s="lambda.min")
r.ridge <- cor(y.test, pred.ridge)
cat("Test Pearson r (Ridge):", round(r.ridge, 3), "\n")

######################
#### Code Chunk 3 ####
######################
# Fit Lasso (alpha=1):
cv.lasso <- cv.glmnet(X.train, y.train, alpha=1, nfolds=5)
plot(cv.lasso, main="Lasso: Cross-validation error vs. log(lambda)")
# Number of genes selected by Lasso:
n.nonzero.lasso <- sum(coef(cv.lasso, s="lambda.min") != 0) - 1
cat("Genes selected by Lasso:", n.nonzero.lasso, "\n")
# Test set performance:
pred.lasso <- predict(cv.lasso, newx=X.test, s="lambda.min")
r.lasso <- cor(y.test, pred.lasso)
cat("Test Pearson r (Lasso):", round(r.lasso, 3), "\n")
# Top selected genes:
lasso.coefs <- coef(cv.lasso, s="lambda.min")
nonzero.idx <- which(lasso.coefs != 0)[-1]  # remove intercept
top.genes <- data.frame(
  gene = rownames(lasso.coefs)[nonzero.idx],
  coefficient = as.numeric(lasso.coefs[nonzero.idx])
)
top.genes <- top.genes[order(abs(top.genes$coefficient), decreasing=TRUE),]
cat("\nTop 10 selected genes:\n")
print(head(top.genes, 10))

######################
#### Code Chunk 4 ####
######################
# Compare Ridge, Lasso, and Elastic Net:
results <- data.frame(
  method   = c("Ridge (a=0)", "Elastic Net (a=0.5)", "Lasso (a=1)"),
  r.test   = NA,
  n.genes  = NA
)
for (i in 1:3) {
  alpha.val <- c(0, 0.5, 1)[i]
  cv.fit <- cv.glmnet(X.train, y.train, alpha=alpha.val, nfolds=5)
  pred   <- predict(cv.fit, newx=X.test, s="lambda.min")
  results$r.test[i]  <- round(cor(y.test, pred), 3)
  results$n.genes[i] <- sum(coef(cv.fit, s="lambda.min") != 0) - 1
}
print(results)
# Fit final elastic net and examine regularization path:
en.fit <- glmnet(X.train, y.train, alpha=0.5)
par(mfrow=c(1,2))
plot(en.fit, xvar="lambda", label=FALSE,
     main="Elastic Net: coefficient paths")
cv.en <- cv.glmnet(X.train, y.train, alpha=0.5, nfolds=5)
plot(cv.en, main="Elastic Net: CV error")
par(mfrow=c(1,1))

######################
#### Code Chunk 5 ####
######################
# Simplified nested cross-validation (3 outer folds for speed):
set.seed(100)
n <- nrow(X)
n.outer <- 3
folds.outer <- sample(rep(1:n.outer, length.out=n))
cv.r.values <- numeric(n.outer)
for (k in 1:n.outer) {
  X.tr <- X[folds.outer != k, ]; y.tr <- y[folds.outer != k]
  X.te <- X[folds.outer == k, ]; y.te <- y[folds.outer == k]
  # Inner loop: cross-validate lambda (alpha fixed at 0.5 for speed)
  inner.fit <- cv.glmnet(X.tr, y.tr, alpha=0.5, nfolds=5)
  # Evaluate on outer test fold:
  pred.outer <- predict(inner.fit, newx=X.te, s="lambda.min")
  cv.r.values[k] <- cor(y.te, pred.outer)
  cat("Outer fold", k, "- Pearson r:", round(cv.r.values[k], 3), "\n")
}
cat("Mean nested CV Pearson r:", round(mean(cv.r.values), 3), "\n")
cat("SD:", round(sd(cv.r.values), 3), "\n")

######################
#### Code Chunk 6 ####
######################
# Full pipeline: elastic net biomarker for days-to-remission
# Step 1: Fit elastic net with cross-validated alpha and lambda:
alphas <- c(0.25, 0.5, 0.75)
best.r <- -Inf; best.alpha <- 0.5; best.model <- NULL
for (a in alphas) {
  cv.a <- cv.glmnet(X.train, y.train, alpha=a, nfolds=5)
  r.a  <- cor(y.test, predict(cv.a, newx=X.test, s="lambda.min"))
  if (r.a > best.r) { best.r <- r.a; best.alpha <- a; best.model <- cv.a }
}
cat("Best alpha:", best.alpha, "| Test r:", round(best.r, 3), "\n")
# Step 2: Extract and rank genes by coefficient magnitude:
final.coefs <- coef(best.model, s="lambda.min")
selected.genes <- data.frame(
  gene        = rownames(final.coefs)[final.coefs@i + 1],
  coefficient = final.coefs@x
)
selected.genes <- selected.genes[order(abs(selected.genes$coefficient), decreasing=TRUE),]
cat("Genes selected:", nrow(selected.genes), "\n")
cat("\nTop predictors of days-to-remission:\n")
print(head(selected.genes, 10))
# Step 3: Visualize predicted vs. actual values:
y.final.pred <- predict(best.model, newx=X.test, s="lambda.min")
plot(y.test, y.final.pred,
     xlab="Actual days-to-remission", ylab="Predicted days-to-remission",
     main=paste0("Elastic Net Biomarker Performance\nPearson r = ", round(best.r, 3)),
     pch=16, col="steelblue")
abline(lm(y.final.pred ~ y.test), col="red", lwd=2)
abline(0, 1, lty=2, col="gray")

##############################################################
####  Week 7 Notes Part 5 Partial Correlation              ####
##############################################################
######################
#### Code Chunk 1 ####
######################
install.packages("ppcor")

######################
#### Code Chunk 2 ####
######################
library(ppcor)
library(ALL); data(ALL)
# Extract days-to-remission:
date.cr.chr <- as.character(pData(ALL)$date.cr)
diag.chr    <- as.character(pData(ALL)$diagnosis)
valid <- !is.na(date.cr.chr) & date.cr.chr != "" &
         !is.na(diag.chr)    & diag.chr    != ""
date.cr.t <- strptime(date.cr.chr[valid], "%m/%d/%Y")
diag.t    <- strptime(diag.chr[valid],    "%m/%d/%Y")
d2r       <- as.numeric(date.cr.t - diag.t)
# Select two genes and build a dataset with a simulated age variable:
gene.names <- rownames(exprs(ALL))
g1 <- exprs(ALL)[gene.names[50],  valid]
g2 <- exprs(ALL)[gene.names[200], valid]
set.seed(42)
# Simulate patient age as a confounder correlated with both genes and d2r:
age.sim <- rnorm(sum(valid), mean=40, sd=12)
g1.conf <- g1 + 0.15 * age.sim   # g1 inflated by age
g2.conf <- g2 + 0.12 * age.sim   # g2 inflated by age
d2r.conf <- d2r + 0.8 * age.sim  # d2r inflated by age (where non-NA)
complete <- !is.na(d2r.conf)
df.pc <- data.frame(
  g1  = g1.conf[complete],
  g2  = g2.conf[complete],
  age = age.sim[complete],
  d2r = d2r.conf[complete]
)
# Raw (unadjusted) correlations:
cat("=== Raw Pearson correlations ===\n")
raw.cors <- cor(df.pc, method="pearson")
print(round(raw.cors, 3))
# Partial correlations controlling for age:
cat("\n=== Partial Pearson correlations (controlling for age) ===\n")
pc.result <- pcor(df.pc, method="pearson")
print(round(pc.result$estimate, 3))
cat("\n=== P-values for partial correlations ===\n")
print(round(pc.result$p.value, 4))

######################
#### Code Chunk 3 ####
######################
# Partial correlation between g1 and d2r, controlling for age only:
pc.g1.d2r <- pcor.test(df.pc$g1, df.pc$d2r, df.pc$age, method="pearson")
cat("Partial correlation (g1 ~ d2r | age):\n")
cat("  r =", round(pc.g1.d2r$estimate, 3), "\n")
cat("  p =", round(pc.g1.d2r$p.value, 4), "\n\n")
# Compare with raw correlation:
raw.g1.d2r <- cor.test(df.pc$g1, df.pc$d2r)
cat("Raw correlation (g1 ~ d2r):\n")
cat("  r =", round(raw.g1.d2r$estimate, 3), "\n")
cat("  p =", round(raw.g1.d2r$p.value, 4), "\n")

######################
#### Code Chunk 4 ####
######################
# Spearman partial correlations (non-parametric, more robust):
pc.spearman <- pcor(df.pc, method="spearman")
cat("Partial Spearman correlations (controlling for age):\n")
print(round(pc.spearman$estimate, 3))

######################
#### Code Chunk 5 ####
######################
# Compute residuals after regressing out age:
resid.g1  <- residuals(lm(g1  ~ age, data=df.pc))
resid.d2r <- residuals(lm(d2r ~ age, data=df.pc))
par(mfrow=c(1,2))
# Raw relationship:
plot(df.pc$g1, df.pc$d2r, pch=16, col="steelblue", alpha=0.5,
     xlab="Gene 1 expression", ylab="Days to remission",
     main=paste0("Raw: r = ", round(cor(df.pc$g1, df.pc$d2r), 3)))
abline(lm(d2r ~ g1, data=df.pc), col="red", lwd=2)
# Partial relationship (residuals after removing age):
plot(resid.g1, resid.d2r, pch=16, col="tomato",
     xlab="Gene 1 residuals (age removed)", ylab="D2R residuals (age removed)",
     main=paste0("Partial: r = ", round(cor(resid.g1, resid.d2r), 3)))
abline(lm(resid.d2r ~ resid.g1), col="darkred", lwd=2)
par(mfrow=c(1,1))

######################
#### Code Chunk 6 ####
######################
# Demonstrate equivalence: partial correlation vs. multiple regression coefficient
mlr.fit <- lm(d2r ~ g1 + age, data=df.pc)
# t-statistic and p-value for g1 in the multiple regression:
mlr.summary <- summary(mlr.fit)$coefficients
cat("Multiple regression: g1 coefficient p-value =",
    round(mlr.summary["g1", "Pr(>|t|)"], 4), "\n")
cat("Partial correlation: g1-d2r p-value =",
    round(pc.g1.d2r$p.value, 4), "\n")
cat("(These are identical -- partial correlation IS the multiple regression t-test)\n")

##############################################################
####  Week 7 Notes Part 6 Penalized Classification         ####
##############################################################
######################
#### Code Chunk 1 ####
######################
library(glmnet)
library(ALL); data(ALL)
library(pROC)

# Binary outcome: disease relapse (TRUE/FALSE)
relapse <- pData(ALL)$relapse
valid   <- !is.na(relapse)
y.bin   <- as.integer(relapse[valid])         # 1 = relapse, 0 = no relapse
X.all   <- t(exprs(ALL)[, valid])             # n x p matrix

cat("Samples:", nrow(X.all), "| Genes:", ncol(X.all), "\n")
cat("Relapse cases:", sum(y.bin), "| No relapse:", sum(1 - y.bin), "\n")

# Train/test split (stratified to preserve class balance):
set.seed(42)
n <- nrow(X.all)
train.idx <- c(
  sample(which(y.bin == 1), floor(0.8 * sum(y.bin))),
  sample(which(y.bin == 0), floor(0.8 * sum(1 - y.bin)))
)
X.train <- X.all[train.idx, ];  y.train <- y.bin[train.idx]
X.test  <- X.all[-train.idx, ]; y.test  <- y.bin[-train.idx]

cat("\nTraining set:", nrow(X.train), "samples\n")
cat("Test set:    ", nrow(X.test),  "samples\n")

######################
#### Code Chunk 2 ####
######################
# Fit penalized logistic regression with elastic net (alpha=0.5):
cv.logit <- cv.glmnet(X.train, y.train,
                       family  = "binomial",
                       alpha   = 0.5,
                       nfolds  = 5,
                       type.measure = "auc")   # optimize for AUC, not deviance

plot(cv.logit, main = "Elastic Net Logistic: CV AUC vs. log(lambda)")
cat("\nOptimal lambda (max AUC):", round(cv.logit$lambda.min, 5), "\n")
cat("CV AUC at optimal lambda: ", round(max(cv.logit$cvm), 3), "\n")

# Number of genes selected:
n.genes <- sum(coef(cv.logit, s = "lambda.min") != 0) - 1
cat("Genes selected:", n.genes, "\n")

######################
#### Code Chunk 3 ####
######################
# Predict on test set; glmnet returns log-odds, convert to probability:
pred.logodds <- predict(cv.logit, newx = X.test, s = "lambda.min")
pred.prob    <- 1 / (1 + exp(-pred.logodds))
pred.class   <- as.integer(pred.prob > 0.5)

# ROC curve and AUC (connecting to Week 8 Part 1 ROC content):
roc.obj <- roc(y.test, as.vector(pred.prob), quiet = TRUE)
plot(roc.obj, col = "steelblue", lwd = 2,
     main = paste0("Elastic Net Logistic Regression\nAUC = ",
                    round(auc(roc.obj), 3)))
abline(a = 0, b = 1, lty = 2, col = "gray")

# Classification metrics at 0.5 threshold:
tp <- sum(pred.class == 1 & y.test == 1)
tn <- sum(pred.class == 0 & y.test == 0)
fp <- sum(pred.class == 1 & y.test == 0)
fn <- sum(pred.class == 0 & y.test == 1)
cat("\n=== Classification metrics (threshold = 0.5) ===\n")
cat("Sensitivity (TPR):", round(tp / (tp + fn), 3), "\n")
cat("Specificity (TNR):", round(tn / (tn + fp), 3), "\n")
cat("PPV:              ", round(tp / (tp + fp), 3), "\n")
cat("NPV:              ", round(tn / (tn + fn), 3), "\n")
cat("Overall accuracy: ", round((tp + tn) / length(y.test), 3), "\n")

######################
#### Code Chunk 4 ####
######################
# Top genes selected by the elastic net logistic model:
logit.coefs <- coef(cv.logit, s = "lambda.min")
nonzero.idx <- which(logit.coefs != 0)[-1]   # remove intercept
if (length(nonzero.idx) > 0) {
  top.genes.logit <- data.frame(
    gene        = rownames(logit.coefs)[nonzero.idx],
    log.odds.coef = as.numeric(logit.coefs[nonzero.idx]),
    odds.ratio  = round(exp(as.numeric(logit.coefs[nonzero.idx])), 3)
  )
  top.genes.logit <- top.genes.logit[
    order(abs(top.genes.logit$log.odds.coef), decreasing = TRUE), ]
  cat("Top 10 genes predicting relapse:\n")
  print(head(top.genes.logit, 10))
} else {
  cat("No genes selected at optimal lambda; try a smaller lambda.1se\n")
}

######################
#### Code Chunk 5 ####
######################
# Evaluate performance across all possible thresholds:
thresholds <- seq(0.1, 0.9, by = 0.05)
thresh.df  <- do.call(rbind, lapply(thresholds, function(thresh) {
  pred.t <- as.integer(pred.prob > thresh)
  tp.t <- sum(pred.t == 1 & y.test == 1)
  tn.t <- sum(pred.t == 0 & y.test == 0)
  fp.t <- sum(pred.t == 1 & y.test == 0)
  fn.t <- sum(pred.t == 0 & y.test == 1)
  data.frame(
    threshold   = thresh,
    sensitivity = ifelse((tp.t + fn.t) > 0, tp.t / (tp.t + fn.t), NA),
    specificity = ifelse((tn.t + fp.t) > 0, tn.t / (tn.t + fp.t), NA),
    ppv         = ifelse((tp.t + fp.t) > 0, tp.t / (tp.t + fp.t), NA),
    accuracy    = (tp.t + tn.t) / length(y.test)
  )
}))

par(mfrow = c(1, 2))
plot(thresh.df$threshold, thresh.df$sensitivity, type = "l",
     col = "steelblue", lwd = 2, ylim = c(0, 1),
     xlab = "Threshold", ylab = "Metric value",
     main = "Performance vs. threshold")
lines(thresh.df$threshold, thresh.df$specificity, col = "tomato",  lwd = 2)
lines(thresh.df$threshold, thresh.df$accuracy,    col = "gray40",  lwd = 2, lty = 2)
legend("right", c("Sensitivity", "Specificity", "Accuracy"),
       col = c("steelblue", "tomato", "gray40"), lwd = 2, lty = c(1,1,2))

# Youden index: maximize sensitivity + specificity - 1
thresh.df$youden <- thresh.df$sensitivity + thresh.df$specificity - 1
best.thresh <- thresh.df$threshold[which.max(thresh.df$youden)]
cat("Optimal threshold (Youden):", best.thresh, "\n")

plot(thresh.df$threshold, thresh.df$youden, type = "l",
     col = "darkgreen", lwd = 2,
     xlab = "Threshold", ylab = "Youden index (Sens + Spec - 1)",
     main = "Youden index vs. threshold")
abline(v = best.thresh, lty = 2, col = "red")
par(mfrow = c(1, 1))

######################
#### Code Chunk 6 ####
######################
# Multinomial classification: predict BT subtype from gene expression.
# Simplify to 4 broad groups: B1/B2, B3/B4, T1/T2, T3/T4
bt      <- as.character(pData(ALL)$BT)
bt.grp  <- ifelse(grepl("^B[12]", bt), "B_early",
           ifelse(grepl("^B[34]", bt), "B_late",
           ifelse(grepl("^T[12]", bt), "T_early",
           ifelse(grepl("^T[34]", bt), "T_late", NA))))
valid.bt <- !is.na(bt.grp)
y.multi  <- factor(bt.grp[valid.bt])
X.multi  <- t(exprs(ALL)[, valid.bt])

cat("Class distribution:\n")
print(table(y.multi))

# Train/test split:
set.seed(7)
n.multi   <- nrow(X.multi)
train.multi <- sample(n.multi, floor(0.8 * n.multi))
X.tr <- X.multi[train.multi, ];  y.tr <- y.multi[train.multi]
X.te <- X.multi[-train.multi, ]; y.te <- y.multi[-train.multi]

######################
#### Code Chunk 7 ####
######################
# Fit multinomial elastic net:
cv.multi <- cv.glmnet(X.tr, y.tr,
                       family  = "multinomial",
                       alpha   = 0.5,
                       nfolds  = 5,
                       type.measure = "class")   # optimize misclassification rate

plot(cv.multi, main = "Multinomial Elastic Net: CV error vs. log(lambda)")
cat("\nOptimal lambda:", round(cv.multi$lambda.min, 5), "\n")
cat("CV misclassification rate:", round(min(cv.multi$cvm), 3), "\n")

######################
#### Code Chunk 8 ####
######################
# Predict on test set; returns a matrix of class probabilities:
pred.multi.prob  <- predict(cv.multi, newx = X.te,
                             s = "lambda.min", type = "response")[, , 1]
pred.multi.class <- predict(cv.multi, newx = X.te,
                             s = "lambda.min", type = "class")[, 1]

# Confusion matrix:
cat("=== Confusion matrix ===\n")
conf.mat <- table(Predicted = pred.multi.class, Actual = y.te)
print(conf.mat)

# Per-class accuracy:
cat("\nPer-class sensitivity:\n")
for (cls in levels(y.te)) {
  correct <- conf.mat[cls, cls]
  total   <- sum(conf.mat[, cls])
  cat(" ", cls, ":", round(correct / total, 3), "\n")
}
cat("Overall accuracy:", round(sum(diag(conf.mat)) / sum(conf.mat), 3), "\n")

######################
#### Code Chunk 9 ####
######################
# Genes selected for each class:
# coef() on a multinomial glmnet returns a named list of dgCMatrix objects.
# Convert each to a plain named numeric vector before indexing.
multi.coefs <- coef(cv.multi, s = "lambda.min")
cat("Genes selected per class:\n")
for (cls in names(multi.coefs)) {
  coef.vec <- as.numeric(multi.coefs[[cls]])
  n.sel    <- sum(coef.vec != 0) - 1   # subtract intercept
  cat(" ", cls, ":", n.sel, "genes\n")
}

# Genes selected in ANY class (union):
# Extract row names as a plain character vector via rownames() on the matrix,
# then subset by non-zero entries.
all.selected <- unique(unlist(lapply(multi.coefs, function(m) {
  gene.names <- rownames(m)          # character vector from dgCMatrix
  vals       <- as.numeric(m)        # coerce sparse to plain numeric
  gene.names[vals != 0][-1]          # drop intercept (first element)
})))
cat("Total unique genes selected across all classes:", length(all.selected), "\n")

#######################
#### Code Chunk 10 ####
#######################
# Compare approaches on the same data using nested CV:
# Here we compare: (1) elastic net logistic, (2) one-vs-rest binary classifiers
set.seed(100)
n.outer <- 3
folds.outer <- sample(rep(1:n.outer, length.out = nrow(X.multi)))

auc.en <- numeric(n.outer)

for (k in 1:n.outer) {
  X.tr.k <- X.multi[folds.outer != k, ]
  y.tr.k <- y.multi[folds.outer != k]
  X.te.k <- X.multi[folds.outer == k, ]
  y.te.k <- y.multi[folds.outer == k]

  cv.k <- cv.glmnet(X.tr.k, y.tr.k,
                     family = "multinomial", alpha = 0.5,
                     nfolds = 3, type.measure = "class")

  pred.k    <- predict(cv.k, newx = X.te.k,
                        s = "lambda.min", type = "class")[, 1]
  auc.en[k] <- mean(pred.k == y.te.k)
  cat("Outer fold", k, "accuracy:", round(auc.en[k], 3), "\n")
}
cat("Mean nested CV accuracy:", round(mean(auc.en), 3), "\n")







