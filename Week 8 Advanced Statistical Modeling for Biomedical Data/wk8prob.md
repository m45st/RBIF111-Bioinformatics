1. Mixed-effects models, GEE, and GAM covariate adjustment on repeated-measures clinical data.

Query a table from the repository that contains repeated measurements on the same subjects over time, for example a lab value or vital sign recorded at multiple ICU time points per patient in MIMIC-III. Use DBI::dbListTables()/DESCRIBE to confirm the table’s structure before proceeding, exactly as demonstrated in the Week 1 Part 3 notes.

a. Fit a linear mixed-effects model of the repeated measurement against time, with a random intercept (and random slope, if the data supports it) per subject, following the structure of the longitudinal example in this week’s Notes.

b. Fit a GEE model to the same data and compare the fixed-effect coefficients to the mixed-effects model from part (a). Explain, in your own words and grounded in what your two fits actually show, the difference between the population-averaged interpretation of the GEE coefficients and the subject-specific interpretation of the mixed-effects coefficients.

c. Using the same table, identify a continuous covariate (age is a natural choice if the table has it) that may have a nonlinear relationship with the outcome. Fit the covariate adjustment two ways, once as a linear term and once as a GAM smooth term, and use the estimated degrees of freedom and AIC to decide whether the smooth term is actually warranted for this covariate. Report how, if at all, the treatment or exposure effect of interest changes once the covariate is adjusted the better of the two ways.



2. Causal inference and missing data on observational repository data.

Choose a table from the repository, MIMIC-III or NHANES are good candidates, that contains a real treatment or exposure variable, a plausible confounder, and an outcome. Do not simulate the confounding; use real variables from the table.

a. Estimate the effect of the treatment or exposure on the outcome with a naive regression that ignores confounding, then re-estimate it using propensity score matching, inverse probability weighting, or an instrumental variable if you can identify a defensible instrument in the data. Compare the two estimates and discuss what the difference suggests about the confounding you adjusted for.

b. Identify a variable in the same table with real missingness (do not introduce missingness artificially). Compare a complete-case analysis to a multiple imputation analysis of the same relationship, and frame the comparison the way the Notes frame intention-to-treat versus per-protocol analysis: which estimate would you report as the primary result, and why.



3. Classifier performance and meta-analysis across independent GEO datasets.

Identify two or three independent GEO series studying the same condition (different cohorts or platforms are fine, as long as the biological question is comparable), and download each with GEODataDownload().

a. For each dataset, build a classifier that predicts the treatment/control or disease/control grouping from gene expression, and plot the ROC curve. Compare AUC across datasets and choose an optimal classification threshold for at least one of them, following the approach in this week’s Notes.

b. Choose one gene, or a small panel of genes, that appears in all of the datasets you downloaded, and run a random-effects meta-analysis (REML) pooling its association with the outcome across datasets. Produce a forest plot and interpret the pooled effect size and the heterogeneity across studies. Discuss whether the classifier performance from part (a) and the meta-analysis result from part (b) tell a consistent story about the gene’s relevance to the condition.



4. Nonlinear mixed-effects modeling of a real dose- or time-response relationship.

Find a real dose- or time-response relationship in either data source. In the DuckDB repository, MIMIC-III drug administration records paired with a physiological response, for example a vasopressor infusion rate and mean arterial pressure, or an insulin dose and blood glucose, are good candidates. In GEO, a dose-titration or time-course treatment series would also work, provided it has enough points per subject or per sample to support a curve fit.

a. Fit a nonlinear mixed-effects model appropriate to the shape of the relationship you found, an exponential decay/accumulation form if it behaves like a one-compartment pharmacokinetic process, or an Emax form if it saturates. Extract the population-level parameter estimates and the individual (BLUP) estimates for each subject.

b. Fit the same model with an additive residual error structure and again with a proportional residual error structure, and use AIC to decide which fits the data better. Explain what the choice between additive and proportional error implies about how measurement noise scales with the size of the response.