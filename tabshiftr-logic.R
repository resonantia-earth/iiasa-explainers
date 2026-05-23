# ═════════════════════════════════════════════════════════════════════════════
# tabshiftr: the logic
# ═════════════════════════════════════════════════════════════════════════════

library(tabshiftr)
library(tibble)
library(dplyr)


data <- readRDS(paste0(getwd(), "/data/example.rds"))

# ── Simplest case: ID in a cell ──────────────────────────────────────────────
data$simple

schema <- 
  setIDVar(name = "animal", columns = 1) |> 
  setObsVar(name = "heads", columns = 2)

reorganise(input = data$simple, schema = schema)

# ── Add a header-based ID (year across the top) ──────────────────────────────
data$wide

schema <-
  setIDVar(name = "animal", columns = 1) |> 
  setIDVar(name = "year", columns = c(2, 3), rows = 1) |> 
  setObsVar(name = "head", columns = c(2, 3))

reorganise(data$wide, schema)

# ── Add a region (ID in a cell) and a constant (ID as a value) ───────────────
data$full

schema <-
  setIDVar(name = "animal", columns = 1) |> 
  setIDVar(name = "ADM0", value = "Mongolia") |> 
  setIDVar(name = "ADM1", columns = 2) |> 
  setIDVar(name = "year", columns = c(3, 4), rows = 1) |> 
  setObsVar(name = "head", columns = c(3, 4))

reorganise(data$full, schema)

# ── The real Mongolia schema ─────────────────────────────────────────────────
data$mongolia

schema_nso <-
  setFilter(rows = .find(pattern = "^Total$", col = 1, invert = TRUE)) |>
  setFilter(rows = .find(pattern = "^Total$", col = 2, invert = TRUE)) |>
  setFilter(rows = .find(pattern = "^    \\S", col = 2, invert = TRUE)) |>
  setFormat(na_values = c("", "NA"), decimal = ",") |>
  setIDVar(name = "animal", columns = 1) |>
  setIDVar(name = "ADM0", value = "Mongolia") |>
  setIDVar(name = "ADM1", columns = 2, split = "^            (\\S.*?)\\s*$") |>
  setIDVar(name = "year", columns = .find(fun = is.numeric, row = 2), rows = 2) |>
  setIDVar(name = "method", value = "census") |>
  setObsVar(name = "heads", columns = .find(fun = is.numeric, row = 2), factor = 1000)

reorganise(data$mongolia, schema_nso)

