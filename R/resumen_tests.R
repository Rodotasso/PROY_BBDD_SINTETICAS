# Resumen rapido de tests ciecl
library(data.table)
library(ciecl)

OUT <- "data/output"
bases <- list.files(OUT, "\\.csv$", full.names = TRUE)

cat("=== RESUMEN TESTS CIECL ===\n\n")

for (f in bases) {
  dt <- fread(f, nrows = 100)
  m <- dt$codigo_cie10[!is.na(dt$codigo_cie10) & nchar(trimws(dt$codigo_cie10)) > 0]

  if (length(m) > 0) {
    r <- suppressWarnings(cie_lookup(m[1:min(10, length(m))]))
    encontrados <- sum(!is.na(r$descripcion) & r$descripcion != "")
    cat(sprintf("%-30s | %2d/10 encontrados\n", basename(f), encontrados))
  } else {
    cat(sprintf("%-30s | Sin datos validos\n", basename(f)))
  }
  rm(dt, m); gc(verbose = FALSE)
}
