# Issues para GitHub - ciecl

---

## Issue 1: Normalización de espacios en códigos

**Título:** `cie_lookup()` no normaliza espacios en códigos CIE-10

**Labels:** `bug`, `enhancement`

**Descripción:**
Códigos con espacios (comunes en copiar/pegar, OCR) no son reconocidos.

**Reproducir:**
```r
library(ciecl)
cie_lookup("E 11.0")
#> Codigo con caracteres invalidos

cie_lookup("E11. 0")
#> Codigo con caracteres invalidos
```

**Esperado:**
```r
cie_lookup("E 11.0")
#> E11.0 - Diabetes mellitus tipo 2 con coma
```

**Solución sugerida:**
```r
# En función de normalización interna
codigo <- gsub("\\s+", "", trimws(codigo))
```

**Impacto:** ~30% de códigos con espacios no encontrados en pruebas con 500k registros.

---

## Issue 2: Extracción de códigos con prefijos/sufijos

**Título:** Códigos con prefijos o sufijos no son procesados

**Labels:** `enhancement`, `feature-request`

**Descripción:**
Datos clínicos reales frecuentemente incluyen prefijos (CIE:, ICD10:, DX:) o sufijos (-confirmado, [P], (1)).

**Reproducir:**
```r
cie_lookup("CIE:E11.0")
#> Codigo con caracteres invalidos

cie_lookup("E11.0-confirmado")
#> Codigo con caracteres invalidos

cie_lookup("E11.0,E11.0")
#> Codigo con caracteres invalidos
```

**Casos documentados:**
- Prefijos: `CIE:`, `ICD10:`, `DX:`, `COD:`, `#`, `>>`
- Sufijos: `-confirmado`, `-probable`, `(P)`, `[C]`, `(1)`, `?`
- Duplicados: `E11.0,E11.0`, `E11.0;I10`

**Solución sugerida:**
```r
# Parámetro para extraer código limpio
cie_lookup("CIE:E11.0", extract = TRUE)

# O función auxiliar
cie_extract <- function(x) {
stringr::str_extract(x, "[A-Z][0-9]{2}\\.?[0-9X]?")
}
```

**Impacto:** ~15-20% de registros clínicos afectados.

---

## Issue 3: Integrar siglas en cie_lookup()

**Título:** cie_lookup() no reconoce siglas médicas comunes

**Labels:** `enhancement`, `usability`

**Descripción:**
Siglas como IAM, EPOC, DM2 requieren función separada `cie_siglas()`, lo cual no es intuitivo.

**Reproducir:**
```r
cie_lookup("IAM")
#> Codigo no encontrado

# Requiere función diferente
cie_siglas("cardiovascular")
```

**Propuesta:**
```r
# Opción 1: Parámetro
cie_lookup("IAM", check_siglas = TRUE)

# Opción 2: Función unificada
cie_buscar("IAM")
#> Detecta automáticamente si es código o sigla
```

**Siglas comunes no encontradas:**
IAM, ACV, EPOC, HTA, DM, DM2, ICC, FA, TVP, TEP, IRC, IRA, ITU, NAC, ERGE, TBC

---

## Issue 4: Código R53.83 no encontrado

**Título:** Código R53.83 (Fatiga) no existe en base de datos

**Labels:** `bug`, `data`

**Descripción:**
```r
cie_lookup("R53.83")
#> Codigo no encontrado
```

**Nota:** R53.83 es código válido CIE-10-CM (versión US). Verificar si la base solo incluye CIE-10 OMS.

**Acción:** Documentar qué versión de CIE-10 está incluida (OMS vs CM vs modificaciones locales).

---

## Issue 5: Documentar diferencias entre funciones de búsqueda

**Título:** Clarificar cuándo usar cie_lookup vs cie_search vs cie_siglas

**Labels:** `documentation`

**Descripción:**
No es claro para el usuario cuándo usar cada función.

**Propuesta de documentación:**

| Tengo... | Usar |
|----------|------|
| Código exacto (E11.0) | `cie_lookup()` |
| Código aproximado (e110) | `cie_lookup()` |
| Descripción (diabetes) | `cie_search()` |
| Sigla (IAM) | `cie_siglas()` |
| No sé qué tengo | `cie_buscar()` (nueva) |

---

## Issue 6: Manejo de errores OCR comunes

**Título:** Considerar errores OCR comunes (O/0, l/1)

**Labels:** `enhancement`, `low-priority`

**Descripción:**
Documentos escaneados pueden tener confusiones de caracteres.

**Casos:**
```r
cie_lookup("E11.O")  # O mayúscula en vez de 0
#> No encontrado

cie_lookup("E1l.0")  # l minúscula en vez de 1
#> No encontrado
```

**Solución sugerida (baja prioridad):**
```r
# Normalización OCR opcional
cie_lookup("E11.O", fix_ocr = TRUE)
```
