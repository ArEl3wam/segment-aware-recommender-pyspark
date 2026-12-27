# Segment-Aware Recommendation & Purchase Propensity with PySpark

CMP735 Data Analytics and Business Intelligence, Cairo University (Faculty of Engineering, Computer Engineering Department).

An end-to-end, leakage-free PySpark pipeline on the REES46 multi-category e-commerce logs: customer segmentation (K-Means / Bisecting K-Means / RFM), next-period purchase prediction, implicit ALS recommendation evaluated overall and per segment, FP-Growth bundles, and a scalability study.

## Repository layout

| Path | Content |
|---|---|
| `notebooks/segment_aware_recommender_pyspark.ipynb` | The full pipeline (run top to bottom on Google Colab) |
| `notebooks/segment_aware_recommender_pyspark_submission.ipynb` | Record of the last full run with its outputs. It uses the earlier version of the evaluation |
| `paper/main.tex`, `paper/main_concise.tex` | The paper in LaTeX: full version (20 pages) and concise version (12 pages), with `figures/` and the compiled PDFs |
| `results/2019-Oct+2019-Nov+2019-Dec_pct5/` | Tables and figures of that run (Oct-Dec 2019, 5% user sample); the paper's numbers come from here |
| `results/README.md` | Notes on the run, and the evidence for the December catalog re-labelling that the pipeline corrects |
| `docs/` | Course requirements and paper template, project blueprint (business questions) and paper outline |

## Running the notebook (Google Colab)

1. Open the notebook in Colab (High-RAM runtime if available).
2. In the configuration cell choose `MONTHS` (default Oct-Dec 2019) and `USER_SAMPLE_PCT` (default 5).
3. Run all cells. Each month is downloaded automatically from REES46, sampled by user, stored as small parquet on your Google Drive (`MyDrive/ecom/`), and the raw file is deleted. Later sessions reuse the Drive copy, so the slow step happens once per month.
4. Results (CSV tables, figures, `run_info.json`) are written to `MyDrive/ecom/results/<run tag>/`.

Do not upload the raw dataset to Drive or to this repository (about 18 GB compressed for seven months).

## Status

The working notebook contains a corrected evaluation that has **not been run on the real data yet**. The results folder, the submission notebook and the numbers in the paper still come from the previous run; the numbers that the corrections affect are printed in red in the paper. What changed:

- **Discovery setting:** already-seen products are removed from the ground truth as well as from the lists, products without earlier events are removed from the ground truth, and only users with an eligible purchase are scored. The seen-item history no longer depends on the event weights.
- **Classifier:** trained one time window earlier than it is tested; the best model is chosen by cross-validation.
- **No future information:** category labels that feed a model come only from the events before its cutoff.
- **Session funnel:** respects the order of events.
- **New in the tables:** a "recent interactions" baseline, catalog coverage per segment, and the users and purchases behind each evaluation (`evaluation_populations.csv`).

`paper/AFTER_RERUN.md` lists what to update after the next run.

## Working together

- Keep notebook outputs cleared before committing (`Edit > Clear all outputs`) to keep diffs readable.
- `results/` holds the last full run only. Add a new sub-folder per new run instead of overwriting; the paper's numbers must keep matching the folder it cites.
- To compile the paper: upload `paper/` to Overleaf (main file `main.tex` or `main_concise.tex`, pdfLaTeX), or run `pdflatex` twice. Details in `paper/README.md`.
- Change one experiment knob at a time and record it as a row of the iteration table in the paper.

## Data

REES46 "eCommerce behavior data from multi-category store", https://rees46.com/en/open-cdp. Check the dataset page for the license and the citation to use.
