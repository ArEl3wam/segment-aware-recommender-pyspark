# What to refresh after the next run on the real data

The notebook contains a corrected evaluation that has not been run on the real data yet. The **text** of the paper already describes it. The **numbers** still come from the previous run (`results/2019-Oct+2019-Nov+2019-Dec_pct5/`).

- Red numbers and sentences (`\pending{...}` in the source) were computed with the old method. They must be replaced, and the conclusions drawn from them may change.
- Black numbers keep their meaning, but some will move slightly. Take **all** numbers from the new run, so that the paper describes a single run.

## 1. Run
1. Run `notebooks/segment_aware_recommender_pyspark.ipynb` on Colab from top to bottom. It reuses the sampled months on Drive and writes to a new folder ending in `_v2`, so the earlier results stay.
2. Copy that folder to `results/` next to the old one. Replace the submission notebook with the executed notebook.
3. In the output of the discovery cell, check the line "users with fewer than 10 recommendations after removing seen products". If the counts are not close to zero, raise `DISCOVERY_EXTRA` and run again.

## 2. Numbers to refresh (both papers)

| Where | From | Note |
|---|---|---|
| Session funnel (4.1) | `funnel_sessions.csv` | Now in time order: use `session_view_to_cart_%`, `session_cart_to_purchase_%`, `session_view_to_purchase_%`, `purchase_sessions_without_prior_cart_%`. Check that "the main loss is before the cart" still holds |
| Segmentation tables and text (4.2) | `segmentation_k_scores.csv`, `segment_profile.csv`, `rfm_vs_cluster_crosstab.csv` | Method unchanged; sizes can vary slightly |
| Classifier table, text and feature-importance figure (4.3) | `classification_results.csv`, `classification_feature_importance.*` | New design. Name the best model by `cv_PR_AUC`. State the sample sizes, buyer rates and label window that the notebook prints. If the best model changes, also change the figure captions and the abstract |
| Overall ranking table, both blocks (4.4) | `model_comparison.csv`, `model_comparison_discovery.csv` | Fill the row "Recent interactions". It has no discovery score |
| Users and purchases per evaluation (3.6 in the full paper, 3.3 in the concise one, and the ranking table's caption) | `evaluation_populations.csv` | State the eligible and the excluded users of the discovery setting, for validation and test |
| Per-segment table, text and figure (4.4) | `hit_rate_by_segment.csv`, `ndcg_by_segment.csv`, `coverage_by_segment.csv`, `hit_rate_by_segment.png` | Add the recent-interactions baseline and one sentence on catalog coverage per segment |
| ALS grid (4.5 full, 4.4 concise) | `als_tuning.csv` | If other parameters win, update the text |
| Event-weight ablation | `iteration_experiments.csv` | The discovery columns change. All weightings now share one seen-item history |
| Bundles (4.6 full, 4.5 concise) | `top_bundles.csv` | Labels now use only events before T |
| Offline revenue table and text | `business_summary.csv` | Add the recent-interactions column |
| Runtime table, figure and text | `scalability.csv`, `scalability.png`, `run_info.json` | Feature building now includes the category labels, so its time changes |
| Results of this work in the literature table | tables above | ROC-AUC, PR-AUC, NDCG |
| Abstract, playbook table, conclusions | all of the above | |

## 3. Statements to check, not only numbers
- **ALS against recent interactions.** If the baseline beats ALS with repeats allowed, say so in the abstract, 4.4, the playbook and the conclusions: ALS is then not the best choice for reminder-style lists.
- **"Popularity beats ALS for products new to the user."** The old discovery scores counted purchases that no discovery list could contain. The order of the models may change.
- **"A lift of about five in the top decile."** Predicting a later period is harder than predicting other users of the same period, so expect lower scores.

## 4. Before submitting
- Search both `.tex` files for `\pending`. When none is left, delete the macro and the draft note above the abstract, and rebuild both PDFs.
- Add the author emails that the course template asks for.
- Remove the status note from the main README, update its results and `results/README.md`, then delete this file.
