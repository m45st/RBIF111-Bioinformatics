 Question 1: The Ridge, Lasso, and Elastic Net Tradeoff: Week 7 Part 4 discusses how to choose among ridge, lasso, and elastic net, and what each is actually trading off. Without fitting any of the three yourself, use that discussion to explain, in your own words, what ridge regression sacrifices that lasso does not, what lasso sacrifices that ridge does not, and why elastic net exists as a compromise rather than simply being 'the best of both.'

 Question 2: What Makes a Selected Model the Best One: A common piece of advice for choosing the 'best' model is to simply pick the one with the highest R-squared or the most statistically significant predictors. Using the model selection discussion in Week 7 Part 1 and the elastic net biomarker example in Part 4, explain specifically why that advice breaks down in the p much greater than n setting these Notes are built around, where the number of candidate predictors vastly exceeds the number of patients, and what the Notes recommend instead.

 # --------


 Question 1:

between Lasso and Ridge; Ridge keeps every predictor. It "shrinks all coefficients toward zero but does not set any exactly to zero." So ridge gives up simplicity. In the Notes' ALL example it kept all 12,625 genes, and so it's difficult to read a model that big.
Whiles in terms of Lasso gives up stability when predictors are correlated. It "tends to arbitrarily pick one gene from a correlated group and set the others to zero, even though the whole group is biologically relevant." Picture five genes from the same pathway that rise and fall together. Lasso might keep one and drop the other four by chance. Ridge would keep the whole group.
Elastic net mixes the two penalties, and the alpha setting controls the balance. It isn't simply "the best of both," because it's a compromise, not a free win. It usually keeps more genes than lasso, so the model is less simple. It also adds a second setting, alpha, that has to be tuned with cross-validation. In the Notes' comparison, elastic net (test r = 0.023) didn't even beat lasso (0.033). The Notes prefer it for gene data because there "pathway-level structure is the norm."

Question 2:

When there are far more predictors than patients, a high R-squared means almost nothing as it's likely going to be noise/overfitting. With 12,625 genes and only 96 patients, "infinitely many β vectors perfectly fit the training data." The Notes warn this gives "training R² near 1, but test R² near 0."
Picking the most significant predictors fails for the same reason. Test thousands of genes and some will look strong by pure luck. Part 1 calls this kind of selection "not fair," because "the very identity of the most significant association we have found is aware of all the data." A real-world example: a gene test can look perfect on one hospital's patients and then fail at the next hospital.
The Notes recommend judging a model only on data it has never seen. First, keep the test set completely out of model selection. Second, use a penalized model like elastic net, with lambda and alpha tuned by cross-validation. Third, use nested cross-validation, so that "the test folds are never used for any model fitting or tuning." The ageing study repeated this 100 times, because "single train-test splits are too variable."


# ---------------------------

by Heidy Lopez Lopez - Sunday, December 13, 2026, 2:02 AM
Q1:

Ridge gives up feature selection. Its penalty makes the coefficients smaller, but never exactly zero. So every gene stays in the model. In the Week 7 Part 4 example, there are about a hundred patients and thousands of genes, and ridge kept every single gene. That is hard to interpret. We cannot tell a doctor to measure thousands of genes.
Lasso gives up stability when genes are correlated. Its penalty sets many coefficients to exactly zero, so only a few genes stay. In the same example, lasso kept just a handful of genes. This is easy to read. But genes in the same pathway go up and down together. When that happens, lasso picks one gene from the group almost at random and drops the others. So we can lose genes that matter biologically. With different patients, it could pick a different gene.
Elastic net mixes both penalties. A mixing value called alpha decides how much of each one we use. At one end it behaves like ridge, and at the other end like lasso. It is a compromise because it also gives something up on each side:
• It keeps more genes than lasso, so it is less simple.
• It still drops genes, so it is less complete than ridge.
• We have to choose one more value, alpha, with cross-validation.
• It did not automatically predict better. In the Notes, lasso did slightly better on the test data.
What we get in exchange is a short list of genes that keeps correlated pathway groups together. That is why Tyshkovskiy et al. used elastic net for their transcriptomic clocks.

Q2:

In the p >> n setting, choosing the model with the highest R² or the most significant predictors does not work.
Highest R². With thousands of genes and only about a hundred patients, there are infinitely many ways to fit the training data perfectly. Week 7 Part 4 shows that training R² gets close to perfect, but on new patients it drops to almost nothing. A high R² only shows that the model memorized the data, including the noise.
Most significant predictors. With more genes than patients, ordinary regression has no unique solution, so its p-values are not valid. Week 7 Part 1, Section 5, shows another problem. If we pick the most significant gene using all the patients, that choice already saw the test data. Then the accuracy we report is too optimistic. Also, when we test thousands of genes, some will look significant just by chance.
What the Notes recommend. Judge the model by how well it predicts patients it has never seen:
• Cross-validation: cv.glmnet uses it to choose lambda.
• Nested cross-validation: the inner loop chooses lambda, and the outer loop measures the error on new patients.
• Tyshkovskiy et al. repeated nested cross-validation many times to get a stable and honest estimate.
The main rule is to choose and train the model without looking at the test data. The best model is the one that predicts new patients best, not the one that fits the current data best.

