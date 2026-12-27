# Results

`2019-Oct+2019-Nov+2019-Dec_pct5/` - output of one complete run of `notebooks/segment_aware_recommender_pyspark_submission.ipynb`: REES46, October to December 2019, 5% user sample, Google Colab (2 cores, Spark 4.2.1), about four hours. Every table and figure in the paper comes from this folder.

This run used the earlier version of the evaluation. The discovery scores (`model_comparison_discovery.csv` and the discovery rows of `iteration_experiments.csv`), `classification_*` and `funnel_sessions.csv` are therefore not comparable with the output of the current notebook.

Notes
- Segment names: in the CSV files of this run, `At-Risk High-Value (C0)` is the segment that the paper calls **Lapsed (heavy browsing)**, and `At-Risk High-Value (C1)` is **Lapsed (light browsing)**. The current notebook writes the paper's names directly.
- Classification metrics (`classification_results.csv`) and the data, funnel and bundle tables reproduced to within 0.0001 between two runs; segmentation sizes, ALS metrics and timings vary slightly.

## Why every product gets one category

The store re-labelled part of its catalog in December 2019, so the raw `category_code` of the same product changes over time. The notebook therefore assigns each product the first category it was observed with (section 3 of the notebook). Evidence from the raw labels (5% sample):

| Product | Oct / Nov label (category_id) | Dec label (category_id) |
|---|---|---|
| 1002544 (smartphone) | electronics.smartphone (2053013555631882655) | construction.tools.light (2232732093077520756) |
| 1004237 (smartphone) | electronics.smartphone (2053013555631882655) | construction.tools.light (2232732093077520756) |
| 1005106 (smartphone) | electronics.smartphone (2053013555631882655) | construction.tools.light (2232732093077520756) |

- 22,397 of 123,708 products (18.1%) carry more than one category code; they account for 76.9% of the purchase revenue.
- With the raw labels, the revenue share of electronics falls from 84.7% (October) and 83.3% (November) to 7.6% (December), and construction rises from 0.4% to 65.1%. With one label per product the largest departments are electronics (79.2%), appliances, computers and apparel (`top_departments.csv`).
