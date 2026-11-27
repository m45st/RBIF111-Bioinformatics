

#####################
#### Week 4 code ####
#####################

#################################################
####  Week 4 Notes Part 1 Error of the Mean ####
#################################################
######################
#### Code Chunk 1 ####
######################
smpl.sizes <- c(1,2,4,8,16,32,64,128) # sample sizes
r.mu <- numeric()
r.sem <- numeric()
n.sim <- 1000

for ( i.smpl in smpl.sizes ) {
  r.mat <- matrix(rnorm(i.smpl*n.sim),
                  nrow=n.sim,ncol=i.smpl)
  mu.tmp <- apply(r.mat,1,mean)
  r.mu <- c(r.mu,mean(mu.tmp))
  r.sem <- c(r.sem,sd(mu.tmp))
}
plot(c(min(smpl.sizes),max(smpl.sizes)),
     c(min(c(r.mu,r.sem)),
       max(c(r.mu,r.sem))),
     type="n",ylab="Mean and SEM",
     xlab="n",sub=paste(n.sim,"sims"))

points(smpl.sizes,r.mu,type="l",lty=2)
points(smpl.sizes,r.sem,col="blue")
points(smpl.sizes,1/sqrt(smpl.sizes),
       type="l",col="blue")

##################################
####  Week 4 Notes Part 2 CLT ####
##################################
######################
#### Code Chunk 1 ####
######################
smpl.sizes <- 2^(0:8)              # different sample sizes n we want to try
n.sim <- 1000                      # we want to draw n.sim samples for each sample size n
old.par <- par(mfrow=c(3,3),ps=20) # draw 9 plots in 3x3 lattice
for ( i.smpl in smpl.sizes ) {     # for each sample size
  # if we drew n.sim examples of Bernoulli samples of size i.smpl
  # and every time summed up i.smpl values in each sample, the
  # resulting n.sim sums (that represent numbers of heads observed
  # after i.smpl coin tosses) would be distributed as binomial, 
  # so instead of resampling we just use that directly: 
  x.tmp <- rbinom(n.sim,i.smpl,0.5) # distribution of n.sim sums
  # plot the distribution (histogram) of n.sim sums S
  plot(hist(x.tmp,plot=F),
       main=paste("n =",i.smpl),
       xlab="Sum(Xn)",ylab="N(sum)")
}
par(old.par)

###################################################
####  Week 4 Notes Part 3 Confidence Intervals ####
###################################################
######################
#### Code Chunk 1 ####
######################
(x <- rnorm(5))               # generate a sample of size 5 from the normal
# fit linear model and get conf. int. of the intercept (sample mean)
confint(lm(x~1))
summary(lm(x~1))$coefficients # what are the coefficients of the fit?
mean(x)                       # just to confirm that intercept of X~1 is indeed the mean:
sd(x)

##################################################
####  Week 4 Notes Part 4 Time Series          ####
##################################################
######################
#### Code Chunk 1 ####
######################
install.packages(c("forecast", "tseries", "zoo"))

######################
#### Code Chunk 2 ####
######################
library(forecast)
library(tseries)

# Simulate a biomedical time series: daily fasting glucose readings
# with a downward trend (patient responding to intervention),
# weekly seasonality (weekend effect on diet), and autocorrelated noise.
set.seed(42)
n.days   <- 180
trend    <- seq(140, 110, length.out = n.days)          # improving glucose
seasonal <- 8 * sin(2 * pi * (1:n.days) / 7)           # weekly cycle
# Autocorrelated noise: AR(1) with phi=0.6
noise    <- numeric(n.days)
noise[1] <- rnorm(1, sd = 5)
for (t in 2:n.days) noise[t] <- 0.6 * noise[t-1] + rnorm(1, sd = 5)

glucose <- ts(trend + seasonal + noise, frequency = 7)  # weekly frequency

par(mfrow = c(2, 1))
plot(glucose, xlab = "Weeks", ylab = "Fasting glucose (mg/dL)",
     main = "Simulated daily fasting glucose: 180 days",
     col = "steelblue", lwd = 1.2)
