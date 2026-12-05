1.

a. Investigate whether the ERBB2 (HER2) mRNA expression is significantly different between normal and tumor tissues. Perform both an unpaired t-test and a paired t-test. Clearly explain the results from each test and discuss which test is more appropriate for answering this question. Ensure that you state the null hypothesis clearly and indicate whether you accept or reject it based on the results obtained.

b. Using the tumor samples only, test whether ERBB2 mRNA expression differs across Disease_Stage (Stage I through Stage IV; exclude any record that does not match one of these four levels). Fit a one-way ANOVA, report the F-statistic, degrees of freedom, and p-value, and state the null hypothesis being tested. If the omnibus test is significant, run an appropriate post-hoc comparison and identify which stages differ from each other. Comment on whether the group sizes are similar enough across stages for the ANOVA’s equal-variance assumption to be reasonable, and check it directly rather than assuming it holds.



2. Fit a logistic regression predicting ER-IHC status (Positive versus Negative; exclude indeterminate and NA records) from ERBB2 mRNA expression. Report and interpret the coefficient on ERBB2 mRNA expression as an odds ratio with its 95% confidence interval, and report the associated p-value. State the null hypothesis being tested. Then explain, in plain English, why a logistic model rather than an ordinary linear regression is the appropriate choice when the outcome is binary, referencing what happens to a linear model’s predicted probabilities outside the observed range of the predictor.



3. In breast cancer diagnostics, HER2 and ER statuses are critical biomarkers that influence treatment decisions. Oncologists are interested in the relationship between HER2-IHC and ER-IHC statuses in breast cancer patients. Please perform a test to determine if there is a significant association between HER2 and ER statuses in these patients. Ensure you state the null hypothesis clearly and indicate whether you accept or reject the null hypothesis based on the results obtained. (Only consider IHC positive and negative records, and remove NA, equivocal, and indeterminate records).



4. 
a. Using “overall survival months” and “overall survival status” as the time-to-event outcome, fit a Cox proportional hazards model with ERBB2 (HER2) status as the predictor. Report and interpret the hazard ratio, its 95% confidence interval, and the associated p-value.

b. Fit either an accelerated failure time (AFT) model or a Gompertz model on the same outcome and predictor. Compare the two models’ conclusions: do they agree on the direction and significance of the HER2 effect? Briefly explain, in plain English, one practical tradeoff between the semi-parametric Cox approach and the fully parametric model you chose (e.g., what assumptions each makes about the shape of the hazard over time).

c. This dataset records death from any cause, not death from breast cancer specifically. Suppose cause-of-death data were available and some patients died from causes unrelated to breast cancer. Explain, conceptually, how a Fine-Gray competing-risks model would change the interpretation of the HER2 hazard ratio you estimated in part (a), and why treating those unrelated deaths as ordinary censoring, the way the standard Cox model does, could be misleading. You do not need to fit this model; a clear written explanation is sufficient.



5. The Background for this assignment describes HER2-low disease, tumors that are IHC-equivocal rather than clearly positive or negative, as a clinically important category now that ADCs like TDXd can target it. Using the tumor samples, test whether ERBB2 mRNA expression in HER2-IHC Equivocal patients is practically equivalent to ERBB2 mRNA expression in HER2-IHC Negative patients (exclude Positive, indeterminate, and NA records). Choose and justify an equivalence margin based on the observed spread of ERBB2 expression in this dataset, then run a two one-sided tests (TOST) procedure to test for equivalence within that margin. Report the result and explain, in plain English, why failing to reject the standard null hypothesis of “no difference” in an ordinary t-test would not, by itself, have supported a claim of equivalence.



6. Using HER2-IHC status (Positive versus Negative; exclude equivocal, indeterminate, and NA records) as the exposure and overall survival status as the binary outcome, calculate the absolute risk of death in each group, the absolute risk reduction (ARR) or increase, the relative risk reduction (RRR), and the number needed to treat or harm (NNT/NNH). Report a 95% confidence interval for the ARR. Then test whether the association between HER2 status and survival differs by ER-IHC status (Positive versus Negative), using either an interaction term in a logistic regression or separate stratified comparisons within each ER stratum. Produce a simple forest plot showing the HER2 effect estimate and its confidence interval within each ER stratum, and interpret whether the data support a genuine subgroup effect or whether the strata simply differ by chance.

