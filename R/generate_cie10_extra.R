# Bases adicionales CIE-10 - Casos edge y enfermedades raras
# Complementa generate_cie10.R con 4 bases mas

library(data.table)
set.seed(123)

N <- 500000L
OUT_DIR <- "data/output"

# Codigos enfermedades raras (huerfanas) - poco frecuentes
cie10_raras <- c(
  # Metabolicas raras
  "E75.0", "E75.1", "E75.2", "E75.3", "E75.4", "E75.5",  # Esfingolipidosis
  "E76.0", "E76.1", "E76.2", "E76.3",  # Mucopolisacaridosis
  "E77.0", "E77.1",  # Glucoproteinosis
  "E70.0", "E70.1", "E70.2",  # Fenilcetonuria, albinismo
  "E71.0", "E71.1", "E71.2", "E71.3",  # Aminoacidos ramificados
  "E72.0", "E72.1", "E72.2", "E72.3",  # Otros aminoacidos
  "E74.0", "E74.1", "E74.2", "E74.3", "E74.4",  # Glucogenosis
  "E83.0", "E83.1",  # Wilson, hemocromatosis
  # Neuromusculares raras
 "G12.0", "G12.1", "G12.2",  # Atrofia muscular espinal
  "G60.0", "G60.1", "G60.2",  # Charcot-Marie-Tooth
  "G71.0", "G71.1", "G71.2", "G71.3",  # Distrofias musculares
  "G11.0", "G11.1", "G11.2", "G11.3", "G11.4",  # Ataxias hereditarias
  "G10",  # Huntington
  "G31.8",  # Otras degenerativas
  # Hematologicas raras
  "D55.0", "D55.1", "D55.2",  # Anemias enzimaticas
  "D56.0", "D56.1", "D56.2", "D56.3",  # Talasemias
  "D57.0", "D57.1", "D57.2",  # Drepanocitosis
  "D58.0", "D58.1", "D58.2",  # Esferocitosis
  "D59.5",  # Hemoglobinuria paroxistica
  "D61.0",  # Anemia aplasica constitucional
  "D66", "D67",  # Hemofilia A y B
  "D68.0", "D68.1", "D68.2",  # Von Willebrand, otros
  # Inmunologicas raras
  "D80.0", "D80.1", "D80.2",  # Inmunodeficiencias humorales
  "D81.0", "D81.1", "D81.2",  # Inmunodeficiencias combinadas
  "D82.0", "D82.1", "D82.2", "D82.3", "D82.4",  # DiGeorge, Wiskott-Aldrich
  # Congenitas raras
  "Q78.0",  # Osteogenesis imperfecta
  "Q79.6",  # Ehlers-Danlos
  "Q85.0", "Q85.1",  # Neurofibromatosis
  "Q87.0", "Q87.1", "Q87.2", "Q87.3", "Q87.4", "Q87.5",  # Sindromes malformativos
  "Q90.0", "Q90.1", "Q90.2", "Q90.9",  # Down
  "Q91.0", "Q91.1", "Q91.2", "Q91.3",  # Edwards
  "Q92.0", "Q92.1", "Q92.2",  # Otras trisomias
  "Q93.4", "Q93.5",  # Deleciones
  "Q96.0", "Q96.1", "Q96.2",  # Turner
  "Q97.0", "Q97.1", "Q97.2",  # Otras anomalias cromosomicas X
  "Q99.0", "Q99.1", "Q99.2",  # Otras anomalias cromosomicas
  # Otras raras
  "L12.0", "L12.1", "L12.2",  # Penfigo, penfigoide
  "M30.0", "M30.1", "M30.2", "M30.3",  # Poliarteritis, Kawasaki
  "M31.0", "M31.1", "M31.3", "M31.4", "M31.5", "M31.6",  # Vasculitis
  "M32.0", "M32.1", "M32.8", "M32.9",  # Lupus
  "M33.0", "M33.1", "M33.2",  # Dermatomiositis
  "M34.0", "M34.1", "M34.2",  # Esclerosis sistemica
  "M35.0", "M35.1", "M35.2",  # Sjogren, otros
  "E84.0", "E84.1", "E84.8", "E84.9",  # Fibrosis quistica
  "G70.0", "G70.1", "G70.2",  # Miastenia gravis
  "K90.0"  # Celiaca
)

