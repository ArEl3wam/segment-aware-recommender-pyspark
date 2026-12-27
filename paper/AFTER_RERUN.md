# What to update in the paper after the next run

The paper currently describes the final run in `results/2019-Oct+2019-Nov+2019-Dec_pct5/` and is consistent with it. After running the current notebook, take **all** numbers from the new results folder and change the points below in `main.tex` and `main_concise.tex`.

## 1. "Recently viewed" baseline
- 3.5: "We compare five recommenders", and add: *recently viewed, the user's own last products in order of recency, topped up with popular products when the history is shorter than ten.*
- Add its row to the tables of overall quality and of offline revenue, and its column to the per-segment table (`model_comparison.csv`, `business_summary.csv`, `hit_rate_by_segment.csv`, `ndcg_by_segment.csv`). It has no discovery-only score.
- If it beats ALS, say so in the abstract, section 4.4 and the conclusions: ALS is then not the best choice for reminder-style lists.
- Remove limitation (10).

## 2. Purchase classifier
- 3.4: replace the two sentences about the 70/30 split with: *The classifier is trained one window earlier than it is tested. Training users are described by their events before the validation slice and labeled by their purchases inside it; test users are described by their events before T and labeled by their purchases in a window of the same length after T. No label from the test period is used for training.*
- Update the sample sizes, the buyer rates, the results table, the feature-importance figure and the abstract (`classification_results.csv`). Expect lower scores than before, because predicting a later period is harder.
- The label window is about 15 days instead of 18: also change it in 4.8.
- Figure 1 caption: the classifier is now also learned from events before T.

## 3. Physical cluster (bonus)
- 3.7: hardware table from `cluster_machines.csv`, network, Spark settings.
- 4.7: table and figure from `scalability_workers.csv` / `.png`; compare the one-machine row with Colab.
- Remove "All results come from a single machine" and "multi-node cluster experiments" (future work).

## 4. Before submitting
- Add the author emails that the course template asks for.
- Check that the figures in the PDF show the same numbers as the tables.
