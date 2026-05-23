# iiasa-explainers

Scripts and data for the five-part video series on
[`tabshiftr`](https://cran.r-project.org/package=tabshiftr) and
[`arealDB`](https://cran.r-project.org/package=arealDB) — two R packages
for turning messy real-world tables into clean, harmonised data.

The worked example throughout is the Mongolia livestock census.

## The videos

[Full playlist](https://www.youtube.com/playlist?list=PLfLnsN3Jbcct7xW7oyIUn589V4TYMB1yH)

| # | Video | Code |
|---|---|---|
| 1 | [tabshiftr — logic](https://youtu.be/4Zl8ySirJWM) | [`tabshiftr-logic.R`](tabshiftr-logic.R) · [`.qmd`](tabshiftr-logic.qmd) |
| 2 | [tabshiftr — application](https://youtu.be/-YMoYrdtJ-U) | [`tabshiftr-application.R`](tabshiftr-application.R) · [`.qmd`](tabshiftr-application.qmd) |
| 3 | [arealDB — logic](https://youtu.be/IKg2OehRPYM) | [`arealdb-logic.qmd`](arealdb-logic.qmd) |
| 4 | [arealDB — application](https://youtu.be/qLmHEQXgXok) | [`arealdb-application.R`](arealdb-application.R) · [`arealdb-plotting.R`](arealdb-plotting.R) · [`.qmd`](arealdb-application.qmd) |
| 5 | [arealDB — matchbuilder](https://youtu.be/CCX72ERYAyg) | [`arealdb-matchbuilder.qmd`](arealdb-matchbuilder.qmd) |

Video 3 is conceptual and has no runnable `.R` script — only the `.qmd`
source of the slides.

## Running the scripts

The scripts assume your R working directory is the repo root. The
simplest way is to open the repo in RStudio (or your editor of choice)
and run from there.

```r
# from the repo root:
install.packages(c("tabshiftr", "arealDB", "tibble", "dplyr",
                   "lubridate", "sf", "arrow"))
```

The `arealDB` scripts (4 and 5) build a database under
`data/_censusDB/` — this directory is `.gitignore`d and will be created
on first run. Steps 4 and 5 also invoke an interactive Shiny app
(the matchbuilder) for resolving inconsistent names — expect a browser
window to open the first time you run `normGeometry()` or `normTable()`.

## Data

The `data/` folder bundles the source files used in the videos. They
remain under their original licences — see [`data/README.md`](data/README.md)
for sources and attribution.

## Licence

Code: [MIT](LICENSE). Bundled data: see [`data/README.md`](data/README.md).
