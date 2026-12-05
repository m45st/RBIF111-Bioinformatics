Clinical Trial Interpretation: Absolute vs Relative Measures and Subgroup Analysis
This comprehensive guide explains essential principles for interpreting clinical trial results, focusing on the distinction between absolute and relative measures of treatment effect and proper methodology for subgroup analysis.

Key Concepts
Absolute vs Relative Measures:

Absolute Risk Reduction (ARR) = p_control - p_treatment (difference in event rates)
Relative Risk Reduction (RRR) = ARR / p_control (proportional reduction)
Number Needed to Treat (NNT) = 1 / ARR (patients needed for one benefit)
Number Needed to Harm (NNH) = 1 / |ARR_harm| (patients needed for one harm)
The Problem with RRR Alone:

Same 50% RRR can mean completely different clinical impact:
Low baseline risk: 0.2% → 0.1% (NNT = 1,000)
High baseline risk: 20% → 10% (NNT = 10)
Same drug, different clinical relevance
Statistical Methods
Interaction Testing:

Full interaction model: Y = β₀ + β₁T + β₂S + β₃(T×S) + ε
β₃ represents the interaction term (treatment effect modification)
P-interaction value should be reported for claims of differential effects
Visualization:

Interaction plots show if treatment effect differs between subgroups
Forest plots display treatment effects with confidence intervals across subgroups
Parallel lines indicate no interaction; non-parallel lines indicate interaction
Multiple Testing Considerations
Multiple Testing Problem:

Testing 10 subgroup variables at α=0.05 expects ~1 false positive by chance
Bonferroni correction recommended: threshold = α/n
Pre-specified subgroup analyses carry more weight
Findings require independent replication before clinical implementation
Real-World Application
ALL Dataset Example:

Tested if gene expression predicts remission days differently between B-cell vs T-cell ALL
Main model: d2r ~ gene + bt.type
Interaction model: d2r ~ gene * bt.type
P-value for interaction term: 0.3019 (not statistically significant)
Indicates gene expression effect is consistent across BT types
Key Takeaways:

Always report ARR/NNT alongside RRR for complete clinical interpretation
Never conclude differential treatment effects based solely on p-values in separate subgroups
Use interaction testing (not subgroup-specific tests) to determine if effects differ
Apply appropriate statistical corrections for multiple subgroup analyses
Clinical significance depends on both statistical significance and clinical context