•       Ask whether the criterion they say the Notes recommend would even be computable in the p much greater than n setting.

•       Offer a case where two different 'best' models, selected by two different reasonable criteria, could both be defensible.

Hello @Heidy,

I think you make a good point about the tradeoff between simplicity and completeness for ridge and lasso. Your simple use of terms and words is very clear and easy to understand. Your highlight on the tradeoff between simplicity and completeness for ridge and lasso, in that ridge keeps all the genes while lasso keeps only a few genes, agrees contextually with the notes. On the areas of elastic-net you made a good point on the compromising aspect of it and each has its own advantages and disadvantages and the data involved also matters. For instance the Notes' comparison, elastic net (test r = 0.023) didn't even beat lasso (0.033). The Notes prefer it for gene data because there "pathway-level structure is the norm."

I also agree with your answer to Q2, especially the part about not using the test data when choosing the model. It is very important to use the test data only for measuring the error of the model, not for choosing the model. It is also important to use nested cross-validation to get a stable and honest estimate of the model's performance.
Your answer to Q2 addresses the issues I was looking for. 
Here is a specific case where two different 'best' models could both be defensible. 

Imagine 

•       The lowest possible test MSE (say, 23.1), given the nested CV constraint.

•       The model that minimizes the number of predictors among all models that achieve that minimum test MSE.

These two criteria are "different" because they optimize different goals: prediction accuracy versus model simplicity. 

They are "reasonable" because both are standard objectives in statistical modeling. The first directly minimizes prediction error, while the second ensures that the model is as simple as possible while still achieving optimal (or near-optimal) predictive performance.

In the p >> n setting, it's possible for several models to have virtually identical minimum MSE values (differing only by random noise from the CV folds). Some of those models might use hundreds of predictors, while others might use only a handful. Choosing the model with the fewest predictors among those tied for minimum MSE is a defensible way to select the "best" model when simplicity is prioritized alongside accuracy.

#-----------

by Charles-William Ruel - Monday, December 14, 2026, 8:40 PM
by Charles-William Ruel - Saturday, December 12, 2026, 6:29 PM

In the notes this week, we learned a few different methods that can be used to overcome model over fitting when number of predictors vastly outnumbers number of samples. These three methods; Ridge, Lasso, and Elastic net, offer a solution but each comes with their own trade offs. Ridge regression is a great method that allows all predictors to be used in a model, but instead adjusts the weights accordingly. The trade off for this kind of model is that it is quite difficult to interpret a Ridge model since all of the genes remain in model. Lasso on the other hand does set some gene coefficients to zero in the model, thus removing them as predictors. Although this method is more interpretable compared to Ridge it’s trade off is loss of keeping correlated genes together and instead chooses one gene arbitrarily from the group. Finally, elastic net offers both benefits; it does a good job of keeping groups of genes together, but offers interpretable results. This combination of benefits does also combine it’s trade offs but less than individual method. It’s trade off is ease of use. The elastic net uses an α value which determines which way an elastic net leans (α = 0 is a Ridge penalty and α = 1 is Lasso). In order to achieve optimal β penalty for elastic net, we may need to test many different iterations to fall on the optimal α value.


The common piece of advice that indicates the best model is the one with highest R2 or the one that includes the most significant predictors. Although generally that may be the case, this piece of advice fails to consider certain scenarios, including what if there exists many more predictors than actual number of observations. In this scenario, there are no unique solutions for optimal predictors and thus the model will be overly fitted to the training data and often times results in low R2 in test data. In such a case we can resort to fitting models with built in penalties for including marginal predictors, such is what I discussed in my previous discussion revolved around Ridge, Elastic net, and Lasso models. These methods can be used in the scenario where p >> n, but is that so with n >> p? In the case where we have many more observations than predictors, we can also end up over fitting the model, and thus lead to low R2 on test data. By using one of the models presented above we can use to help over fitting on scenarios n >> p, since coefficients will be dropped or weighted low based on penalty for adding a marginal predictor to model.

Hello @Charles,

I really enjoyed your post breakdown of Ridge, Lasso, and Elastic Net. Your summaries of each method was concise and clear and I think that you hit the nail on the head when you said, "The common piece of advice that indicates the best model is the one with highest R2 or the one that includes the most significant predictors. Although generally that may be the case, this piece of advice fails to consider certain scenarios, including what if there exists many more predictors than actual number of observations."
To comment a little more on the R^2 , at least in the context of one way ANOVA, the R^2 is the ratio of variation in the dependent variable that is explained by the independent variable or simple put, how much of the signal we observe is due to the different groups. 
A scenario where two "best" models selected by two different reasonable criteria could both be defensible is if 
the models use different sets of predictors but achieve essentially the same test R² value. For example, if model A uses 10 predictors and has a test R² of 0.45, while model B uses 50 predictors and also has a test R² of 0.45, both could be considered "best" depending on the researcher's priorities, as a reasonable amount of signal is captured by both models.