abline(h = 126, lty = 2, col = "red")    # diabetic threshold
legend("topright", "Diabetic threshold (126 mg/dL)",
       lty = 2, col = "red", bty = "n")

# Test for stationarity: Augmented Dickey-Fuller test
# H0: series has a unit root (non-stationary)
adf.result <- adf.test(as.numeric(glucose))
cat("ADF test p-value:", round(adf.result$p.value, 4),
    "-- series is", ifelse(adf.result$p.value < 0.05, "stationary", "non-stationary"), "\n")

# First difference to remove trend:
glucose.diff <- diff(glucose)
plot(glucose.diff, xlab = "Weeks", ylab = "Day-to-day change (mg/dL)",
     main = "First-differenced series (trend removed)",
     col = "tomato", lwd = 1.2)
abline(h = 0, lty = 2, col = "gray")
par(mfrow = c(1, 1))

######################
#### Code Chunk 3 ####
######################
# STL decomposition: Seasonal-Trend decomposition using Loess
stl.fit <- stl(glucose, s.window = "periodic")
plot(stl.fit,
     main = "STL Decomposition: glucose trend, weekly seasonality, remainder")

######################
#### Code Chunk 4 ####
######################
# Examine the extracted components:
components   <- stl.fit$time.series
trend.comp   <- components[, "trend"]
seasonal.comp <- components[, "seasonal"]
remainder.comp <- components[, "remainder"]

cat("=== Decomposition summary ===\n")
cat("Trend range:     ", round(range(trend.comp), 1), "mg/dL\n")
cat("Seasonal range:  ", round(range(seasonal.comp), 1), "mg/dL\n")
cat("Remainder SD:    ", round(sd(remainder.comp), 2), "mg/dL\n")
cat("Variance explained by trend + seasonal:",
    round(100 * (1 - var(remainder.comp)/var(glucose)), 1), "%\n")

######################
#### Code Chunk 5 ####
######################
# ACF and PACF of the remainder after STL decomposition:
# (trend and seasonality already removed, so we focus on autocorrelation structure)
par(mfrow = c(1, 2))
acf(remainder.comp,  lag.max = 20, main = "ACF: STL remainder")
pacf(remainder.comp, lag.max = 20, main = "PACF: STL remainder")
par(mfrow = c(1, 1))

######################
#### Code Chunk 6 ####
######################
# The PACF cutting off after lag 1 and ACF decaying suggests AR(1).
# We can confirm this with auto.arima(), which selects order by AIC:
arima.fit <- auto.arima(remainder.comp,
                         d = 0,          # already stationary after STL
                         stepwise = FALSE,
                         approximation = FALSE)
summary(arima.fit)
cat("\nSelected model: ARIMA(", arima.fit$arma[1], ",",
    arima.fit$arma[6], ",", arima.fit$arma[2], ")\n")

######################
#### Code Chunk 7 ####
######################
# Fit SARIMA to the full glucose series:
sarima.fit <- auto.arima(glucose,
                          stepwise    = FALSE,
                          approximation = FALSE,
                          seasonal    = TRUE)
summary(sarima.fit)

######################
#### Code Chunk 8 ####
######################
# Residual diagnostics: well-fitted ARIMA residuals should be white noise
checkresiduals(sarima.fit)

######################
#### Code Chunk 9 ####
######################
# Forecast 28 days (4 weeks) ahead:
glucose.fc <- forecast(sarima.fit, h = 28, level = c(80, 95))
plot(glucose.fc,
     xlab = "Weeks", ylab = "Fasting glucose (mg/dL)",
     main = "28-day glucose forecast with 80% and 95% prediction intervals",
     col = "steelblue", fcol = "tomato", shadecols = c("pink", "lightyellow"))
abline(h = 126, lty = 2, col = "red")
legend("topright",
       c("Observed", "Forecast", "80% PI", "95% PI", "Diabetic threshold"),
       col    = c("steelblue", "tomato", "pink", "lightyellow", "red"),
       lty    = c(1, 1, NA, NA, 2),
       pch    = c(NA, NA, 15, 15, NA),
       pt.cex = 2, bty = "n")

