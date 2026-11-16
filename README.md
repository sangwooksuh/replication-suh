# Stat 5200 Replication Project

This repository contains the replication of main results from _The impact of the General Data Protection
Regulation (GDPR) on online tracking_ by Miller et al., 2026.


## References

Miller, K. M., Lukic, K., & Skiera, B. (2026). The impact of the General Data Protection
Regulation (GDPR) on online tracking. _International Journal of Research in Marketing_, 43(1),
48–70. [DOI](https://doi.org/10.1016/j.ijresmar.2025.03.002). [Github](https://github.com/karlolukic/impact-of-GDPR-on-online-tracking).

## Scope and implementation

The replication covers Table 9 and all four panels of Figure 5. Before/after means and monthly trends provide context. Identification diagnostics add the authors' monthly event-study specification (Figure 8), a publisher-clustered joint pre-trend test, and the three location-specific comparisons in Table 19. Other appendix robustness analyses are excluded.

`code/replication.Rmd` is a step-by-step implementation, following the labs. The report first fits OLS with publisher/month indicators, then derives the within estimator and manually calculates the two-way clustered variance. A transparent function repeats those same steps for each Figure 5 outcome or subsample.

The analysis takes the authors' final panel and classifications as given. See [data/README.md](data/README.md) for the source commit, checksum, variable definitions, and sample-selection limitations.

## Files

- [code/replication.Rmd](code/replication.Rmd): complete analysis and report source
- [report/report.pdf](report/report.pdf): compiled report with code, results, and interpretation
- [code/render.R](code/render.R): command-line rendering entry point
- [data/global_sites_trackers_panel_balanced.rds](data/global_sites_trackers_panel_balanced.rds): supplied analysis panel
- [output/figure5.pdf](output/figure5.pdf): standalone four-panel coefficient plot
- [output/event_study.pdf](output/event_study.pdf): monthly coefficients with publisher-clustered intervals
- [data/eu_us_sites_trackers_panel.rds](data/eu_us_sites_trackers_panel.rds): publisher/user-location panel for the spillover comparisons
- `output/*.csv`: descriptive statistics, Table 9, all 30 Figure 5 rows, published-value comparisons, event-study results, the pre-trend test, and location-specific comparisons
- `output/validation.txt`: numerical check results
- `output/session_info.txt`: R and package versions used in the run

## Reproduce

Install R, Pandoc (included with RStudio), and a LaTeX distribution with `pdflatex` (e.g., MacTeX or TinyTeX). The only non-base R packages required are for rendering:

```r
install.packages(c("rmarkdown", "knitr"))
```

From the repository root, run:

```sh
Rscript --vanilla code/render.R
```

Alternatively, open `code/replication.Rmd` in RStudio and Knit to PDF. Both the render script and RStudio Knit write `report/report.pdf`. The Rmd uses paths relative to its `code` directory. The rendering script detects RStudio's bundled Pandoc on macOS if command-line R cannot find it. No original author checkout, internet access, or additional data download is needed after dependencies are installed.

## Presentation

The Beamer presentation has 12 slides, covering the research questions, DiD design and identification diagnostics, and comparisons with the paper. Rebuild it from the saved analysis outputs with:

```sh
Rscript --vanilla code/presentation/build.R
```

- `code/presentation/slides.tex`: editable Beamer source
- `code/presentation/prepare_slides.R`: base R preparation of figures, comparison tables, and numerical macros from the exported CSVs
- `code/presentation/build.R`: preparation and two-pass LaTeX compilation, with an overflow check
- `output/presentation/`: generated figures and LaTeX fragments, plus input checksums
- `report/presentation.pdf`: compiled slides

The build needs base R and a LaTeX distribution with Beamer. It does not re-estimate models. It draws the stacked monthly-trend and event-study plots from `output/monthly_trends.csv` and `output/event_study.csv`, and readable subsets of Figure 5 from `output/figure5.csv`. To update the analysis and then the slides, run `code/render.R` before `code/presentation/build.R`. LaTeX auxiliary files stay in a temporary directory. The personal speaking script is kept outside this repository.

## Verification and reporting conventions

- Check panel dimensions, unique keys, treatment stability, and the May 2018 cutoff.
- Compare manually calculated baseline OLS and residuals with dummy-variable `lm`.
- Verify all Table 9 numerical entries at the paper's reported precision.
- Verify the 11 Figure 5 coefficients and confidence intervals stated numerically in Section 5.2.4 of the paper.
- Independently fit dummy-variable OLS for all 30 Figure 5 rows and compare coefficients to the within-estimator implementation.
- Use the authors' two-way clustering adjustment, with `G = min(number of publishers, number of months)` and the fixed effects excluded from the parameter-count correction because they are nested in the clustering dimensions.
- Retain the original conventions: Table 9 uses a Student-t confidence interval; Figure 5 uses 1.96 times the standard error. P-values use Student-t with `G - 1` degrees of freedom.
- Report the observed non-news sample as 265 publishers / 8,480 observations. The original Figure 5 footnote gives 198 / 6,328, but its coefficient is recovered with the supplied 265-publisher subsample.

The model scope, data, and inference conventions are drawn from the authors' materials; the estimation and plotting code are independently implemented for this project.

## Identification diagnostics and inference limits

The monthly event study omits April 2018 and independently estimates the 31 treatment-month interactions. Its coefficients are checked against both dummy-variable OLS and changes in treated-control monthly means.

The raw publisher-and-month clustered covariance matrix for this saturated specification is indefinite, with negative diagonal entries. Its diagnostic and both covariance matrices are exported. The report does not use an unstable inverse of an eigenvalue-repaired covariance for the joint pre-trend test. Instead, the event-study plot and the added joint test explicitly use publisher-clustered inference, with an F(11, 293) reference distribution for the test. This departure from the authors' event-study inference assumes independent publishers after accounting for month effects. The publisher covariance is independently verified using the covariance of publisher-level outcome changes relative to April 2018.

The location-specific comparisons reproduce the authors' Table 19 specification: publisher-location-instance and month fixed effects, two-way clustering at those dimensions, and t(20) intervals. The location panel has just one pre-treatment month (April 2018), so it cannot support its own pre-trend test. Its supplied classifications contain 66 EU and 228 non-EU publishers; these are preserved rather than overwritten using the main panel's 67/227 classification.

These checks provide evidence relevant to parallel trends and SUTVA; they do not establish either assumption. In particular, pre-trend evidence is conditional on the authors' sample selection, and the location comparisons cannot rule out global changes affecting the control group.
