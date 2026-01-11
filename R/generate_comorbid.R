# Generador de bases sinteticas para comorbilidades Charlson/Elixhauser
# Proyecto: PROY_BBDD_SINTETICAS
# Uso: source("R/generate_comorbid.R")

set.seed(42)

# Codigos CIE-10 por categoria Charlson (Quan adaptation)
charlson_codes <- list(
  mi = c("I21.0", "I21.1", "I21.2", "I21.3", "I21.4", "I21.9", "I22.0", "I22.1", "I22.8", "I22.9", "I25.2"),
  chf = c("I50.0", "I50.1", "I50.9", "I11.0", "I13.0", "I13.2"),
  pvd = c("I70.0", "I70.1", "I70.2", "I71.0", "I71.1", "I71.2", "I71.3", "I71.4", "I73.9", "I77.1"),
  cevd = c("G45.0", "G45.1", "G45.2", "G45.8", "G45.9", "I60.0", "I61.0", "I63.0", "I63.1", "I63.2"),
  dementia = c("F00.0", "F00.1", "F00.2", "F01.0", "F01.1", "F02.0", "F03", "G30.0", "G30.1", "G30.8"),
  copd = c("J40", "J41.0", "J41.1", "J42", "J43.0", "J43.1", "J43.9", "J44.0", "J44.1", "J44.9"),
  rheumd = c("M05.0", "M05.1", "M05.2", "M06.0", "M06.1", "M32.0", "M33.0", "M34.0"),
  pud = c("K25.0", "K25.1", "K25.2", "K26.0", "K26.1", "K27.0", "K28.0"),
  mld = c("K70.0", "K70.1", "K70.2", "K70.3", "K73.0", "K74.0", "K74.1", "K74.2"),
  diab_nc = c("E10.0", "E10.1", "E10.9", "E11.0", "E11.1", "E11.9", "E13.0", "E14.0"),
  diab_c = c("E10.2", "E10.3", "E10.4", "E10.5", "E11.2", "E11.3", "E11.4", "E11.5"),
  hp = c("G81.0", "G81.1", "G81.9", "G82.0", "G82.1", "G82.2"),
  rend = c("N18.1", "N18.2", "N18.3", "N18.4", "N18.5", "N18.9", "N19"),
  cancer = c("C18.0", "C18.1", "C34.0", "C34.1", "C50.0", "C50.1", "C61", "C67.0", "C71.0", "C73"),
  msld = c("K72.0", "K72.1", "K76.6", "K76.7"),
  metacanc = c("C77.0", "C78.0", "C78.1", "C79.0", "C79.1", "C80.0"),
  aids = c("B20", "B21", "B22", "B23", "B24")
)

# Codigos adicionales Elixhauser (no en Charlson)
elixhauser_extra <- list(
  arrhythmia = c("I44.1", "I44.2", "I44.3", "I45.6", "I47.0", "I47.1", "I48.0", "I49.0"),
  valvular = c("I05.0", "I05.1", "I06.0", "I07.0", "I08.0", "I34.0", "I35.0", "I36.0"),
  pcd = c("I26.0", "I26.9", "I27.0", "I27.1", "I27.8", "I27.9"),
  htn_unc = c("I10", "I11.9", "I12.9", "I13.9"),
  htn_c = c("I11.0", "I12.0", "I13.0", "I13.1"),
  paralysis = c("G04.1", "G80.0", "G81.0", "G82.0", "G83.0"),
  neuro = c("G10", "G11.0", "G12.0", "G20", "G21.0", "G35", "G40.0", "G41.0"),
  pulm = c("J40", "J41.0", "J43.0", "J44.0", "J45.0", "J47"),
  hypothyroid = c("E00.0", "E01.0", "E02", "E03.0", "E03.1"),
  coag = c("D65", "D66", "D67", "D68.0", "D68.1", "D68.2"),
  obesity = c("E66.0", "E66.1", "E66.2", "E66.8", "E66.9"),
  wloss = c("E40", "E41", "E42", "E43", "E44.0", "E45", "E46"),
  fe_lytes = c("E22.2", "E86", "E87.0", "E87.1", "E87.2", "E87.6"),
  bla = c("D50.0", "D50.1", "D50.8", "D50.9"),
  da = c("D51.0", "D52.0", "D53.0"),
  alcohol = c("F10.0", "F10.1", "F10.2", "F10.3", "F10.4", "F10.5"),
  drug = c("F11.0", "F11.1", "F12.0", "F13.0", "F14.0", "F15.0", "F16.0"),
  psychoses = c("F20.0", "F20.1", "F22.0", "F23.0", "F24", "F25.0"),
  depression = c("F32.0", "F32.1", "F32.2", "F33.0", "F33.1", "F34.1")
)

