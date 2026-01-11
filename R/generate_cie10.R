# Generador de bases sinteticas CIE-10 para testing ciecl
# 10 bases x 500k filas con diferentes tipos de errores

library(data.table)
set.seed(42)

N <- 500000L
OUT_DIR <- "data/output"
dir.create(OUT_DIR, recursive = TRUE, showWarnings = FALSE)

# Codigos CIE-10 reales (muestra representativa)
cie10_validos <- c(
  # Infecciosas (A00-B99)
  "A00.0", "A01.0", "A02.0", "A09.0", "A15.0", "A16.0", "A41.9", "B15.0", "B16.0", "B17.1", "B18.1", "B20",
  # Neoplasias (C00-D49)
  "C18.9", "C34.9", "C50.9", "C61", "C67.9", "C73", "C91.0", "D50.9",
  # Sangre (D50-D89)
  "D64.9", "D69.6",
  # Endocrinas (E00-E89)
  "E10.9", "E11.0", "E11.9", "E13.9", "E14.9", "E66.9", "E78.0", "E78.5", "E87.6",
  # Mentales (F00-F99)
  "F10.2", "F20.0", "F32.9", "F33.0", "F41.1",
  # Nerviosas (G00-G99)
  "G20", "G30.9", "G35", "G40.9", "G43.9", "G47.3",
  # Ojos/Oidos (H00-H95)
  "H25.9", "H40.1", "H90.3",
  # Circulatorias (I00-I99)
  "I10", "I11.9", "I20.0", "I21.0", "I21.9", "I25.1", "I25.9", "I48.9", "I50.9", "I63.9", "I64", "I70.9", "I80.2",
  # Respiratorias (J00-J99)
  "J06.9", "J15.9", "J18.9", "J20.9", "J44.1", "J44.9", "J45.9", "J96.0",
  # Digestivas (K00-K95)
  "K21.0", "K25.9", "K29.7", "K35.8", "K40.9", "K50.9", "K51.9", "K70.3", "K74.6", "K80.2", "K85.9", "K92.2",
  # Piel (L00-L99)
  "L20.9", "L40.0", "L50.9",
  # Musculoesq (M00-M99)
  "M06.9", "M16.9", "M17.9", "M54.5", "M79.3", "M81.0",
  # Genitourin (N00-N99)
  "N17.9", "N18.9", "N20.0", "N39.0", "N40.1",
  # Embarazo (O00-O9A)
  "O80", "O82",
  # Perinatales (P00-P96)
  "P07.3", "P22.0",
  # Congenitas (Q00-Q99)
  "Q21.0", "Q66.0",
  # Sintomas (R00-R99)
  "R00.0", "R06.0", "R07.9", "R10.4", "R50.9", "R51", "R53.83",
  # Traumatismos (S00-T88)
  "S06.0", "S22.3", "S42.0", "S52.5", "S72.0", "S82.0", "T78.4",
  # Externas (V00-Y99)
  "W19", "X59",
  # Factores (Z00-Z99)
  "Z00.0", "Z23", "Z51.1", "Z87.8", "Z96.6"
)

# Descripciones correspondientes (subset)
descripciones <- c(
  "Colera", "Fiebre tifoidea", "Salmonelosis", "Diarrea", "Tuberculosis pulmonar",
  "Tuberculosis respiratoria", "Sepsis", "Hepatitis A", "Hepatitis B aguda", "Hepatitis C",
  "Hepatitis B cronica", "VIH", "Cancer de colon", "Cancer de pulmon", "Cancer de mama",
  "Cancer de prostata", "Cancer de vejiga", "Cancer de tiroides", "Leucemia linfoide",
  "Anemia ferropenica", "Anemia no especificada", "Trombocitopenia",
  "Diabetes tipo 1", "Diabetes tipo 2 con coma", "Diabetes tipo 2", "Otra diabetes",
  "Diabetes no especificada", "Obesidad", "Hipercolesterolemia", "Hiperlipidemia",
  "Hipopotasemia", "Alcoholismo", "Esquizofrenia", "Depresion", "Depresion recurrente",
  "Ansiedad generalizada", "Parkinson", "Alzheimer", "Esclerosis multiple", "Epilepsia",
  "Migrana", "Apnea del sueno", "Catarata", "Glaucoma", "Hipoacusia",
  "Hipertension arterial", "Cardiopatia hipertensiva", "Angina inestable",
  "Infarto agudo de miocardio", "IAM no especificado", "Cardiopatia isquemica",
  "Enfermedad coronaria", "Fibrilacion auricular", "Insuficiencia cardiaca",
  "Accidente cerebrovascular", "ACV no especificado", "Aterosclerosis", "Trombosis venosa",
  "Infeccion respiratoria alta", "Neumonia bacteriana", "Neumonia", "Bronquitis aguda",
  "EPOC exacerbado", "EPOC", "Asma", "Insuficiencia respiratoria",
  "Reflujo gastroesofagico", "Ulcera gastrica", "Gastritis", "Apendicitis",
  "Hernia inguinal", "Crohn", "Colitis ulcerosa", "Cirrosis alcoholica", "Cirrosis hepatica",
  "Colelitiasis", "Pancreatitis aguda", "Hemorragia digestiva",
  "Dermatitis atopica", "Psoriasis", "Urticaria",
  "Artritis reumatoide", "Coxartrosis", "Gonartrosis", "Lumbalgia", "Fibromialgia", "Osteoporosis",
  "Insuficiencia renal aguda", "Enfermedad renal cronica", "Litiasis renal", "Infeccion urinaria", "Hiperplasia prostatica",
  "Parto normal", "Cesarea",
  "Prematuridad", "Sindrome dificultad respiratoria",
  "Comunicacion interventricular", "Pie equinovaro",
  "Taquicardia", "Disnea", "Dolor toracico", "Dolor abdominal", "Fiebre", "Cefalea", "Fatiga",
  "Concusion cerebral", "Fractura costal", "Fractura humero", "Fractura radio", "Fractura femur", "Fractura tibia", "Reaccion alergica",
  "Caida", "Exposicion factor no especificado",
  "Examen general", "Vacunacion", "Quimioterapia", "Antecedente personal", "Protesis articular"
)

