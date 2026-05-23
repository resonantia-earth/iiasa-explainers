# ═════════════════════════════════════════════════════════════════════════════
# tabshiftr: building the Mongolia schema
# ═════════════════════════════════════════════════════════════════════════════

library(tabshiftr)
library(dplyr)

# ── Read the file as R sees it ───────────────────────────────────────────────
input <- readRDS(paste0(getwd(), "/data/example.rds"))$mongolia

View(input)

#   1. Total row at the top (col 1)
#   2. sub-regions encoded via indentation in col 2
#   3. a regional Total in col 2
#   4. aimag names carry leading whitespace in col 2
#   5. years across the top, in row 2 (not as column names)
#   6. decimal commas
#   7. empty cells AND "NA" both mean missing
#   8. values in thousands (from the metadata at the bottom)
#   9: country is absent from the source — supplied as a constant

# ── Build the schema, one line per problem ───────────────────────────────────

# filter the Total row in column 1
schema_nso <-
  setFilter(rows = .find(pattern = "^Total$", col = 1, invert = TRUE))

# filter the regional Total in column 2
schema_nso <- schema_nso |>
  setFilter(rows = .find(pattern = "^Total$", col = 2, invert = TRUE))

# filter indented sub-regions (indentation encodes hierarchy)
schema_nso <- schema_nso |>
  setFilter(rows = .find(pattern = "^    \\S", col = 2, invert = TRUE)) # 4

# formatting: missing values and decimal comma
schema_nso <- schema_nso |>
  setFormat(na_values = c("", "NA"), decimal = ",")

# first IDs: animal (cell) and country (constant)
schema_nso <- schema_nso |>
  setIDVar(name = "animal", columns = 1) |>
  setIDVar(name = "ADM0",   value = "Mongolia")

# region ID with text cleaning via `split` regex capture group
schema_nso <- schema_nso |>
  setIDVar(name = "ADM1", columns = 2, split = "^            (\\S.*?)\\s*$") # 12

# year as a header ID (lives in row 2, across many columns)
schema_nso <- schema_nso |>
  setIDVar(name = "year", columns = .find(fun = is.numeric, row = 2), rows = 2)

# method as a constant
schema_nso <- schema_nso |>
  setIDVar(name = "method", value = "census")

# the observed values; factor = 1000 converts thousands -> head counts
schema_nso <- schema_nso |>
  setObsVar(name = "heads",
            columns = .find(fun = is.numeric, row = 2),
            factor  = 1000)

# Run the full schema on the real file — the payoff.
reorganise(input, schema_nso)
