Week 6 Discussion Question
Wednesday, July 1, 2026, 2:28 PM
Number of replies: 8
Responses and replies to Week 6 Discussion Question should be posted to this forum.

Please reply to my starter threads below the questions.

After you post your reply, you will be able to view the responses of other students.

This forum is reserved for Discussion Questions (graded activity). Please post all the questions and comments pertinent to this week's material, homework, etc in the Week 6 Class Discussions forum

 
Question 1: Why Bonferroni and FDR Answer Different Questions: Week 6 Part 2 covers Bonferroni correction and the false discovery rate (FDR) for genome-wide testing. Without running any test yourself, use that Note to explain, in your own words, why testing 12,000 genes at a raw p < 0.05 threshold would produce hundreds of false positives even if no gene were truly associated with the outcome, and why FDR is not simply a looser version of Bonferroni, but controls a genuinely different quantity.
Response Posts: Check whether a classmate's explanation actually distinguishes what each method controls, rather than just saying FDR is 'less strict.'
•    Ask them to state, in one sentence each, what Bonferroni guarantees and what FDR guarantees.
•    Point out a situation, drawn from the Notes' discussion, where a researcher would deliberately prefer the stricter Bonferroni control despite its cost in power.


Question 2: Why Repeated Looks Inflate a Trial's False Positive Rate: Week 6 Part 4 covers the repeated testing problem in clinical trials and the group sequential boundaries used to address it. Without designing a boundary yourself, use the Notes' explanation to describe why a trial that checks its accumulating data five times, stopping the first time p < 0.05 appears, is not actually operating at a 5% overall false positive rate, even though each individual look used the standard threshold.
Response Posts: Test whether a classmate's explanation actually accounts for the repeated-chances logic, not just the general idea that 'looking more than once is bad.'
•    Ask them to explain, conceptually, why an O'Brien-Fleming boundary makes it especially hard to stop early, and what that implies about when in the trial a true effect is most likely to be declared.
•    Connect their explanation back to Week 6 Part 2: is the repeated-looks problem the same phenomenon as testing many genes at once, or genuinely different?


# --------------

### Discussion Board Post

---

#### **Question 1: Why Bonferroni and FDR Answer Different Questions**

Why testing 12,000 genes produces hundreds of false positives at raw \\(p < 0.05\\):**
  When testing under the null hypothesis (where no gene has any true effect), \\(p\\)-values follow a uniform distribution between 0 and 1. This means that simply by random chance, 5% of all conducted tests will fall below the \\(p < 0.05\\) threshold. If you test 12,000 genes when none are actually associated with the outcome, you should expect about **\\(12,000 \times 0.05 = 600\\) false positives** purely due to statistical noise.

* **Why FDR is not just a "looser" Bonferroni, but controls a different quantity:**
  * **Bonferroni controls the Family-Wise Error Rate (FWER):** FWER asks, *"What is the probability that my entire collection of tests contains even a single false positive?"*. It divides the target error rate by the number of tests (\\(\alpha / N\\)) so that the chance of making **at least one** false call across all 12,000 tests stays under 5%. This makes it extremely conservative.
  * **FDR (False Discovery Rate) controls the proportion of false discoveries:** FDR asks, *"Among all the genes I declare significant, what percentage are expected to be false alarms?"*. Instead of preventing a single mistake, it controls the ratio of false positives to total positive calls (\\(\frac{\text{FP}}{\text{TP} + \text{FP}}\\)).

Real-World Analogy:
  Imagine airport baggage screening:
  * **Bonferroni** is like halting the entire airport if there is even a 5% chance of letting **a single** prohibited item slip through across thousands of scanned bags. You guarantee almost zero errors, but you miss many true signals because the standard is so strict.
  * **FDR** is like saying, *"Out of all the bags we flag for extra inspection, we want no more than 5% of them to turn out to be false alarms (like a water bottle)."*.