# Siglas medicas comunes
siglas_medicas <- c(
  "IAM", "ACV", "EPOC", "HTA", "DM", "DM1", "DM2", "ICC", "FA", "TVP", "TEP",
  "IRC", "IRA", "ITU", "NAC", "ERGE", "ERC", "AIT", "SCA", "IAMSEST", "SCASEST",
  "TBC", "VIH", "SIDA", "ECV", "HDA", "HDB", "CA", "Neo", "Fx", "TCE", "TEC",
  "EAP", "IC", "FRA", "LRA", "EPI", "SAHOS", "SAOS", "AR", "LES", "SDRA"
)

# Funciones auxiliares
quitar_punto <- function(x) gsub("\\.", "", x)
a_minusculas <- function(x) tolower(x)
agregar_espacios <- function(x) {
  tipo <- sample(1:4, length(x), replace = TRUE)
  ifelse(tipo == 1, paste0(" ", x),
  ifelse(tipo == 2, paste0(x, " "),
  ifelse(tipo == 3, gsub("\\.", ". ", x),
  gsub("([A-Z])", "\\1 ", x))))
}
truncar_codigo <- function(x) substr(x, 1, 3)
generar_invalido <- function(n) {
  paste0(
    sample(c("X", "Y", "Z", "Q", "W"), n, replace = TRUE),
    sample(c("99", "98", "00", "XX"), n, replace = TRUE),
    sample(c(".9", ".X", "Z", ""), n, replace = TRUE)
  )
}
agregar_typo <- function(x) {
  x <- as.character(x)
  for (i in seq_along(x)) {
    if (nchar(x[i]) > 3 && runif(1) > 0.3) {
      pos <- sample(2:(nchar(x[i])-1), 1)
      substr(x[i], pos, pos) <- sample(letters, 1)
    }
  }
  x
}

# Generar ID paciente
gen_id <- function(n) sprintf("PAC%08d", seq_len(n))

# Generar fechas aleatorias
gen_fecha <- function(n) {
  as.Date("2020-01-01") + sample(0:1460, n, replace = TRUE)
}

# Mensaje inicio
message("Generando 10 bases de datos CIE-10 (500k filas c/u)...")
message("Directorio salida: ", OUT_DIR)

# ============================================================================
# BASE 1: Codigos perfectos (control)
# ============================================================================
message("\n[1/10] Generando: 01_codigos_perfectos.csv")
dt1 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = sample(cie10_validos, N, replace = TRUE),
  tipo_error = "ninguno"
)
fwrite(dt1, file.path(OUT_DIR, "01_codigos_perfectos.csv"))
rm(dt1); gc()

# ============================================================================
# BASE 2: Sin puntos (E110 en vez de E11.0)
# ============================================================================
message("[2/10] Generando: 02_sin_puntos.csv")
dt2 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = quitar_punto(sample(cie10_validos, N, replace = TRUE)),
  tipo_error = "sin_punto"
)
fwrite(dt2, file.path(OUT_DIR, "02_sin_puntos.csv"))
rm(dt2); gc()

# ============================================================================
# BASE 3: Minusculas (e11.0)
# ============================================================================
message("[3/10] Generando: 03_minusculas.csv")
dt3 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = a_minusculas(sample(cie10_validos, N, replace = TRUE)),
  tipo_error = "minusculas"
)
fwrite(dt3, file.path(OUT_DIR, "03_minusculas.csv"))
rm(dt3); gc()

