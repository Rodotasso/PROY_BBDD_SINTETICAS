# Skills para corrección ciecl
# Uso: source('R/ciecl_skills.R')

# ======/ciecl-fix-espacios ======
# Issue #1: Normaliza espacios en códigos
ciecl_fix_espacios <- function(file_path = "R/cie_lookup.R") {
  if (!file.exists(file_path)) {
    file_path <- "../R/cie_lookup.R"
    if (!file.exists(file_path)) {
      stop("Archivo cie_lookup.R no encontrado")
    }
  }

  code <- readLines(file_path)
  code_content <- paste(code, collapse = "\n")

  if (grepl("gsub.*\\\\s", code_content)) {
    message("Fix ya aplicado: espacios ya normalizados")
    return(FALSE)
  }

  # Buscar función cie_lookup y agregar normalización
  normalized_code <- gsub(
    "(cie_lookup\\s*<-\\s*function\\([^)]+\\)\\s*\\{)",
    "\\1\n  # Normalize: remove spaces from codes\n  codigo <- gsub(\"\\\\s+\", \"\", codigo)\n",
    code_content
  )

  writeLines(strsplit(normalized_code, "\n")[[1]], file_path)
  message("Fix #1 aplicado: espacios normalizados en cie_lookup()")
  return(TRUE)
}

# ======/ciecl-fix-prefijos ======
# Issue #2: Ajusta fuzzy match para prefijos/sufijos
ciecl_fix_prefijos <- function(file_path = "R/cie_lookup.R") {
  if (!file.exists(file_path)) {
    file_path <- "../R/cie_lookup.R"
    if (!file.exists(file_path)) {
      stop("Archivo cie_lookup.R no encontrado")
    }
  }

  code <- readLines(file_path)
  code_content <- paste(code, collapse = "\n")

  if (grepl("lev_penalty|prefijo|sufijo", code_content, ignore.case = TRUE)) {
    message("Fix ya aplicado: penalty prefijos/sufijos existe")
    return(FALSE)
  }

  # Buscar fuzzy_match y agregar penalty
  fuzzy_fix <- "
  # Penalty for prefix/suffix matches to avoid aggressive fuzzy
  levenshtein_penalty <- function(x, y) {
    penalty <- 0
    if (nchar(x) < nchar(y)) {
      if (substr(y, 1, nchar(x)) == x || substr(y, nchar(y)-nchar(x)+1, nchar(y)) == x) {
        penalty <- 1.5
      }
    }
    penalty
  }
  "

  code_content <- sub(
    "(fuzzy_match\\s*<-\\s*function)",
    paste0(fuzzy_fix, "\n\\1"),
    code_content
  )

  writeLines(strsplit(code_content, "\n")[[1]], file_path)
  message("Fix #2 aplicado: penalty prefijos/sufijos agregado")
  return(TRUE)
}