* **Response Post Check (Evaluating Classmates):**
  When reviewing a classmate's response, check whether they explicitly distinguish **what metric each method targets** (FWER = probability of \\(\ge 1\\) false positive overall vs. FDR = proportion of false positives among flagged results). If a classmate merely describes FDR as "less strict" or "more lenient," point out that they target entirely different error definitions tailored to different research goals.

---

#### **Question 2: Why Repeated Looks Inflate a Trial's False Positive Rate**

* **Why repeated looks inflate false positives:**
  Checking accumulating trial data at multiple interim points creates a multiple testing problem across **time** rather than across genes. If a trial checks data 5 times and stops the first time \\(p < 0.05\\) appears, it grants the trial 5 distinct opportunities to catch a temporary statistical fluke. Even though each individual look uses a nominal 5% cutoff, the cumulative probability of making a Type I error across all 5 looks accumulates over time. For example, 4 interim looks at an uncorrected \\(p < 0.05\\) threshold inflate the overall false positive rate to **~12.4%**—nearly 2.5 times the intended 5% rate.

* **Real-World Analogy:**
  Think of rolling a 20-sided die aiming to land on 20 (a 5% chance per roll):
  * If you roll the die **once**, your chance of getting a 20 is exactly 5%.
  * But if you agree to stop and celebrate the moment you get a 20 over **5 separate rolls**, your overall chance of hitting a 20 at least once across those 5 tries is much higher than 5%. Repeatedly looking at accumulating trial data without adjusting your threshold works the exact same way.

---

1. Using p<0.05, is choosing to be wrong about 5% of the time (false positives) (called discoveries that are not true). So with 12,000 genes, one will  expect about 600 false positives. Bonferroni correction adjusts for this by dividing the significance threshold by the number of tests, so the new threshold becomes 0.05/12000=0.00000417. This is much stricter and reduces false positives but also reduces power. FDR, on the other hand, controls the expected proportion of false positives among the rejected null hypotheses. So, if you reject 1000 hypotheses at an FDR of 0.05, you expect about 50 of those to be false positives.
E.g.
 Imagine airport baggage screening:
Bonferroni is like halting the entire airport if there is even a 5% chance of letting "a single "prohibited item slip through across thousands of scanned bags. You guarantee almost zero errors, but you miss many true signals because the standard is so strict. Whilst in FDR; Out of all the bags we flag for extra inspection, we want no more than 5% of them to turn out to be false alarms (like a water bottle).

2.  Checking trial results again and again increases the chance of a false positive. Each check gives the trial another chance to find a result that looks meaningful just by chance. So even if each check has a small chance of a false alarm, the chance grows when the results are checked several times without adjusting the rules. For example, checking the results four times can raise the chance of a false positive from five percent to about twelve percent. 

I'd assume it's like rolling a twenty-sided die and hoping for one specific number. One roll has a small chance of success, but the chance of getting that number goes up if you roll several times. Repeatedly checking trial results works in the same way.

# ---------------

by Heidy Lopez Lopez - Saturday, December 5, 2026, 12:31 AM
The p < 0.05 cutoff works for one test. But when we study 12,000 genes, we do one test for each gene, so the 5% error is 5% of a very big number. That means we can get many false positives, just by chance.

If there is no real difference between men and women in any gene, we can cut the p-values from 0 to 1 into boxes of the same size: 0 to 0.05, 0.05 to 0.10, 0.10 to 0.15, and so on until 1. The same number of genes falls in each box. So the genes in the first box (0 to 0.05) look significant, but they are only there by chance.

With genes, it is not a good idea to use 0.05 as the margin of error. That is why there are other calculations, like Bonferroni and FDR. They try to make the cutoff tighter, to study the real differences in gene expression better and avoid false positives.

Bonferroni wants to know if there is at least one gene in the study that is a false positive. Instead of 0.05, it uses 0.05 divided by the total number of genes. This gives a value much lower than 0.05, and this is the value used to decide if a result is due to chance or not. But Bonferroni can throw away genes that are really significant, so we can lose information.

