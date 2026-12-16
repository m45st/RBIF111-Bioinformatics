1. Phenotype data in ALL dataset contain “BT” attribute that identifies patients with B- and T-cell disease subtypes. Convert “BT” attribute to a categorical variable with just two levels, “B” and “T” (i.e. ignore the finer-grained subdivision into B1, B2, etc.; R function substring will help to convert “B1” to “B”, for example) – test all genes for significant association with such B/T disease subtype using ANOVA. Plot distribution of p-values and discuss the findings. Draw boxplot for expression levels of the gene most significantly associated with the subtype, stratified by the B/T subtype.



2. Test whether there is significant association between “BT” disease subtype in the two-level categorical form (with just B and T levels) and gender of the subjects using contingency tables (Week 5 material).



3. Using BT attribute in phenotype data in ALL dataset (use the two-level form, B and T) compare mean ages of the patients with B- and T-cell disease using t-test. Then estimate significance of difference between means using permutation approach. Additionally, obtain two confidence intervals on the difference between mean ages of patients with these two types of disease using bootstrap – one using stratified and the other using non-stratified approach. Compare the results and describe your conclusions in writing.



4. For each gene, run a t-test comparing mean expression levels (a) between males and females, and (b) between patients with B- and T-cell disease (using the two-level BT variable from Question 1); then (c) fit the linear model of gene expression against patient age used in Questions 5 and 6, but this time across all genes, and take the ANOVA p-value for the age term. For each of these three sets of p-values, calculate FDR and compare it with the results of Bonferroni correction. Describe your findings in plain English, and discuss whether the three comparisons differ in how many genes survive each correction method, and, if so, what that difference tells you about the underlying biology or about the strength of each association.



5. Compare results of significance of gene expression and patient age relationship as assessed by ANOVA on linear model fit (same as we did before) and by permutation approach. Do not analyze all genes. Use the following three genes for this exercise: 40419_at, 445_at and 33925_at – for high, medium and not significant relationships between age and gene expression. For permutation based significance assessment obtain distributions both of: a) regression coefficient for slope of the fit (as returned by coef) and b) variance explained by it (as returned by anova in “Sum Sq” attribute). Derive resampling-based p-values for both these statistics by comparing their values from original fit with their distributions simulated under the null hypothesis of no association between gene expression level and age (this is the null we implement by permuting ages and/or gene expressions!). Describe results in writing and present them in the form of histograms of simulated distributions. Note: your answer to this question can have the following structure:

list.res <- "Create a list to hold all results for a given gene"
p.val.tbl <- "Create a table to hold the final results"
three.genes <- c("40419_at","445_at","33925_at")
for ( g in three.genes ) { # for each of the genes we were asked to study:
  list.res[[g]] <- list() # initialize list of results for gene g
  x.exprs <- "extract expression levels of gene g"
  x.age <- "obtain age meta data for the ALL dataset"
  lm.ori <- "fit expression levels of g against ages"
  ori.slope <- "save the slope of the fitted line"
  ori.sum.sq <- "Save the the explained sum of squares"
  n.sim <- 1000 # now run 1000 brute force resamplings:
  slope.sim <- numeric()
  sum.sq.sim <- numeric()
  for ( i.sim in 1:n.sim ) {
    # in each resampling:
    x.exprs.sim <- "Take a sampling of the expression levels of gene g."
    lm.sim <- "Fit a linear model of the sampled expression levels as the dependent variable and age as the independent variable."
    # Obtain and save the slope and sum of squares.
  }
  # Save the data generated into the list.res for the gene g.

  # Append the results to a results table for the gene g. The three columns should be:
  # (1) the ANOVA pvalue of the linear fit on the original data,
  # (2) brute force pvalue calculated by comparing the original slope to the distribution of slopes.
  # (3) brute force pvalue obtained by comparing the original sum of squares to the sums of squares obtained through resampling.
}