# ============================================================================
# BASE 4: Espacios extra
# ============================================================================
message("[4/10] Generando: 04_con_espacios.csv")
dt4 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = agregar_espacios(sample(cie10_validos, N, replace = TRUE)),
  tipo_error = "espacios"
)
fwrite(dt4, file.path(OUT_DIR, "04_con_espacios.csv"))
rm(dt4); gc()

# ============================================================================
# BASE 5: Truncados (solo categoria X00)
# ============================================================================
message("[5/10] Generando: 05_truncados.csv")
dt5 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = truncar_codigo(sample(cie10_validos, N, replace = TRUE)),
  tipo_error = "truncado"
)
fwrite(dt5, file.path(OUT_DIR, "05_truncados.csv"))
rm(dt5); gc()

# ============================================================================
# BASE 6: Codigos invalidos
# ============================================================================
message("[6/10] Generando: 06_invalidos.csv")
dt6 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = generar_invalido(N),
  tipo_error = "invalido"
)
fwrite(dt6, file.path(OUT_DIR, "06_invalidos.csv"))
rm(dt6); gc()

# ============================================================================
# BASE 7: Siglas medicas
# ============================================================================
message("[7/10] Generando: 07_siglas.csv")
dt7 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = sample(siglas_medicas, N, replace = TRUE),
  tipo_error = "sigla"
)
fwrite(dt7, file.path(OUT_DIR, "07_siglas.csv"))
rm(dt7); gc()

# ============================================================================
# BASE 8: Descripciones en vez de codigo
# ============================================================================
message("[8/10] Generando: 08_descripciones.csv")
dt8 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = sample(descripciones, N, replace = TRUE),
  tipo_error = "descripcion"
)
fwrite(dt8, file.path(OUT_DIR, "08_descripciones.csv"))
rm(dt8); gc()

# ============================================================================
# BASE 9: Descripciones con typos
# ============================================================================
message("[9/10] Generando: 09_typos_descripcion.csv")
dt9 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = agregar_typo(sample(descripciones, N, replace = TRUE)),
  tipo_error = "typo"
)
fwrite(dt9, file.path(OUT_DIR, "09_typos_descripcion.csv"))
rm(dt9); gc()

# ============================================================================
# BASE 10: Mixto (todos los tipos)
# ============================================================================
message("[10/10] Generando: 10_mixto.csv")
n_por_tipo <- N %/% 10L
tipos <- c(
  rep("ninguno", n_por_tipo),
  rep("sin_punto", n_por_tipo),
  rep("minusculas", n_por_tipo),
  rep("espacios", n_por_tipo),
  rep("truncado", n_por_tipo),
  rep("invalido", n_por_tipo),
  rep("sigla", n_por_tipo),
  rep("descripcion", n_por_tipo),
  rep("typo", n_por_tipo),
  rep("mixto_doble", N - 9L * n_por_tipo)
)

codigos_mixto <- character(N)
codigos_mixto[tipos == "ninguno"] <- sample(cie10_validos, sum(tipos == "ninguno"), replace = TRUE)
codigos_mixto[tipos == "sin_punto"] <- quitar_punto(sample(cie10_validos, sum(tipos == "sin_punto"), replace = TRUE))
codigos_mixto[tipos == "minusculas"] <- a_minusculas(sample(cie10_validos, sum(tipos == "minusculas"), replace = TRUE))
codigos_mixto[tipos == "espacios"] <- agregar_espacios(sample(cie10_validos, sum(tipos == "espacios"), replace = TRUE))
codigos_mixto[tipos == "truncado"] <- truncar_codigo(sample(cie10_validos, sum(tipos == "truncado"), replace = TRUE))
codigos_mixto[tipos == "invalido"] <- generar_invalido(sum(tipos == "invalido"))
codigos_mixto[tipos == "sigla"] <- sample(siglas_medicas, sum(tipos == "sigla"), replace = TRUE)
codigos_mixto[tipos == "descripcion"] <- sample(descripciones, sum(tipos == "descripcion"), replace = TRUE)
codigos_mixto[tipos == "typo"] <- agregar_typo(sample(descripciones, sum(tipos == "typo"), replace = TRUE))
codigos_mixto[tipos == "mixto_doble"] <- a_minusculas(quitar_punto(sample(cie10_validos, sum(tipos == "mixto_doble"), replace = TRUE)))

dt10 <- data.table(
  id_paciente = gen_id(N),
  fecha = gen_fecha(N),
  codigo_cie10 = codigos_mixto,
  tipo_error = tipos
)
# Mezclar filas
dt10 <- dt10[sample(.N)]
fwrite(dt10, file.path(OUT_DIR, "10_mixto.csv"))
rm(dt10, codigos_mixto, tipos); gc()

message("\n", strrep("=", 50))
message("COMPLETADO: 10 bases generadas en ", OUT_DIR)
message("Total: ", format(N * 10L, big.mark = ","), " filas")
message(strrep("=", 50))
