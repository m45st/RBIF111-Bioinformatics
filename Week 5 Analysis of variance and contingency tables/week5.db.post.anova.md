Week 5 Discussion Questions
Wednesday, July 1, 2026, 2:28 PM
Number of replies: 11
Responses and replies to Week 5 Discussion Questions should be posted to this forum.

Please reply to my starter threads below the questions.

After you post your reply, you will be able to view the responses of other students.

This forum is reserved for Discussion Questions (graded activity). Please post all the questions and comments pertinent to this week's material, homework, etc in the Week 5 Class Discussions forum

Question 1: Chi-Square Versus Fisher's Exact Test: Week 5 Part 2 directly compares the chi-square test and Fisher's exact test and includes a section on when to use each. Without running either test yourself, use that comparison to explain, in your own words, why the chi-square test's approximation breaks down with small expected cell counts, and why Fisher's exact test does not have the same limitation.

Response Posts: Engage with the specific reasoning a classmate gave, not just their conclusion.

•       Ask them to identify roughly how small an expected cell count would need to be before they would personally distrust a chi-square result, based on what the Notes describe.

•       Offer a scenario, not necessarily computed, where the two tests would be expected to agree closely despite the sample being small.

Question 2: Why Logistic Regression Exists: Week 5 Part 3 introduces logistic regression by first explaining what goes wrong if you fit an ordinary linear model directly to a 0/1 outcome, such as disease relapse. Without fitting any model yourself, use that explanation to describe, in your own words, exactly what breaks down with the naive linear approach, and how the logistic function's shape solves that specific problem.

Response Posts: Check whether a classmate actually identified the specific failure mode, not just a general objection to linear models.

•       Ask them to explain what a predicted 'probability' of 1.3 or negative 0.2 would even mean, and why that is worse than just being a slightly inaccurate prediction.

•       Point out whether their explanation of the logistic function actually addresses that failure, or just restates that logistic regression is 'the right tool for binary outcomes.'

#-------

The chi-square test relies on the chi-square distribution—a continuous probability curve—to approximate the behavior of counts, which are inherently discrete (you can only have whole numbers of observations). This approximation works well when expected cell counts are large because, with plenty of data, the discrete distribution of counts closely resembles the smooth continuous curve.

However, when expected cell counts are small (typically below 5), the discrete nature of the data becomes too pronounced for the continuous approximation to hold. The "step-like" reality of having only 0, 1, or 2 observations in a cell doesn't map well onto a smooth curve, leading to inaccurate p-values that can be either too liberal (false positives) or too conservative (false negatives).

Fisher’s exact test doesn’t have this limitation because it doesn’t use an approximation at all. Instead, it calculates the exact probability of observing the specific table (or any more extreme table) using the hypergeometric distribution. It directly computes the precise likelihood of the data given the fixed marginal totals, without relying on any continuous distributional assumption. Since it’s calculating exact probabilities rather than approximating them with a curve, it remains valid regardless of how small the expected cell counts are.

2.
If you fit an ordinary linear model directly to a binary (0/1) outcome, two major problems arise:

1.  **Unbounded Predictions:** A linear equation ($P = ax + b$) can produce any real number as $x$ varies. This means the model can predict probabilities less than 0 or greater than 1, which is mathematically impossible for a probability. Even if the observed data stays within 0 and 1, the model’s extrapolations will inevitably violate the natural constraints of probability.

2.  **Invalid Assumptions:** Linear regression assumes normally distributed errors with constant variance. Binary outcomes follow a Bernoulli distribution, where the variance depends on the mean (probability). Fitting a linear model to this data ignores this fundamental structure, leading to inefficient and misleading estimates.

The **logistic function** solves the first problem by transforming the unbounded linear combination ($Z$) into a probability ($P$) that is strictly bounded between 0 and 1. The logistic function, $P(Z) = \frac{e^Z}{1+e^Z}$, has an "S-shaped" (sigmoid) curve:
*   As $Z$ approaches negative infinity, $P$ approaches 0.
*   As $Z$ approaches positive infinity, $P$ approaches 1.
*   For all finite values of $Z$, $P$ stays comfortably within the $(0, 1)$ interval.

By modeling the **log-odds** (logit) of the outcome as a linear function of the predictors, logistic regression ensures that while the underlying linear predictor ($Z$) can range from $-\infty$ to $+\infty$, the resulting predicted probabilities are always valid and bounded. This shape naturally captures the idea that as a predictor increases, the probability of the outcome rises smoothly from near 0 to near 1, without ever exceeding those logical limits.


#----post 29 nov 2026

