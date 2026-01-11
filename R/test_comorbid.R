# Test de bases de comorbilidades
setwd("D:/01_PROYECTOS/PROY_BBDD_SINTETICAS")
library(ciecl)

cat("=== Test Bases Comorbilidades ===\n\n")

# Test Charlson
df <- read.csv("data/output/15_comorbid_charlson.csv")
r <- cie_comorbid(df, id = "id", code = "diag", map = "charlson")
cat("15_charlson:   ", nrow(r), "pacientes | scores:", min(r$score_charlson), "-", max(r$score_charlson), "\n")

# Test Elixhauser (no tiene score, contamos categorias)
df <- read.csv("data/output/16_comorbid_elixhauser.csv")
r <- cie_comorbid(df, id = "id", code = "diag", map = "elixhauser")
n_cats <- rowSums(r[, -1])
cat("16_elixhauser: ", nrow(r), "pacientes | categorias:", min(n_cats), "-", max(n_cats), "\n")

# Test Mixto
df <- read.csv("data/output/17_comorbid_mixto.csv")
r <- cie_comorbid(df, id = "id", code = "diag", map = "charlson")
cat("17_mixto:      ", nrow(r), "pacientes | scores:", min(r$score_charlson), "-", max(r$score_charlson), "\n")

cat("\n=== Tests OK ===\n")
