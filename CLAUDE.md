# Synthetic DB & Prompts Generator

## Contexto
Generador de bases de datos sinteticas y prompts para testing, desarrollo y entrenamiento de modelos.

## Stack
- Python 3.11+
- Faker, pandas, numpy
- SQLAlchemy (multi-DB)
- Jinja2 (templates prompts)
- R 4.4.3 (data.table, ciecl)

## R
```bash
R_PATH="/c/Program Files/R/R-4.4.3/bin/Rscript.exe"
"$R_PATH" -e "setwd('D:/01_PROYECTOS/PROY_BBDD_SINTETICAS'); source('R/generate_cie10.R')"
```

## Estructura
```
R/                  # Scripts R
  generate_cie10.R      # Bases 01-10
  generate_cie10_extra.R # Bases 11-14
  test_ciecl_compat.R   # Test compatibilidad
data/output/        # 14 CSVs (267MB, 7M filas)
qmd/                # 14 QMDs analisis
```

## Bases CIE-10 (testing ciecl)
| # | Base | Tipo Error |
|---|------|-----------|
| 01 | codigos_perfectos | Control |
| 02 | sin_puntos | E110 vs E11.0 |
| 03 | minusculas | e11.0 |
| 04 | con_espacios | E 11.0 |
| 05 | truncados | E11 |
| 06 | invalidos | Z99.X |
| 07 | siglas | IAM, DM2 |
| 08 | descripciones | Texto libre |
| 09 | typos_descripcion | Diabetis |
| 10 | mixto | Combinado |
| 11 | na_vacios | NA, "", " " |
| 12 | enfermedades_raras | Huerfanas |
| 13 | case_mixto | e11.0/E11.0 |
| 14 | prefijos_sufijos | CIE:E11.0 |

## Reglas Proyecto
@skills.md
@agents.md

## Comandos
```bash
# Generar datos
python -m src.generators.run --schema <name> --rows 1000

# Tests
pytest tests/ -v

# Lint
ruff check src/
```

## Eficiencia (PRIORITARIO)
- Respuestas concisas
- Sin redundancia
- Paralelizar operaciones independientes
- Ediciones precisas vs reescrituras
- Usar agentes especializados de agents.md