1. chi-Sq vs fisher's extact test.
Some of the factors surrounding chi-square test and fisher's test and why the chi-square test's approximation breaks down with small expected cell counts, and why Fisher's exact test does not have the same limitation includes the fact the fact the chi-sq test relies on an already established continuous probability distribution. This means that in order to make a very good approximation of the discrete counts we need to have a sufficient sample size. 
What sufficient sample size achieves is smoothing out the discreteness of the counts. This means that sample size matters a lot as a smaller expected( below 5) cell count leads to a poor approximation and thus can lead to an inaccurate p-value. On the other hand, Fisher's exact test does not rely on any approximation, but rather calculates the exact probability of observing the specific table (or any more extreme table) using the hypergeometric distribution. This mean the p-values is obtained by assessing all the possible tables that could be formed given the fixed marginal totals and then summing up the probabilities of the tables that are as extreme or more extreme than the one observed.
2. Why Logistic Regression Exists
The Yes/No(0/1) or linear model approach eventually breaks down due to the fact that it assumes constant rate of change along an unbounded straight line. This has the potential to produce predicted values outside the natural 0 to 1 bounds of probability, which is impossible. The assumptions of linear regression which include constant variance and normal distribution of errors do not hold for binary outcomes, as they follow a Bernoulli distribution, where the variance depends on the mean (probability). This will more than often lead to incorrect estimates and unreliable p-values.
Logistic regression resolves this through the Generalized Linear Model (GLM) framework. By wrapping an unbounded linear equation inside the sigmoidal logistic function, the predicted probability P is strictly and smoothly bounded between 0 and 1. The S-shape of the logistic function serve as a cap and a floor for the predicted probabilities, ensuring that they always remain within the valid probability range, while also maintaining the interpretability of the model. 



Ref:
Week 5 Notes Part 3 GLM Survival and Equivalence Testing
Week 5 Notes Part 2 Contingency Tables


#----------------

by Heidy Lopez Lopez - Saturday, November 28, 2026, 7:37 PM
Question 1:

Both tests ask the same question: are two categorical variables related, or could the pattern in our table be produced by chance?

The chi-square test first measures how far the observed counts are from the counts we would expect if there were no relationship, and turns that distance into one number, χ². To decide whether χ² is large enough, it compares it with a threshold. That threshold separates the null hypothesis from the alternative: above it we reject the null hypothesis, below it we cannot reject it. The threshold is read from a table, using the degrees of freedom and the 0.05 level. But that table is not built from our data. It comes from the chi-square distribution, a continuous function that assumes χ² can take any value.

This works when the sample is large. There are so many possible results that they sit very close together and behave like a continuous function. With small expected counts, it breaks down. Counts are whole numbers, so a small table can only produce a few possible results: one value, then another, then another, with big gaps between them. A few separate values cannot imitate a continuous function, so the threshold no longer marks a real 5%, and the decision can be wrong. This is why the notes ask for at least 5 expected counts in every cell.

Fisher's exact test does not use the continuous function. It keeps the row and column totals fixed, lists every table that could have happened with those totals, and calculates the exact probability of each one. Then it adds up the tables that are as extreme as ours or more. Because it works with the real, separate values our data can take, it stays valid no matter how small the counts are.

Reference: Week 5 Notes Part 2, Contingency Tables.
Picture of Heidy Lopez Lopez
In reply to First post
Week 5 Discussion Questions
by Heidy Lopez Lopez - Saturday, November 28, 2026, 9:02 PM
question 2:

When the outcome is binary, such as relapse (1) or no relapse (0), what we really want to predict is the probability of relapse. A probability has natural limits: it must stay between 0 and 1. An ordinary linear model ignores those limits. It fits a straight line, and a straight line has no ceiling and no floor: as gene expression keeps rising or falling, the line keeps going. So for some patients it predicts a "probability" below 0, and for others one above 1.

This is the specific failure, and it is worse than a slightly inaccurate prediction. A prediction of 60% when the truth is 50% is wrong, but it still means something. A probability of −20% or 130% means nothing: there is no way to interpret it biologically or clinically. It is not a problem with the data. The notes point out that it happens even with good data, because the shape of the model is wrong: a line has no limits, and a probability does.

Logistic regression keeps the straight line but changes what it predicts. The line no longer gives the probability directly. It gives a value, Z, that is free to take any number. Then the logistic function translates Z into a probability. Its S shape does the work: when Z is very negative, the probability approaches 0 but never reaches it; when Z is very large, it approaches 1 but never reaches it; in the middle, it changes quickly. This is not a simple rescaling that could still spill over at extreme values. The S squeezes every possible value of Z into the interval between 0 and 1, so every prediction is a valid probability.

Hello @Heidy

