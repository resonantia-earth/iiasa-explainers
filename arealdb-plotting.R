# ═════════════════════════════════════════════════════════════════════════════
# arealDB: ontology and matching terms
# ═════════════════════════════════════════════════════════════════════════════

library(arealDB)
library(dplyr)

# ── attach to an existing database ───────────────────────────────────────────

adb_init(
  root    = paste0(getwd(), "/data/_censusDB"),
  version = "0.1.0",
  licence = "CC-BY-4.0",
  author  = list(cre = "Steffen Ehrmann"), 
  level   = c("ADM0", "ADM1")
)

# ── inventory and metadata ───────────────────────────────────────────────────


# ── the query (the payoff) ───────────────────────────────────────────────────

result <- adb_query(
  territory = list(ADM0 = "Mongolia"),
  variable  = "heads",
  year      = 2020
)
names(result)
View(result$tab)
View(result$meta)

toPlot <- left_join(result$geom, result$tab, by = "gazID") |> 
  select(horse, cattle, camel, sheep, goat)
plot(toPlot)

# ── Bthe ontology ────────────────────────────────────────────────────────────

adb_ontology(vocabulary = "gazetteer")

adb_ontology(class == "ADM1", vocabulary = "gazetteer") |> 
  View()

adb_query(
  territory = list(ADM0 = "Mongolia",
                   ADM1 = c("Arhangay", "Bayan-Ölgiy")),
  variable  = "heads",
  year      = 2018:2022
)

# ── translations (per-dataseries label mappings) ─────────────────────────────

adb_translations(vocabulary = "gazetteer", dataseries = "nso")

# ── diagnose ─────────────────────────────────────────────────────────────────



# ── example databases (for teaching / testing) ───────────────────────────────

adb_example(path = tempdir(), until = "normTable") # arealDB:::.adb_state$path
