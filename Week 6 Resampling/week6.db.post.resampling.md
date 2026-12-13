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