# Funciones auxiliares
gen_id <- function(n) sprintf("PAC%08d", seq_len(n))
gen_fecha <- function(n) as.Date("2020-01-01") + sample(0:1460, n, replace = TRUE)

# Prefijos y sufijos reales encontrados en bases clinicas
prefijos <- c("CIE:", "CIE10:", "ICD:", "ICD10:", "DX:", "Dx:", "COD:", "cod:",
              "CIE-10:", "icd10-", "dx-", "#", "*", ">>", "- ", "> ", "")
sufijos <- c("-confirmado", "-probable", "-sospecha", " (conf)", " (prob)",
             " [P]", " [C]", " [S]", "-def", "-prov", " ?", "?", "*", "",
             " - principal", " - secundario", "(1)", "(2)")

message("Generando 4 bases adicionales CIE-10...")

# ============================================================================
# BASE 11: NA y valores vacios (critico para R)
# ============================================================================
message("\n[11/14] Generando: 11_na_vacios.csv")

# Distribucion realista de missing data
prop_na <- 0.15
prop_vacio <- 0.10
prop_espacios <- 0.05
prop_null_text <- 0.05
prop_valid <- 1 - prop_na - prop_vacio - prop_espacios - prop_null_text

cie10_base <- c(
  "E11.9", "I10", "J18.9", "I25.9", "I50.9", "J44.9", "N18.9", "I21.9",
  "E78.0", "K21.0", "M54.5", "F32.9", "G47.3", "I48.9", "Z96.6"
)

n_na <- as.integer(N * prop_na)
n_vacio <- as.integer(N * prop_vacio)
n_espacios <- as.integer(N * prop_espacios)
n_null_text <- as.integer(N * prop_null_text)
n_valid <- N - n_na - n_vacio - n_espacios - n_null_text

codigos <- c(
  rep(NA_character_, n_na),
  rep("", n_vacio),
  rep(" ", n_espacios %/% 2),
  rep("  ", n_espacios - n_espacios %/% 2),
  rep("NULL", n_null_text %/% 4),
  rep("null", n_null_text %/% 4),
  rep("NA", n_null_text %/% 4),
  rep("N/A", n_null_text - 3 * (n_null_text %/% 4)),
  sample(cie10_base, n_valid, replace = TRUE)
)

tipo_error <- c(
  rep("NA", n_na),
  rep("vacio", n_vacio),
  rep("solo_espacios", n_espacios),
  rep("texto_null", n_null_text),
  rep("valido", n_valid)
)

idx <- sample(N)
dt11 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = codigos[idx],
  tipo_error = tipo_error[idx]
)
fwrite(dt11, file.path(OUT_DIR, "11_na_vacios.csv"), na = "NA")
rm(dt11, codigos, tipo_error, idx); gc()

# ============================================================================
# BASE 12: Enfermedades raras (codigos huerfanos)
# ============================================================================
message("[12/14] Generando: 12_enfermedades_raras.csv")

dt12 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = sample(cie10_raras, N, replace = TRUE),
  tipo_error = "raro"
)
fwrite(dt12, file.path(OUT_DIR, "12_enfermedades_raras.csv"))
rm(dt12); gc()

# ============================================================================
# BASE 13: Case mixto y variaciones de formato
# ============================================================================
message("[13/14] Generando: 13_case_mixto.csv")

cie10_sample <- c(
  "E11.0", "I10", "J18.9", "A00.0", "B20", "C50.9", "D50.9", "F32.9",
  "G20", "H25.9", "K21.0", "L40.0", "M54.5", "N39.0", "O80", "R50.9", "Z00.0"
)

