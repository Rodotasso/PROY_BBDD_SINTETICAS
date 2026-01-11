#!/usr/bin/env python3
"""
Script para crear issues GitHub para correcciones ciecl
Usage: python scripts/create_ciecl_issue.py <issue_num>
"""

import subprocess
import sys
import os


ISSUES = {
    "1": {
        "title": "cie_lookup no normaliza espacios en códigos",
        "body": """## Problema
Base: 04_con_espacios.csv
Función: cie_lookup()

Input: 'E 11.0'
Resultado: No encontrado
Esperado: E11.0 - Diabetes mellitus tipo 2 con complicaciones

## Evidencia
- De 10 muestras con espacios, solo 3 encontraron resultados
- Ejemplo: "E 11.0" → NULL (debería normalizar a "E11.0")

## Causa
cie_lookup() no aplica gsub("\\\\s+", "", codigo) antes de buscar.

## Fix sugerido
```r
normalize_codigo <- function(x) {
  gsub("\\\\s+", "", x)
}
# Aplicar en cie_lookup() antes de búsqueda
```

## Prioridad
Alta""",
        "labels": ["bug", "enhancement", "validation"],
    },
    "2": {
        "title": "Fuzzy match demasiado agresivo con prefijos/sufijos",
        "body": """## Problema
Base: 14_prefijos_sufijos.csv
Función: cie_lookup()

Input: 'CIE:E11.0'
Resultado: 9,896 coincidencias
Esperado: E11.0 o NULL (no fuzzy tan agresivo)

## Evidencia
- Prefijos como "CIE:" causan fuzzy match masivo
- Sufijos similares generan ruido

## Causa
Fuzzy match no penaliza suficientemente prefijos/sufijos.

## Fix sugerido
```r
# Aumentar penalty para caracteres extra en inicio/final
levenshtein_penalty <- function(x, y) {
  penalty <- 0
  if (startsWith(y, x) || endsWith(y, x)) penalty <- 1.5
  penalty
}
```

## Prioridad
Media""",
        "labels": ["bug", "performance", "fuzzy-match"],
    },
    "3": {
        "title": "Códigos inválidos pasan validación",
        "body": """## Problema
Base: 06_invalidos.csv
Función: cie_lookup()

Input: 'X98.9' (código no válido en CIE-10)
Resultado: Encontrado - 'Lugar no especificado'
Esperado: NULL o NA

## Evidencia
- De 10 códigos inválidos, 2 pasaron validación
- X98.9 no es código CIE-10 válido (capítulo X es de causas externas 998)

## Causa
Validación de formato insuficiente, solo regex de estructura.

## Fix sugerido
```r
validate_codigo_format <- function(x) {
  # Validar estructura regex
  # + Validar que exista en base CIE-10
  # Para capítulos Y: Y99.0, Y99.9 son válidos, X98.9 NO
}
```

## Prioridad
Media""",
        "labels": ["bug", "validation", "data-quality"],
    },
}


def create_issue(issue_num: str, repo: str = "Rodotasso/ciecl"):
    """Create GitHub issue using gh CLI"""

    if issue_num not in ISSUES:
        print(f"Error: Issue #{issue_num} no definido")
        print(f"Disponibles: {', '.join(ISSUES.keys())}")
        sys.exit(1)

    issue = ISSUES[issue_num]
    labels_str = " ".join([f"--label {l}" for l in issue["labels"]])

    # Build gh command
    cmd = [
        "gh",
        "issue",
        "create",
        "--title",
        issue["title"],
        "--repo",
        repo,
    ] + [f"--label {l}" for l in issue["labels"]]

    # Add body via stdin
    process = subprocess.Popen(
        ["gh", "issue", "create", "--title", issue["title"], "--repo", repo]
        + [f"--label {l}" for l in issue["labels"]],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )

    stdout, stderr = process.communicate(input=issue["body"])
    return_code = process.wait()

    if return_code == 0:
        print(f"✓ Issue #{issue_num} creado exitosamente")
        print(stdout.strip())
    else:
        print(f"✗ Error creando issue #{issue_num}")
        print(stderr)
        sys.exit(1)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Uso: python scripts/create_ciecl_issue.py <issue_num>")
        print(f"Issues disponibles: {', '.join(ISSUES.keys())}")
        sys.exit(1)

    issue_num = sys.argv[1]
    repo = sys.argv[2] if len(sys.argv) > 2 else "Rodotasso/ciecl"

    create_issue(issue_num, repo)