# Funcion para generar paciente con comorbilidades
generate_patient <- function(id, categories, all_codes, n_codes = NULL) {
  if (is.null(n_codes)) n_codes <- sample(1:8, 1)
  selected_cats <- sample(names(categories), min(n_codes, length(categories)))
  codes <- unlist(lapply(selected_cats, function(cat) {
    sample(categories[[cat]], min(2, length(categories[[cat]])))
  }))
  codes <- unique(codes)[1:min(n_codes, length(unique(codes)))]
  data.frame(id = id, diag = codes, stringsAsFactors = FALSE)
}

# 15. Base Charlson: 500 pacientes
cat("Generando 15_comorbid_charlson.csv...\n")
charlson_df <- do.call(rbind, lapply(1:500, function(i) {
  generate_patient(i, charlson_codes, n_codes = sample(2:6, 1))
}))
write.csv(charlson_df, "data/output/15_comorbid_charlson.csv", row.names = FALSE)
cat("  Filas:", nrow(charlson_df), "| Pacientes: 500\n")

# 16. Base Elixhauser: 500 pacientes (Charlson + extras)
cat("Generando 16_comorbid_elixhauser.csv...\n")
all_elix <- c(charlson_codes, elixhauser_extra)
elixhauser_df <- do.call(rbind, lapply(1:500, function(i) {
  generate_patient(i, all_elix, n_codes = sample(3:10, 1))
}))
write.csv(elixhauser_df, "data/output/16_comorbid_elixhauser.csv", row.names = FALSE)
cat("  Filas:", nrow(elixhauser_df), "| Pacientes: 500\n")

# 17. Base Mixta (edge cases): 200 pacientes
cat("Generando 17_comorbid_mixto.csv...\n")
mixto_list <- list()

# 50 pacientes normales
for (i in 1:50) {
  mixto_list[[length(mixto_list) + 1]] <- generate_patient(i, charlson_codes, n_codes = sample(1:4, 1))
}

# 50 pacientes con NA
for (i in 51:100) {
  df <- generate_patient(i, charlson_codes, n_codes = 3)
  df$diag[sample(1:nrow(df), 1)] <- NA
  mixto_list[[length(mixto_list) + 1]] <- df
}

# 50 pacientes con codigos invalidos mezclados
invalid_codes <- c("X99.9", "Z99.X", "AAA", "", "INVALIDO")
for (i in 101:150) {
  df <- generate_patient(i, charlson_codes, n_codes = 3)
  df <- rbind(df, data.frame(id = i, diag = sample(invalid_codes, 1)))
  mixto_list[[length(mixto_list) + 1]] <- df
}

# 50 pacientes con un solo codigo
for (i in 151:200) {
  code <- sample(unlist(charlson_codes), 1)
  mixto_list[[length(mixto_list) + 1]] <- data.frame(id = i, diag = code)
}

mixto_df <- do.call(rbind, mixto_list)
write.csv(mixto_df, "data/output/17_comorbid_mixto.csv", row.names = FALSE)
cat("  Filas:", nrow(mixto_df), "| Pacientes: 200\n")

cat("\nBases generadas exitosamente.\n")