Your breakdown of chi-Sq vs fisher's exact test with respect to the sample size was great and very much digestible. The main idea that I got from your explanation is that the chi-square test is an approximation test that relies on the chi-square distribution, and in order to make a very good approximation of the discrete counts we need to have a sufficient sample size. unlike the fisher's which can handle the small counts appropriately.
You added that with smaller sample size, the 5% threshold is no longer a real 5%, and can lead to an inaccurate p-value, does this get increasingly worse or otherwise when dealling with even smaller alpha values; say alpha value of 1% or 0.1% instead of 5%? 
I mean with a larger alpha value, say 10% will the chi-sq value be even more inaccurate? if not, why?
On the second Q, I think you did a good job pointing out the lower and upper limits of both models and why the linear can potentially  yield  predictions that are not just slight inaccurate but worst in term of biological plausibility, as it produces values outside the natural 0 to 1 bounds of probability, which is impossible.
Though established that probabilities outside the range of 0 and 1, say the case of -0.2 or 1.3 are impossible, it is interesting to note that the linear model can still yield these implausible probability values. Can any degree of correctness / severity of how wrong these values are be quantified?
say will 101% be less wrong than 150%? or will they be equally wrong in the sense that they are outside the bounds of probability?

#--------------

by Charles-William Ruel - Saturday, November 28, 2026, 3:21 PM
Both the chi-squared test and Fisher’s exact test have explicit use cases. Fisher’s exact test is quite useful for obtaining the “exact” p-value, and not an approximation. However, Fisher’s exact test can be computationally intense with contingency tables larger than 2x2. This is where chi-squared test can be useful, although this test produces more of an approximation of p-value compared to Fisher’s exact test, it can be scaled to larger contingency tables much easier than it’s more precise counterpart. In addition, chi-squared tests rely on the assumption that expected cell counts are at-least 5, when expected counts are lower than this the test breaks down.

As a rule of thumb, the chi-squared test expects at least an expected cell count of 5 for each cell. We can look at the equation for calculating chi-squared value to understand why a small expected cell count can effect results. With the expected cell count in the denominator of the equation (as a means of standardization), if one cell’s expected value is below 5 then it may lead to an overly large value in the summation and affect our chi-squared calculation. On the other hand, Fisher’s exact test does not rely on observed and expected counts the same way, and thus does not have a limitation for cell values. This is a result of Fisher’s test relying on binomial distributions, instead of expected counts and calculates probability directly.

#-----
by Brendan Gongol - Monday, November 30, 2026, 9:07 PM
Hi Everyone,

I wanted to take a moment to provide some additional background on Fisher's exact test. The probability of observing a particular outcome from a Fisher's exact test is calculated from a discrete probability distribution called the hypergeometric distribution. This distribution describes the process of sampling without replacement. One classic example of this is drawing red versus blue balls from a bucket without replacement. Since samples are drawn without replacement, the probability of drawing a ball of a particular color changes with each draw, meaning each trial is not independent. In other words, removing a ball of one color changes the probability of drawing another color on the next draw. It is for this reason that a Fisher's exact test is only "exact" when both marginal totals are fixed. In the life sciences, it is sometimes difficult to fix both variables. If this occurs, the test may still be applicable in the sense that it is unlikely to produce a Type I error. When reporting the results of a Fisher's exact test, one should report the contingency table used, the name of the test, and the p-value. It is also good practice to report the total counts of all variables being studied, as this provides a reference for how conclusions were drawn. These tests are widely used in bioinformatics and medical informatics, and include applications such as assigning probabilities in gene set enrichment analyses, a powerful technique that identifies molecular pathways that change across a gene expression dataset.

Regards,
Brendan

#--------


Hello @Charles,
I think you covered the main differences between the chi-squared and Fisher's exact test quite well. The main idea I got is that Fisher's test is exact and doesn't rely on approximations, while the chi-squared test is an approximation that works well for large sample sizes but breaks down for small sample sizes. The point you made about chi-square value calculation and the expected cell count in the denominator of the equation is very insightful.
Another reason Fisher’s exact test is exact is that it calculates the probability of observing the data, given the null hypothesis and the observed row and column totals. The professor highlighted that it relies on a hypergeometric distribution, which models sampling without replacement.
For instance, in a deck of 52 cards with 26 black cards, the probability of drawing two black cards in a row, without replacement, is:
(26/52) × (25/51) ≈ 0.245
This differs from drawing with replacement, where the probability would be:
(26/52) × (26/52) = 0.25
In Fisher’s exact test, the hypergeometric distribution gives the probabilities of all possible tables with the same row and column totals. The test uses these probabilities to determine how likely the observed table, or one more extreme, would be under the null hypothesis. Because it calculates these probabilities directly rather than relying on a large-sample approximation, Fisher’s exact test can be used with small sample sizes, unlike the chi-squared test, whose approximation is generally more reliable with larger samples as it relies on an already constructed chi-square distribution table.
