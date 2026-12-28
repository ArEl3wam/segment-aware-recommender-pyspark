# Results

`2019-Oct+2019-Nov+2019-Dec_pct5/` contains the output of the last full run: October to December 2019, 5% of users, Google Colab with two cores, Spark 4.2.1, about four hours. The executed notebook is `notebooks/segment_aware_recommender_pyspark_submission.ipynb`.

The run used the earlier version of the evaluation. `model_comparison_discovery.csv`, the discovery rows of `iteration_experiments.csv`, `classification_*` and `funnel_sessions.csv` are not comparable with the output of the current notebook.

**Segment names.** `At-Risk High-Value (C0)` in these files is *Lapsed (heavy browsing)* in the paper, and `At-Risk High-Value (C1)` is *Lapsed (light browsing)*.

**Reproducibility.** In two runs, the classification, data, funnel and bundle tables agreed within 0.0001. Cluster sizes, ALS scores and timings varied slightly.

## Category labels

The store re-labelled part of its catalog in December 2019. For example, the smartphones 1002544, 1004237 and 1005106 change from `electronics.smartphone` (2053013555631882655) to `construction.tools.light` (2232732093077520756). In the sample, 22,397 of 123,708 products (18.1%) have more than one category code, and they account for 76.9% of the purchase revenue.

With the raw labels, the revenue share of electronics falls from 84.7% in October and 83.3% in November to 7.6% in December, while construction rises from 0.4% to 65.1%. The pipeline therefore uses the first label of each product.