6. For the same three genes as above derive confidence intervals (CIs) for the same two quantities: 1) for the regression coefficient for slope of the gene expression vs age fit and 2) for the variance explained by it using bootstrap.

Obtain two bootstrapped CIs for each statistics: one based on normal approximation and one percentile-based.

For the slope of the regression compare bootstrap-based CIs with the ones calculated by confint on the linear model fit.

Present results in the form of numerical values of CIs and histograms of bootstrapped distributions of the two statistics under study (Hint: look at $t element of the bootstrap object returned by boot()).

Describe consistency between CIs calculated under the assumption of normality and using percentiles of the empirical distribution of the test statistics (as generated by boot()).

Describe how this agreement between these two values depends on the strength of the relationship between patient age and gene expression level.

Note: your answer to this question can have the following structure:

attr <- # the attributes of the fit we will need to pull out
  # the statistic function for boot(); returns a vector of TWO values we want
  # to bootstrap – yes, we can bootstrap many statistics at once!
  boot.lm.fit <- function ( df.tmp, idx ) { "Function that performs an ANOVA on the linear model"}
# tables of the results, for printing:
ci.res <- NULL
t.res <- NULL # this will hold the data we will later need for plotting
ci.confint <- NULL
# now run the simulation:
for ( g in three.genes ) { # for each gene g we were asked to examine:

  x.df <- "build a data frame with expression levels of g and ages as the two columns"
  ci.tmp <- "calculate the confidence intervals for the linear fit on the orig. data"

  ci.confint <- "save the confidence interval of the slope"

  # now recompute confidence intervals by bootstrap:
  boot.res <- boot(x.df,boot.lm.fit,1000) # run bootstrap with our statistic
  for ( i in 1:2 ) { # for each of the two statistics our function returns:
    ci.tmp <- "calculate two bootstrapped confidence intervals (note 'index=i')"
    # generate a column of the output table that should include:
    # The “center” value of the statistic,
    # The low/high boundaries of CI estimated under assumption of normality,
    # The low/high boundaries of the CI calculated using the ercentile approximation:

    ci.res <- "add the column just created to the output table"

    t.res <- "save ALL 1000 bootstrapped values of the statistics of interest"

  }
}


7.  For this question you will need to download a dataset from GEO that includes a continuous variable annotation (RNA-seq or microarray data are both fine). If the dataset was generated using microarray technology, check the level of normalization across samples with a boxplot at minimum, and normalize the data first if it is not already comparable across samples.

Fit a linear model with the continuous annotation as the dependent variable and each gene’s expression as the independent variable, one gene at a time, and obtain an ANOVA p-value for each fit. Calculate a Bonferroni-corrected p-value and an FDR-corrected p-value for this set of p-values, and add all three (raw, Bonferroni, FDR) as new columns on the downloaded data table. Generate a scatter plot, for each of the three p-value measures, with genes ordered by significance on the x-axis and −log10
(p-value) on the y-axis. Describe your findings, including any changes in gene ranking by significance that result from the different corrections.

For each gene, compare average expression between the treatment and control samples (the same grouping used by the fold-change calculation performed automatically when the dataset was downloaded) using a Mann-Whitney U test. Calculate FDR and Bonferroni-corrected p-values for this set of p-values, and add the expression differences and p-values as new columns on the data table. Then compare your results, both fold change and p-values, to the fold change and p-values that were already returned by the download function itself. Describe your findings in plain English.

To complete part (b): download the dataset following the instructions from Week 1 (the download function performs a differential expression analysis automatically). Split the raw expression columns into treatment and control samples. For each gene, calculate the average expression in each group and divide the treatment average by the control average to obtain an ad-hoc fold change. Run a Mann-Whitney U test on each gene comparing treatment to control, and calculate FDR- and Bonferroni-corrected p-values from the resulting set. Add the ad-hoc fold change and both sets of corrected p-values as new columns on the table returned by the download function. Finally, compare your ad-hoc fold change to the fold change already calculated by the download function, and compare your p-values to the p-values it already returns.