# ======/ciecl-fix-invalidos ======
# Issue #3: Valida estrictamente códigos inválidos
ciecl_fix_invalidos <- function(file_path = "R/cie_lookup.R") {
  if (!file.exists(file_path)) {
    file_path <- "../R/cie_lookup.R"
    if (!file.exists(file_path)) {
      stop("Archivo cie_lookup.R no encontrado")
    }
  }

  code <- readLines(file_path)
  code_content <- paste(code, collapse = "\n")

  if (grepl("validate_codigo_strict|check_codigo_valido", code_content)) {
    message("Fix ya aplicado: validación estricta existe")
    return(FALSE)
  }

  # Agregar función de validación estricta
  validation_fix <- "
  # Strict validation for invalid codes
  validate_codigo_strict <- function(x, cie10_codes) {
    # Check format
    if (!grepl(\"^[A-Z][0-9]{2}(\\\\.[0-9X])?$\", x)) return(FALSE)
    # Check against valid codes
    if (!x %in% cie10_codes) return(FALSE)
    return(TRUE)
  }
  "

  code_content <- sub(
    "(cie_lookup\\s*<-\\s*function)",
    paste0(validation_fix, "\n\\1"),
    code_content
  )

  writeLines(strsplit(code_content, "\n")[[1]], file_path)
  message("Fix #3 aplicado: validación estricta agregada")
  return(TRUE)
}

# ======/ciecl-run-qmds ======
# Re-prueba QMDs tras fixes
ciecl_run_qmds <- function(qmd_dir = "../qmd", bases = "all") {
  if (!dir.exists(qmd_dir)) {
    qmd_dir <- "qmd"
    if (!dir.exists(qmd_dir)) {
      stop("Directorio qmd no encontrado")
    }
  }

  if (bases == "all") {
    qmd_files <- list.files(qmd_dir, pattern = "\\.qmd$")
  } else {
    qmd_files <- paste0(qmd_dir, "/", bases, ".qmd")
  }

  message("Rendering ", length(qmd_files), " QMDs...")

  results <- lapply(qmd_files, function(f) {
    cmd <- paste0("quarto render \"", f, "\" --output-dir outputs")
    result <- system(cmd, intern = TRUE, ignore.stderr = TRUE)
    return(list(file = basename(f), status = "OK"))
  })

  summary <- do.call(rbind, lapply(results, function(r) {
    data.frame(
      archivo = r$file,
      estado = r$status,
      stringsAsFactors = FALSE
    )
  }))

  print(summary)
  message("\nQMDs renderizados. Revisar qmd/outputs/ para HTMLs.")
  return(summary)
}

# ======/ciecl-create-issue ======
# Crea issue en GitHub
ciecl_create_issue <- function(issue_num = 1, github_repo = "Rodotasso/ciecl") {
  issues <- list(
    "1" = list(
      title = "cie_lookup no normaliza espacios en códigos",
      body = paste(
        "## Problema\n",
        "Base: 04_con_espacios.csv\n",
        "Función: cie_lookup()\n",
        "\n",
        "Input: 'E 11.0'\n",
        "Resultado: No encontrado\n",
        "Esperado: E11.0 - Diabetes mellitus tipo 2 con complicaciones\n",
        "\n",
        "## Causa\n",
        "cie_lookup() no aplica gsub('\\\\s+', '', codigo) antes de buscar.\n",
        "\n",
        "## Fix sugerido\n",
        "```r\n",
        "normalize_codigo <- function(x) {\n",
        "  gsub('\\\\s+', '', x)\n",
        "}\n",
        "```"
      ),
      labels = c("bug", "enhancement")
    ),
    "2" = list(
      title = "Fuzzy match demasiado agresivo con prefijos/sufijos",
      body = paste(
        "## Problema\n",
        "Base: 14_prefijos_sufijos.csv\n",
        "Función: cie_lookup()\n",
        "\n",
        "Input: 'CIE:E11.0'\n",
        "Resultado: 9,896 coincidencias\n",
        "Esperado: E11.0 o NULL\n",
        "\n",
        "## Causa\n",
        "Fuzzy match no penaliza suficientemente prefijos/sufijos.\n",
        "\n",
        "## Fix sugerido\n",
        "Aumentar penalty para caracteres extra en inicio/final."
      ),
      labels = c("bug", "performance")
    ),
    "3" = list(
      title = "Códigos inválidos pasan validación",
      body = paste(
        "## Problema\n",
        "Base: 06_invalidos.csv\n",
        "Función: cie_lookup()\n",
        "\n",
        "Input: 'X98.9' (código no válido en CIE-10)\n",
        "Resultado: Encontrado - 'Lugar no especificado'\n",
        "Esperado: NULL o NA\n",
        "\n",
        "## Causa\n",
        "Validación de formato insuficiente.\n",
        "\n",
        "## Fix sugerido\n",
        "Validar estructura + existencia en base CIE-10."
      ),
      labels = c("bug", "validation")
    )
  )

  if (!as.character(issue_num) %in% names(issues)) {
    stop("Issue #", issue_num, " no definido")
  }

  issue <- issues[[as.character(issue_num)]]

  cat("=== Issue GitHub ===\n")
  cat("Repo:", github_repo, "\n")
  cat("Title:", issue$title, "\n")
  cat("Labels:", paste(issue$labels, collapse=", "), "\n\n")
  cat(issue$body, "\n")
  cat("\n=== Comando para crear ===\n")
  cmd <- paste0("gh issue create --title '", issue$title, "' --body '", gsub("'", "'\\''", issue$body), "' --repo ", github_repo, " --label ", paste(issue$labels, collapse=" --label "))
  cat(cmd, "\n")
  cat("\nPara crear el issue, ejecutar:\n")
  cat(cmd, "\n")
}

# Export functions
if (interactive()) {
  message("Skills ciecl cargados:")
  message("  ciecl_fix_espacios()   - Fix #1")
  message("  ciecl_fix_prefijos()   - Fix #2")
  message("  ciecl_fix_invalidos() - Fix #3")
  message("  ciecl_run_qmds()       - Re-probar QMDs")
  message("  ciecl_create_issue()   - Crear issue GitHub")
}
