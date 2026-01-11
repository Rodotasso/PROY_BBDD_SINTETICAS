# Indices de Comorbilidad en ciecl

## Introduccion

El paquete `ciecl` incluye funciones para calcular indices de comorbilidad estandarizados a partir de codigos CIE-10. Estos indices son ampliamente usados en investigacion clinica y epidemiologia.

## Indices Disponibles

### Indice de Charlson (1987)

Predictor de mortalidad a 1 anio basado en 17 condiciones medicas. Cada condicion tiene un peso (1-6 puntos).

| Categoria | Peso | Codigos CIE-10 |
|-----------|------|----------------|
| Infarto miocardio | 1 | I21, I22, I25.2 |
| Insuficiencia cardiaca | 1 | I50, I11.0, I13.0 |
| Enfermedad vascular periferica | 1 | I70, I71, I73.9 |
| Enfermedad cerebrovascular | 1 | G45, I60-I69 |
| Demencia | 1 | F00-F03, G30 |
| EPOC | 1 | J40-J44 |
| Enfermedad reumatica | 1 | M05, M06, M32-M34 |
| Ulcera peptica | 1 | K25-K28 |
| Hepatopatia leve | 1 | K70, K73, K74 |
| Diabetes sin complicaciones | 1 | E10-E14 (.0, .1, .9) |
| Diabetes con complicaciones | 2 | E10-E14 (.2-.5) |
| Hemiplejia/paraplejia | 2 | G81, G82 |
| Enfermedad renal | 2 | N18, N19 |
| Neoplasia maligna | 2 | C00-C75 |
| Hepatopatia severa | 3 | K72, K76.6 |
| Cancer metastasico | 6 | C77-C80 |
| SIDA | 6 | B20-B24 |

### Indice de Elixhauser (1998)

30 categorias de comorbilidad sin pesos predefinidos. Mas granular que Charlson.

Incluye categorias adicionales:
- Arritmias, valvulopatias, hipertension
- Trastornos neurologicos, paralisis
- Hipotiroidismo, obesidad, perdida de peso
- Trastornos hidroelectroliticos, anemia
- Abuso de alcohol/drogas, psicosis, depresion

## Uso en ciecl

### Funcion principal: cie_comorbid()

```r
library(ciecl)

# Estructura de datos requerida
df <- data.frame(
  id = c(1, 1, 1, 2, 2, 3),
  diag = c("E11.0", "I50.9", "N18.3", "C50.0", "I21.0", "J44.9")
)

# Calcular Charlson
result_charlson <- cie_comorbid(df, id = "id", code = "diag", map = "charlson")

# Calcular Elixhauser
result_elix <- cie_comorbid(df, id = "id", code = "diag", map = "elixhauser")
```
### Salida

Tibble con columnas:
- `id`: Identificador del paciente
- `score`: Puntuacion total del indice
- Columnas booleanas por cada categoria de comorbilidad

### Funcion auxiliar: cie_map_comorbid()

Mapeo manual de codigos a categorias MINSAL.

```r
codigos <- c("E11.0", "I21.0", "C50.0")
categorias <- cie_map_comorbid(codigos)
# Retorna: codigo | categoria
```

## Bases Sinteticas de Prueba

| Base | Pacientes | Descripcion |
|------|-----------|-------------|
| 15_comorbid_charlson.csv | 500 | Codigos Charlson puros |
| 16_comorbid_elixhauser.csv | 500 | Codigos Charlson + Elixhauser |
| 17_comorbid_mixto.csv | 200 | Edge cases (NA, invalidos, vacios) |

## Interpretacion de Scores

### Charlson
- 0: Sin comorbilidad
- 1-2: Comorbilidad leve
- 3-4: Comorbilidad moderada
- 5+: Comorbilidad severa

### Elixhauser
No tiene puntuacion estandar. Usar:
- Conteo de categorias presentes
- Scores van Walraven o AHRQ

## Referencias

1. Charlson ME, et al. J Chronic Dis. 1987;40(5):373-83.
2. Elixhauser A, et al. Med Care. 1998;36(1):8-27.
3. Quan H, et al. Med Care. 2005;43(11):1130-9. (Adaptacion ICD-10)
