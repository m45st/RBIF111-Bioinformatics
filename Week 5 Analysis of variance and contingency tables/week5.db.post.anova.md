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