cat("\n28-day forecast summary:\n")
print(round(data.frame(
  point    = as.numeric(glucose.fc$mean),
  lower.80 = as.numeric(glucose.fc$lower[, "80%"]),
  upper.80 = as.numeric(glucose.fc$upper[, "80%"])
)[c(1, 7, 14, 21, 28), ], 1))

#######################
#### Code Chunk 10 ####
#######################
# Simulate ITS: patient starts a new medication at day 60.
# The medication produces an immediate drop in glucose and a steeper decline.
set.seed(7)
n.its     <- 120
t.star    <- 60      # intervention at day 60
t.seq     <- 1:n.its
D.t       <- as.integer(t.seq > t.star)
trend.its <- 150 - 0.3 * t.seq - 15 * D.t - 0.5 * (t.seq - t.star) * D.t
noise.its <- numeric(n.its)
noise.its[1] <- rnorm(1, sd = 4)
for (t in 2:n.its) noise.its[t] <- 0.5 * noise.its[t-1] + rnorm(1, sd = 4)
glucose.its <- ts(trend.its + noise.its, frequency = 7)

# Fit ITS model using arimax (ARIMA with external regressors):
xreg.its <- cbind(
  time       = t.seq,
  D          = D.t,
  time.after = (t.seq - t.star) * D.t
)
its.fit <- auto.arima(glucose.its, xreg = xreg.its,
                       stepwise = FALSE, approximation = FALSE)
summary(its.fit)

# Visualize with intervention marker:
plot(glucose.its, xlab = "Days", ylab = "Glucose (mg/dL)",
     main = "Interrupted Time Series: medication started at day 60",
     col = "steelblue", lwd = 1.2)
abline(v = t.star / 7, lty = 2, col = "darkgreen", lwd = 2)
legend("topright", "Medication start", lty = 2, col = "darkgreen", bty = "n")

# Extract and interpret ITS coefficients:
its.coefs <- coef(its.fit)
cat("\n=== ITS model coefficients ===\n")
if ("time" %in% names(its.coefs))
  cat("Pre-intervention slope (per day):   ", round(its.coefs["time"], 3), "\n")
if ("D" %in% names(its.coefs))
  cat("Immediate level change at day 60:   ", round(its.coefs["D"], 2), "mg/dL\n")
if ("time.after" %in% names(its.coefs))
  cat("Additional slope change post-day 60:", round(its.coefs["time.after"], 3), "per day\n")

#######################
#### Code Chunk 11 ####
#######################
# Simulate two correlated series: glucose and a lagged insulin response.
# Insulin rises ~2 hours (2 time units) after glucose rises.
set.seed(99)
n.cc      <- 100
glucose.cc <- arima.sim(list(ar = 0.7), n = n.cc, sd = 5) + 100
insulin.cc <- stats::lag(glucose.cc, -2) * 0.4 + arima.sim(list(ar = 0.5),
              n = n.cc, sd = 2) + 20
# Align lengths:
both.series <- ts(cbind(
  glucose = as.numeric(glucose.cc[3:n.cc]),
  insulin = as.numeric(insulin.cc[1:(n.cc-2)])
))

par(mfrow = c(2, 1))
plot(both.series, main = "Glucose and insulin time series",
     col = c("steelblue", "tomato"))
ccf(both.series[, "glucose"], both.series[, "insulin"],
    lag.max = 10, main = "Cross-correlation: glucose leads insulin",
    col = "darkgreen", lwd = 2)
abline(v = 0, lty = 2, col = "gray")
par(mfrow = c(1, 1))

#######################
#### Code Chunk 12 ####
#######################
# Simulate a circadian clock gene expression series: sampled every 2 hours
# over 6 days, giving 72 time points and 3 full weeks worth of cycles.
set.seed(21)
n.pts       <- 72
hours       <- seq(0, by = 2, length.out = n.pts)
period      <- 24                                    # circadian period, hours
clock.trend <- seq(0, 0.4, length.out = n.pts)        # slow drift over the week
clock.osc   <- 1.2 * sin(2 * pi * hours / period)     # 24-hour oscillation
clock.noise <- numeric(n.pts)
clock.noise[1] <- rnorm(1, sd = 0.15)
for (t in 2:n.pts) clock.noise[t] <- 0.4 * clock.noise[t-1] + rnorm(1, sd = 0.15)

