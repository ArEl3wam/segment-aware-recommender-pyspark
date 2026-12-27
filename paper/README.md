# Paper (LaTeX)

`main.tex` is the full CMP735 paper (19 pages); `main_concise.tex` is a shorter version (11 pages; fewer tables and figures, same numbers). Compiled PDFs: `CMP735_D_A_Project.pdf` and `CMP735_D_A_Project_Concise.pdf` (template layout: A4, Times 13 pt, 1.5 spacing, sections 1-5 + references).
All numbers come from the results of the 3-month run (Oct-Dec 2019, 5% user sample).

## Build
- **Overleaf:** upload this folder (`main.tex` + `figures/`), main file `main.tex`, compiler pdfLaTeX.
- **Local:** `pdflatex main.tex` twice (needs a TeX distribution, e.g. MiKTeX or TeX Live).

## Editing
- Figures live in `figures/` and are drawn from the CSV files of the final run.
- `AFTER_RERUN.md` lists the text and numbers to update after the next run of the notebook.