# Funciones de transformacion case
case_lower <- function(x) tolower(x)
case_upper <- function(x) toupper(x)
case_title <- function(x) paste0(toupper(substr(x, 1, 1)), tolower(substr(x, 2, nchar(x))))
case_random <- function(x) {
  sapply(x, function(s) {
    chars <- strsplit(s, "")[[1]]
    paste0(sapply(chars, function(c) if(runif(1) > 0.5) toupper(c) else tolower(c)), collapse = "")
  })
}
# O como 0, l como 1
case_leet <- function(x) {
  x <- gsub("O", "0", x)
  x <- gsub("o", "0", x)
  x <- gsub("l", "1", x)
  x <- gsub("I", "1", x)
  x
}

n_per_type <- N %/% 6L
tipos_case <- c(
  rep("lower", n_per_type),
  rep("upper", n_per_type),
  rep("title", n_per_type),
  rep("random", n_per_type),
  rep("leet", n_per_type),
  rep("normal", N - 5L * n_per_type)
)

base_codes <- sample(cie10_sample, N, replace = TRUE)
codigos_case <- character(N)
codigos_case[tipos_case == "lower"] <- case_lower(base_codes[tipos_case == "lower"])
codigos_case[tipos_case == "upper"] <- case_upper(base_codes[tipos_case == "upper"])
codigos_case[tipos_case == "title"] <- case_title(base_codes[tipos_case == "title"])
codigos_case[tipos_case == "random"] <- case_random(base_codes[tipos_case == "random"])
codigos_case[tipos_case == "leet"] <- case_leet(base_codes[tipos_case == "leet"])
codigos_case[tipos_case == "normal"] <- base_codes[tipos_case == "normal"]

idx <- sample(N)
dt13 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = codigos_case[idx],
  tipo_error = tipos_case[idx]
)
fwrite(dt13, file.path(OUT_DIR, "13_case_mixto.csv"))
rm(dt13, codigos_case, tipos_case, base_codes, idx); gc()

# ============================================================================
# BASE 14: Prefijos y sufijos (ruido en datos clinicos reales)
# ============================================================================
message("[14/14] Generando: 14_prefijos_sufijos.csv")

n_per_type <- N %/% 5L
tipos_ruido <- c(
  rep("prefijo", n_per_type),
  rep("sufijo", n_per_type),
  rep("ambos", n_per_type),
  rep("repetido", n_per_type),
  rep("limpio", N - 4L * n_per_type)
)

base_codes <- sample(cie10_sample, N, replace = TRUE)
codigos_ruido <- character(N)

# Solo prefijo
idx_pre <- tipos_ruido == "prefijo"
codigos_ruido[idx_pre] <- paste0(
  sample(prefijos[prefijos != ""], sum(idx_pre), replace = TRUE),
  base_codes[idx_pre]
)

# Solo sufijo
idx_suf <- tipos_ruido == "sufijo"
codigos_ruido[idx_suf] <- paste0(
  base_codes[idx_suf],
  sample(sufijos[sufijos != ""], sum(idx_suf), replace = TRUE)
)

# Ambos
idx_amb <- tipos_ruido == "ambos"
codigos_ruido[idx_amb] <- paste0(
  sample(prefijos[prefijos != ""], sum(idx_amb), replace = TRUE),
  base_codes[idx_amb],
  sample(sufijos[sufijos != ""], sum(idx_amb), replace = TRUE)
)

# Codigo repetido (E11.0E11.0 o E11.0, E11.0)
idx_rep <- tipos_ruido == "repetido"
sep_rep <- sample(c("", ",", ", ", ";", " ", "/"), sum(idx_rep), replace = TRUE)
codigos_ruido[idx_rep] <- paste0(base_codes[idx_rep], sep_rep, base_codes[idx_rep])

# Limpio
idx_lim <- tipos_ruido == "limpio"
codigos_ruido[idx_lim] <- base_codes[idx_lim]

idx <- sample(N)
dt14 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = codigos_ruido[idx],
  tipo_error = tipos_ruido[idx]
)
fwrite(dt14, file.path(OUT_DIR, "14_prefijos_sufijos.csv"))
rm(dt14, codigos_ruido, tipos_ruido, base_codes, idx); gc()

message("\n", strrep("=", 50))
message("COMPLETADO: 4 bases adicionales generadas")
message("Total acumulado: 14 bases, 7,000,000 filas")
message(strrep("=", 50))