clock.gene <- ts(clock.trend + clock.osc + clock.noise, frequency = 12) # 12 samples per 24h

plot(clock.gene, xlab = "Days", ylab = "Expression (log2 intensity)",
     main = "Simulated circadian clock gene: sampled every 2 hours over 6 days",
     col = "steelblue", lwd = 1.2)

#######################
#### Code Chunk 13 ####
#######################
# STL decomposition recovers the 24-hour cycle as the seasonal component:
clock.stl <- stl(clock.gene, s.window = "periodic")
plot(clock.stl,
     main = "STL decomposition: circadian trend, 24-hour oscillation, remainder")

# The ACF shows a clear peak recurring near lag 12 (24 hours):
acf(clock.gene, lag.max = 36,
    main = "ACF of circadian gene expression")

# auto.arima() selects a seasonal model that captures the same structure:
clock.arima <- auto.arima(clock.gene, stepwise = FALSE,
                           approximation = FALSE, seasonal = TRUE)
summary(clock.arima)

#######################
#### Code Chunk 14 ####
#######################
library(ALL)
library(splines)
data(ALL)

# Anchor baseline expression magnitudes to real leukemia probe sets, so the
# simulated genes sit on a realistic scale for microarray intensity data.
anchor.probes <- c("40419_at", "1000_at", "34852_g_at", "1584_at")
baseline.expr <- rowMeans(exprs(ALL)[anchor.probes, ])
names(baseline.expr) <- c("GeneA.sustained.up", "GeneB.sustained.down",
                           "GeneC.transient", "GeneD.flat")
print(round(baseline.expr, 2))

set.seed(11)
time.pts <- c(0, 2, 6, 12, 24, 48)   # hours post-treatment
n.reps   <- 3
time.vec <- rep(time.pts, each = n.reps)
n.obs    <- length(time.vec)

sim.gene <- function(baseline, pattern.fun, sd.noise = 0.3) {
  baseline + pattern.fun(time.vec) + rnorm(n.obs, sd = sd.noise)
}

expr.up        <- sim.gene(baseline.expr["GeneA.sustained.up"],
                            function(t) 0.03 * t)
expr.down      <- sim.gene(baseline.expr["GeneB.sustained.down"],
                            function(t) -0.025 * t)
expr.transient <- sim.gene(baseline.expr["GeneC.transient"],
                            function(t) 1.5 * exp(-((t - 6)^2) / 40))
expr.flat      <- sim.gene(baseline.expr["GeneD.flat"],
                            function(t) rep(0, length(t)))

expr.df <- data.frame(
  time       = rep(time.vec, 4),
  expression = c(expr.up, expr.down, expr.transient, expr.flat),
  gene       = rep(c("GeneA (sustained up)", "GeneB (sustained down)",
                      "GeneC (transient)", "GeneD (flat)"), each = n.obs)
)

#######################
#### Code Chunk 15 ####
#######################
# Fit a natural cubic spline per gene and test it against an intercept-only
# null model with anova(): a significant result means expression changes
# over the time course.
gene.names <- unique(expr.df$gene)
time.grid  <- seq(0, 48, length.out = 200)

par(mfrow = c(2, 2))
for (g in gene.names) {
  d          <- subset(expr.df, gene == g)
  fit.null   <- lm(expression ~ 1, data = d)
  fit.spline <- lm(expression ~ ns(time, df = 3), data = d)
  test       <- anova(fit.null, fit.spline)

  pred <- predict(fit.spline, newdata = data.frame(time = time.grid))
  plot(d$time, d$expression, pch = 16, col = "steelblue",
       xlab = "Hours post-treatment", ylab = "Expression (log2 intensity)",
       main = paste0(g, "\np = ", signif(test$"Pr(>F)"[2], 3)))
  lines(time.grid, pred, col = "tomato", lwd = 2)
}
par(mfrow = c(1, 1))