FDR works differently. It looks at each gene individually and puts them in a kind of ranking, where each gene has its own cutoff: a value above which it can be a false positive. FDR is not weaker, it is more flexible. It lets us find more genes that could be useful. But FDR says: we found more genes, but we have an error rate among them.

Hello @Heidy,

Hi, I liked your p-value box analogy explanation. It's clear and more intuitive as it puts the number of false positives that could occur solely by chance into perspective. With that in mind, it is clear and correct that under the null, the 12,000 p-values spread evenly across 0 to 1, so about 600 genes fall below 0.05 with no real signal.
Quick one, does the does the Bonferroni tests if there is at least one false positive gene OR does it control the chance of any false positive among all tests.

FDR is different like you mentioned. FDR guarantees that, among the genes we call significant, only about 5% are expected to be false positives on average.
So FDR is not just "looser Bonferroni," it controls the proportion of false positives among significant results rather than the probability of making at least one false discovery. 

A situation where Bonferroni might be preferred despite its lower power is in a confirmatory study or a first safety claim where one false gene could waste a lot of money or lead to a wrong biological story. Here, it's a very costly error to make so no false positives at all can be tolerated.


the researcher wants "no false positives at all, please," and accepts missing some real genes.

Reply to Classmate 2
Your cumulative-data point is the key one, and I agree with your 14% simulation figure. Nice job explaining that the looks are not independent, so you cannot just multiply 5% by 5.

On O'Brien-Fleming: the boundary is very strict early and gets easier later. That means an early stop needs a very large apparent effect, because early data are noisy. The implication is that O'Brien-Fleming tends to declare a true effect later in the trial, unless the effect is very strong. It protects early looks well but gives up some power for large early effects.

Link to Week 6 Part 2: the two problems are cousins, not twins. Both come from making many chances to reject the null. But testing 12,000 genes uses many different hypotheses at once, while repeated looks use the same hypothesis on overlapping data. Because the looks are correlated, the inflation is smaller than the gene case, which is why you got about 14% instead of 25%.



#------------


I think you make a great breakdown of the multiple testing problem. To clarify the guarantees; Bonferroni controls the Family-Wise Error Rate (FWER), guaranteeing the probability of any false positive is ≤ 5%. FDR controls the proportion of false discoveries among all rejected hypotheses, not the total count, yes?
Your O’Brien-Fleming explanation is spot on. By making early boundaries extremely strict, it minimizes the chance of stopping on noisy early data, meaning true effects are most likely declared at later looks when sample sizes are larger.

Regarding your question: the comparison is structural, not conceptual. Both Bonferroni and Pocock control the same metric (FWER/overall false positive rate), just with different spending functions. Bonferroni is like Pocock (fixed strict thresholds); O’Brien-Fleming is like an adaptive spending function. Neither controls FDR.

On your final point, the repeated-looks problem is conceptually similar to testing 12,000 genes: both inflate the false positive rate by multiplying the chances of a random "hit." However, in trials, the tests are correlated (accumulating data), whereas gene tests are often treated as independent

Hello @Shanon,
I think you make a great breakdown of the multiple testing problem.

To clarify the guarantees: Bonferroni controls the Family-Wise Error Rate (FWER), guaranteeing the probability of any false positive is ≤ 5%. FDR controls the proportion of false discoveries among all rejected hypotheses, not the total count.

Your O’Brien-Fleming explanation is intuitive to follow. By making early boundaries extremely strict, it minimizes the chance of stopping on noisy early data, meaning true effects are most likely declared at later looks when sample sizes are larger.

Regarding your question, I think the comparison is structural, not conceptual. Both Bonferroni and Pocock control the same metric (FWER/overall false positive rate), just with different spending functions. Bonferroni is like Pocock (fixed strict thresholds); O’Brien-Fleming is like an adaptive spending function. Neither controls FDR.

On your final point, the repeated-looks problem is conceptually similar to testing 12,000 genes where both are likely to inflate the false positive rate by multiplying the chances of a random "hit." 
What trials happens in trials is the accumulated 
However, in trials, the tests are correlated (accumulating data), whereas gene tests are often treated as independent.


#--------------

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

