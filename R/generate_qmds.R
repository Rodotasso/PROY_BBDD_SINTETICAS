# Generador automatico de QMDs para cada base
bases <- data.frame(
  num = sprintf("%02d", 1:14),
  nombre = c("codigos_perfectos", "sin_puntos", "minusculas", "con_espacios",
             "truncados", "invalidos", "siglas", "descripciones",
             "typos_descripcion", "mixto", "na_vacios", "enfermedades_raras",
             "case_mixto", "prefijos_sufijos"),
  desc = c("Codigos CIE-10 formato estandar", "Codigos sin punto separador",
           "Codigos en minusculas", "Codigos con espacios extra",
           "Codigos truncados (solo categoria)", "Codigos invalidos/inventados",
           "Siglas medicas (IAM, DM2)", "Descripciones texto libre",
           "Descripciones con errores tipograficos", "Mezcla de todos los tipos",
           "Valores NA y vacios", "Enfermedades raras/huerfanas",
           "Variaciones mayusculas/minusculas", "Prefijos y sufijos en codigos")
)

qmd_template <- '---
title: "Test ciecl: %s"
format: html
execute:
  warning: false
---

```{r setup}
rm(list = ls()); gc()
library(data.table)
library(ciecl)
```

## %s

%s

```{r cargar}
dt <- fread("../data/output/%s_%s.csv")
cat("Filas:", nrow(dt), "| Cols:", ncol(dt))
```

```{r muestra}
head(dt, 10)
```

```{r tipos_error}
table(dt$tipo_error)
```

```{r test_ciecl}
muestra <- dt$codigo_cie10[1:100]
muestra <- muestra[!is.na(muestra) & nchar(trimws(muestra)) > 0]
result <- if (length(muestra) > 0) {
  cie_lookup(muestra[1:min(10, length(muestra))])
} else NULL
if (!is.null(result) && nrow(result) > 0) print(result[, c("codigo", "descripcion")])
```

```{r limpiar}
rm(list = ls()); gc()
```
'

for (i in 1:nrow(bases)) {
  qmd <- sprintf(qmd_template,
                 bases$nombre[i], bases$nombre[i], bases$desc[i],
                 bases$num[i], bases$nombre[i])
  writeLines(qmd, sprintf("qmd/%s_%s.qmd", bases$num[i], bases$nombre[i]))
}
cat("14 QMDs generados en qmd/\n")
