1. 

a. Calculate values in “Sum Sq” and “Mean Sq” columns of the output from anova function executed on linear model. You can use, for instance, linear model of relationship between days-to-remission and expression levels of gene 34852_g_at, and run anova on the resulting model fit. Compute manually (using mean() and predict()) the values for sum of squares and mean sum of squares and confirm that these numbers are exactly what is shown in ANOVA output. Remember that for the model term, sum of the squares represents variance explained by the fit as compared to the simplest model where each prediction is the grand mean of the response, and that the residual sum of squares is the variance in the response that remained unexplained by the fit. This calculation is a review of material from an earlier week, and it sets up the data frame, referred to below as d2r.34852, that parts (b) and (c) build on.

b. Study how assessment of predictive accuracy of the model changes from one run of five-fold cross-validation to another. Compare it to the stability of assessment of accuracy by bootstrap. Use 10, 100 and 1000 bootstrap samples and study how stability of predictive accuracy by bootstrap depends on the number of bootstrap samples used. In this exercise, in order to assess “stability” of a whole resampling run, you need to repeat the whole run multiple times. For instance, for cross-validation, use the five-fold cross-validation core code from the Notes, repeat the whole cross-validation N.rep times, see how much the results change from run to run. Same for bootstrap. Draw a boxplot that compares distributions of per-run MSE obtained with each of the four methods (cross-validation, bootstrap with n=10, 100, 1000): after N.rep repetitions of the code from the Notes you should have N.rep estimates for the MSE.

Note: your answer may have the following structure:

d2r.34852 <- " The data.frame built in part (a)"
n.sim <- 100 # "number of times we want to rerun the whole procedure (crossval or boot)"
n.xval <- 5 # "number of crossvalidations (we want 5x crossval)"
mse.xval <- "Create a numeric vector to save MSEs for crossval"
# Create a list to save MSEs for 3 boots (10, 100, 1000) we are going to test:
mse.boot <- list("n10"=numeric(),"n100"=numeric(),"n1000"=numeric())
# we run a single loop here, n.sim times, in which we rerun both 5x crossval and boots
for ( i.sim in 1:n.sim ) { # rerun the whole 5x-crossval and boot multiple times:
 s2.xval <- "Create an empty numeric vector"

 xval.grps <- "split data randomly into 5 groups for the current rerun of 5x crossval:"
 for ( i.xval in 1:n.xval ) { # run crossval 5 times
 test.df <- "select training data"
 train.df <- "Select the test data"
 lm.xval <- "fit the linear model on the training data only"
 test.pred <- "Use the model to predict on test data"
 s2.xval <- "Perform squared error on the test and concatenate with s2.val"
 }
 mse.xval[i.sim] <- "save mean error for the current rerun"
 # Run bootstrap sizes: 10, 100, and 1000:
 for ( n.boot in c(10,100,1000) ) {
 s2.boot <- "Create an empty numeric vector"
 n.obs <- dim(d2r.34852)[1]
 for ( i.boot in 1:n.boot ) {
 train.idx <- "sample indexes of the training set:"
 test.idx <- "get the indexes of the test data:"
 train.df <- "extract the training data"
 test.df <- "Extract the test data"
 lm.boot <- "fit the model on the training set"
 test.pred <- "use the model to predict on test"
 s2.boot <- "calculate squared errors and concatenate with s2.boot"
 }
 # Save results in mse.boot list
 }
}

c. Analyze impact of the putative outlier, the datapoint with the lowest days-to-remission value, upon the predictive accuracy of the model. Obtain cross-validation estimates of the model performance fit on the dataset with this datapoint removed, compare it with predictive accuracy estimates obtained for the model developed for the entire dataset. Use a procedure similar to part (b): re-run 5-fold cross-validation multiple times in order to collect a number of MSE estimates with and without the outlier data point. Draw a boxplot comparing the distributions of the two MSE estimates. In this part you do not have to select the most significant gene for each re-run of the cross-validation. We are concerned with the effect of the outlier, so you can use the same most significant gene identified in part (a), just fit a new model for it in each training set generated. In other words, take the d2r.34852 object built in part (a). Using this data frame, remove the record with the smallest D2R value. Then run a 5-fold cross validation on this dataset. Save these results in a numeric vector called mse.xval.wo.out. Then, make a box plot with mse.xval and mse.xval.wo.out together.


2. a. Use cross-validation and bootstrap in order to assess stability and predictive accuracy of the model built by choosing the gene with the most significant association with days-to-remission anew for each round of cross-validation and bootstrap (i.e. run 12K anova tests for each selected cross-validation or bootstrapped sample). This was done for cross-validation in the Notes. Do the same for bootstrap with, e.g., n=100. Similar to part (b) of Question 1, rerun each procedure (whole cross-validation or bootstrap) multiple times and observe how stable the results are. This time we want to track MSE and the actual most significant gene selected. In both methods track which genes were chosen for the model each time and generate a table with counts of top genes (e.g. gene ABC selected 256 times, CDE selected 124 times, etc). Compare the accuracy assessment with one obtained by the same techniques but using the gene chosen on the basis of anova analysis on the entire dataset. Draw a boxplot showing the distribution of MSE estimates for cross-validation and bootstrap with single pre-selected gene and with the gene selected anew in each step (as generated in this part) [you should have N.rep estimates for each type of the MSE].
Note: your answer may have the following structure:

library(limma)
exprs.tmp <- exprs(ALL)[,!is.na(x.d2r)] # expressions of all genes in patients whith known d2r
d2r.tmp <- x.d2r[!is.na(x.d2r)] # drop NAs from D2R as well
design.matrix <- cbind(rep(1,length(d2r.tmp)),d2r.tmp) # build design matrix
all.best.xval.genes <- character()
mse.xval.anew <- numeric()
for ( i.sim in 1:n.sim ) {
 xval.grps <- #get sample exprs.tmp
 s2.xval <- numeric()
 for ( i.xval in 1:n.xval ) { # run 5 crossvals:
 # Set up training expression values for all genes
 # corresponding design matrix must have entries only for the data points (D2R values)
 # that were selected into ther training set:

 # fit all genes against D2R (12K models!!!)
 # select best gene
 # save best gene from current run

 # create dataframe of gest gene.
 # Subset training dataset
 # Subset testing dataset
 # Train linear model
 # Perform prediction
 }
 # save mean sq. error for the whole crossval
}

b. Using cross-validation and bootstrap, assess predictive accuracy of a two-gene model using the two genes most significantly associated with the response. Compare it with the assessment of the one-gene model obtained in part (a). Namely, run similar code as in part (a) (multiple repeats of five-fold cross-validation and, say, n=100 bootstrap) but the model now is 𝐷2𝑅∼𝐺1+𝐺3
. Select the most significant genes every time anew. Make sure you use the correct design table if you use lmFit(). Generate N.rep estimates for MSE in cross-validation and bootstrap reruns, just like in part (a), and draw a boxplot comparing the distributions of MSE in reruns in part (a) (single gene, cross-validation and n=100 bootstrap) and MSE obtained in this part with the two-gene model.


3. 

a. Using the same days-to-remission outcome and gene expression predictors from this week’s Notes, build a design matrix from a moderate number of candidate genes, for example the top 20 to 50 genes ranked by ANOVA p-value against days-to-remission, following the gene-ranking approach from Question 2, part (a). Fit Ridge, Lasso, and elastic net models with cv.glmnet(), using cross-validated lambda selection for each. Report the test-set Pearson correlation and the number of nonzero coefficients for each of the three penalties, and compare these results to the two-gene ordinary least squares model from Question 2, part (b). Explain, in plain English, why Ridge, Lasso, and elastic net select different numbers of genes even when fit on the same data.

b. Select two of the genes identified in Question 2. Following the approach demonstrated in the Notes, introduce a simulated confounding variable, for example a simulated patient age correlated with both genes and with days-to-remission, and compute the raw Pearson correlation between the two genes. Then compute their partial correlation controlling for the simulated confounder. Report both sets of correlation coefficients and p-values, and explain what the difference between the raw and partial correlation tells you about whether the confounder accounts for the apparent gene-gene association.



4.  For this question you will need to download a dataset from GEO that contains a continuous variable annotation. This data set can be generated using either RNAseq or Micro Array technology. If a data set was generated using Micro Array technology, the level of normalization must be explored using a boxplot at a minimum; if the data is not normalized across samples, a normalization calculation must be performed on the data set prior to performing these analyses. This data set must also have at least 25 samples in the treatment and reference groups since you will be partitioning the data into different groups to perform 5-fold cross validation.

a. Discuss cross-validation and describe how to partition data for cross-validation and the potential issues that may occur.

b. Using the downloaded GEO dataset, identify the feature (gene) that has the greatest predictive value for the continuous outcome. Use cross-validation and bootstrap, following the approach from Question 2, part (a), in order to identify the gene with the most significant association with the continuous annotation variable, adapting the Notes code as needed. Do the same for bootstrap with n=50 simulations. For each simulation, split the data set into 5 groups for cross-validation, train a linear model for each cross-validation group, select the best fit gene, and save it to a vector (e.g. all.best.xval.genes). Refit the model using the best fit gene, extract the squared errors, and save them. Finally, return the top 5 genes that fit best the most number of times.

c. Repeat the analysis in part (b), but instead of running the simulation 50 times, run it 250 times (or more), and compare the results of the top most frequently identified genes and the mean squared error estimates using a boxplot. Discuss the effect of an outlier in these results, as well as any differences arising from sample normalization.

d. Using a binary or categorical grouping variable already present in your GEO dataset’s sample metadata, for example treatment versus control or disease versus normal, or, if no such variable exists, one you construct yourself by splitting the continuous variable used in parts (b) and (c) at its median, fit a penalized logistic regression with cv.glmnet(..., family="binomial"). Report the cross-validated AUC, plot the ROC curve, and identify the optimal classification threshold using the Youden index. Compare the genes selected by this penalized classification model to the genes identified in part (b), and discuss whether the features that best predict the continuous outcome also best discriminate the binary grouping.