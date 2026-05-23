# ═════════════════════════════════════════════════════════════════════════════
# arealDB: building the Mongolia database
# ═════════════════════════════════════════════════════════════════════════════

library(arealDB)
library(tabshiftr)
library(lubridate)

# ── input files ──────────────────────────────────────────────────────────────
# 
# In the working directory:
#   UNSD — Methodology.csv     — territory vocabulary (gazetteer)
#   livestock.csv              — concept vocabularies
#   gadm41_MNG.gpkg            — boundaries
#   NUMBER OF LIVESTOCK...xlsx — thematic data

# ── initialise the database ──────────────────────────────────────────────────

adb_init(
  root = paste0(getwd(), "/data/_censusDB"),
  version = "0.1.0",
  licence = "CC-BY-4.0",
  author = list(cre = "Steffen Ehrmann"), 
  level = c("ADM0", "ADM1")
)

# ── register + normalise the vocabularies (MUST be first) ────────────────────

regDataseries(name          = "unsd",
              description   = "United Nations Statistics Division — M49 geoscheme",
              homepage      = "https://unstats.un.org/unsd/methodology/m49/",
              version       = "2024",
              licence_link  = "https://www.un.org/en/about-us/terms-of-use")

regDataseries(name          = "gpw",
              description   = "GPW livestock",
              homepage      = "https://github.com/wri/global-pasture-watch",
              version       = "2.0.0",
              licence_link  = "https://creativecommons.org/licenses/by-sa/4.0/")

schema_gazetteer_unsd <-
  setIDVar(name = "global", columns = 2) |>
  setIDVar(name = "region", columns = 4) |>
  setIDVar(name = "sub_region", columns = 6) |>
  setObsVar(name = "ADM0", columns = 9, type = "character")

schema_commodity_onto <-
  setIDVar(name = "class", columns = 2) |>
  setIDVar(name = "parent_label", columns = 3) |>
  setObsVar(name = "label", columns = 1, type = "character") |>
  setObsVar(name = "description", columns = 4, type = "character")

regVocabulary(name          = "gazetteer",
              vSeries       = "unsd",
              description   = "UN M49 geoscheme",
              schema        = schema_gazetteer_unsd,
              archive       = "UNSD — Methodology.csv",
              archiveLink   = "https://unstats.un.org/unsd/methodology/m49/overview/",
              downloadDate  = "2024-01-01",
              version       = "2024",
              licence_link  = "https://www.un.org/en/about-us/terms-of-use",
              overwrite     = TRUE)

regVocabulary(name          = "animal",
              vSeries       = "gpw",
              description   = "livestock commodity vocabulary derived from the LUCKINet land use ontology",
              schema        = schema_commodity_onto,
              archive       = "livestock.csv",
              archiveLink   = "https://zenodo.org/records/10867511",
              downloadDate  = "2024-03-27",
              version       = "2.0.0",
              licence_link  = "https://creativecommons.org/licenses/by-sa/4.0/",
              overwrite     = TRUE)

adb_inventory()

normVocabulary()

adb_inventory(type = "vocabularies")

# ── register the geometries (ADM0 only, then ADM0+ADM1) ──────────────────────

regDataseries(name          = "gadm",
              description   = "GADM database of Global Administrative Areas",
              homepage      = "https://gadm.org",
              version       = "4.1",
              licence_link  = "https://gadm.org/license.html")

regGeometry(ADM0            = "Mongolia",
            gSeries         = "gadm",
            match           = list(ADM0 = "COUNTRY"),
            archive         = "gadm41_MNG.gpkg",
            archiveLink     = "https://geodata.ucdavis.edu/gadm/gadm4.1/gpkg/gadm41_MNG.gpkg",
            downloadDate    = ymd("2026-05-04"),
            updateFrequency = "asNeeded")

regGeometry(ADM0            = "Mongolia",
            gSeries         = "gadm",
            match           = list(ADM0 = "COUNTRY", ADM1 = "NAME_1"),
            archive         = "gadm41_MNG.gpkg",
            archiveLink     = "https://geodata.ucdavis.edu/gadm/gadm4.1/gpkg/gadm41_MNG.gpkg",
            downloadDate    = ymd("2026-05-04"),
            updateFrequency = "asNeeded")

adb_inventory(type = "geometries")

# ── normalise the geometries (match_builder may open) ────────────────────────
normGeometry(pattern = "Mongolia.*gadm")

# ── register the table ───────────────────────────────────────────────────────
regDataseries(name          = "nso",
              description   = "National Statistics Office of Mongolia",
              homepage      = "https://www.1212.mn/en",
              version       = "2026.04",
              licence_link  = "https://www.1212.mn/en/about-us")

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

regTable(ADM0               = "Mongolia",
         match              = "ADM1",
         subset             = "alllivestock",  
         dSeries            = "nso",
         gSeries            = "gadm",
         schema             = schema_nso,
         begin              = 1989,
         end                = 2024,
         archive            = "NUMBER OF LIVESTOCK, by type of livestock, aimags and the Capital, and by year_2026-05-05_0003.xlsx",
         archiveLink        = "https://www.1212.mn/en/statcate/table-view/Regional%20development/Livestock/DT_NSO_1001_109V1.px",
         downloadDate       = ymd("2026-05-04"),
         updateFrequency    = "annually",
         metadataPath       = "unknown",
         metadataLink       = "https://www.1212.mn/en/data-base/meta-data/questionnaire/24068263",
         overwrite          = TRUE)

adb_diagnose()

# ── normalise the table ──────────────────────────────────────────────────────
normTable(pattern = "Mongolia.*nso")

# ── status and metadata ──────────────────────────────────────────────────────

adb_metadata()

stage3_geom <- sf::st_read(dsn = paste0(getwd(), "/data/_censusDB/geometries/stage3/Mongolia.gpkg"), layer = "ADM1")
stage3_geom
plot(stage3_geom)

stage3_table <- arrow::read_parquet(file = paste0(getwd(), "/data/_censusDB/tables/stage3/Mongolia.parquet"))
View(stage3_table)

# ── lifecycle and sharing ────────────────────────────────────────────────────

adb_backup()
# adb_restore() reverses a backup

adb_archive(outPath = paste0(getwd(), "/data"), compress = TRUE)

