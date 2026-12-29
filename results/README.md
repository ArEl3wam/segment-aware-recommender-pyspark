# Results

`2019-Oct+2019-Nov+2019-Dec_pct5_v2/` contains the output of the final run, which the paper reports: October to December 2019, 5% of users, Google Colab with two cores, Spark 4.2.1. With the sampled months restored from Google Drive, the run took about 92 minutes; downloading and sampling the months the first time takes about 19 minutes more. `run_info.json` records the configuration and software versions. The executed notebook is `notebooks/segment_aware_recommender_pyspark_submission.ipynb`; in this copy, only the cells from the ALS tuning onward kept their outputs.

`2019-Oct+2019-Nov+2019-Dec_pct5/` contains an earlier run made with the previous version of the evaluation. It is kept for reference only. Its `model_comparison_discovery.csv`, the discovery rows of `iteration_experiments.csv`, `classification_*` and `funnel_sessions.csv` are not comparable with the final run, and it has no recent-interactions baseline. `At-Risk High-Value (C0)` in its files is *Lapsed (heavy browsing)*, and `At-Risk High-Value (C1)` is *Lapsed (light browsing)*.

**Reproducibility.** Between the two runs, the data, funnel-event and bundle tables are identical, and so are the scores of the global ALS model and the popularity list. Cluster sizes changed by fewer than 20 users per segment, and the scores of the per-segment ALS models and the timings changed slightly.

**Paper figures.** The figures in `paper/figures/` are drawn from the final run with `python3 figures/make_figures.py ../results/2019-Oct+2019-Nov+2019-Dec_pct5_v2 figures`, run in `paper/`. The PNG files in the run folder are the notebook's own quick-look plots.

## Category labels

The store re-labelled part of its catalog in December 2019. For example, the smartphones 1002544, 1004237 and 1005106 change from `electronics.smartphone` (2053013555631882655) to `construction.tools.light` (2232732093077520756). In the sample, 22,397 of 123,708 products (18.1%) have more than one category code, and they account for 76.9% of the purchase revenue.

With the raw labels, the revenue share of electronics falls from 84.7% in October and 83.3% in November to 7.6% in December, while construction rises from 0.4% to 65.1%. The pipeline therefore uses the first label of each product.
