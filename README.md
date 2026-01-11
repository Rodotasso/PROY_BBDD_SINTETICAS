# Synthetic Health Database Platform

<div align="center">

![Logo CDSP](logo-CDSP_color.png)

**Generador de bases de datos sinteticas para epidemiologia, bioestadistica y vigilancia en salud publica**

[![Python 3.11+](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://python.org)
[![R 4.4+](https://img.shields.io/badge/R-4.4+-276DC3.svg)](https://r-project.org)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.100+-009688.svg)](https://fastapi.tiangolo.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

[Demo](https://rodotasso.github.io/synthetic-health-db/) | [Documentacion](#documentacion) | [Quick Start](#quick-start) | [API](#api-reference)

</div>

---

## Descripcion

Plataforma completa para generar bases de datos sinteticas realistas orientadas a:

- **Epidemiologia**: Modelos SIR/SEIR, curvas epidemicas, R0, vigilancia
- **Bioestadistica**: Supervivencia, ensayos clinicos, regresiones
- **Salud Publica**: Cohortes, casos-controles, series temporales
- **Testing**: Validacion de pipelines ETL, codigos CIE-10

### Caracteristicas Clave

| Feature | Descripcion |
|---------|-------------|
| **Patient ID System** | Identificadores unicos deterministicos para linkage |
| **Multi-schema** | YAML schemas extensibles para cualquier dominio |
| **Reproducibilidad** | Seeds fijos, documentacion completa |
| **Dual Engine** | Python + R para maxima flexibilidad |
| **Vigilancia** | Generadores especificos para sistemas de vigilancia |

---

## Quick Start

```bash
# Clonar
git clone https://github.com/Rodotasso/synthetic-health-db.git
cd synthetic-health-db

# Backend Python
cd synthetic-health-db/backend
pip install -r requirements.txt
uvicorn app.main:app --reload

# CLI
python cli.py generate --schema demographics --rows 10000

# R Scripts
Rscript -e "source('R/generate_cie10.R')"
```

---

## Arquitectura

```
synthetic-health-db/
├── backend/                    # FastAPI (Python)
│   └── app/
│       ├── generators.py           # Generadores medicos
│       ├── epidemic_generators.py  # Modelos SIR/SEIR
│       ├── regression_generator.py # Regresiones estadisticas
│       ├── patient_id.py           # Sistema Patient ID
│       └── surveillance.py         # Vigilancia epidemiologica
├── R_scripts/                  # Scripts R
│   └── generators/
├── schemas/                    # YAML schemas
│   ├── medical/
│   ├── epidemiology/
│   └── biostatistics/
├── shiny/                      # R Shiny UI
└── .claude/                    # Claude Code config
    ├── commands/                   # Skills
    └── agents/                     # Agentes especializados
```

---

## Generadores Disponibles

### Datos Medicos

| Generador | Campos | Uso |
|-----------|--------|-----|
| `CIE10Generator` | codigo, descripcion, errores | Testing pipelines |
| `DemographicsGenerator` | edad, genero, region, comuna | Poblaciones |
| `MedicationsGenerator` | ATC, dosis, frecuencia | Farmaco-epi |
| `ComorbidityGenerator` | Charlson, Elixhauser | Ajuste riesgo |

### Epidemiologia

| Generador | Modelo | Parametros |
|-----------|--------|------------|
| `EpidemicGenerator.sir` | SIR | R0, gamma, poblacion |
| `EpidemicGenerator.seir` | SEIR | R0, sigma, gamma, latencia |
| `SurveillanceGenerator` | Vigilancia | alertas, umbrales, tendencias |
| `OutbreakGenerator` | Brotes | clusters, propagacion |

### Bioestadistica

| Generador | Analisis | Output |
|-----------|----------|--------|
| `SurvivalGenerator` | Kaplan-Meier, Cox | time, event, censored |
| `RegressionGenerator._logistic` | Regresion logistica | predictores, outcome |
| `RegressionGenerator._cox_ph` | Cox proportional | hazard ratios |
| `RegressionGenerator._poisson` | Conteo eventos | incidencia |

### Sistema Patient ID

```python
from app.patient_id import PatientIDGenerator

pid = PatientIDGenerator(seed=42)

# ID unico deterministico
patient = pid.generate_patient(
    birth_date="1985-03-15",
    sex="F",
    region="13"
)
# Output: {"patient_id": "SHDB-1985-F-13-A7B3C2", "uuid": "...", ...}

# Batch con linkage
cohort = pid.generate_cohort(n=5000, with_encounters=True)
```

---

## Schemas YAML

```yaml
# schemas/epidemiology/outbreak.yaml
name: outbreak_detection
version: "1.0"
description: Datos para deteccion de brotes

fields:
  - name: patient_id
    type: patient_id
    format: "SHDB-{birth_year}-{sex}-{region}-{hash}"

  - name: notification_date
    type: date
    range: ["2020-01-01", "2024-12-31"]

  - name: disease_code
    type: cie10
    categories: ["A00-A09", "J09-J18"]  # Entericas, respiratorias

  - name: laboratory_confirmed
    type: boolean
    probability: 0.65

  - name: geo_cluster
    type: cluster
    algorithm: "dbscan"
    eps: 0.01

defaults:
  rows: 50000
  seed: 42
```

---

## API Reference

### REST Endpoints

```bash
# Generar datos
POST /api/generate
{
  "schema": "demographics",
  "rows": 10000,
  "seed": 42,
  "errors": {"spaces": 0.05}
}

# Validar schema
POST /api/validate
{
  "schema_path": "schemas/medical/cie10.yaml"
}

# Patient linkage
POST /api/patient/link
{
  "datasets": ["encounters.csv", "labs.csv"],
  "key": "patient_id"
}
```

### CLI

```bash
# Generar
python cli.py generate --schema outbreak --rows 50000 --output data/outbreak.csv

# Validar
python cli.py validate --schema schemas/epidemiology/outbreak.yaml

# Linkage
python cli.py link --datasets data/*.csv --key patient_id --output linked.parquet
```

---

## Casos de Uso

### 1. Vigilancia Epidemiologica

```python
from app.surveillance import SurveillanceGenerator

surv = SurveillanceGenerator(seed=42)
alerts = surv.generate_alert_system(
    diseases=["A00", "J09", "A90"],  # Colera, Influenza, Dengue
    regions=15,
    days=365,
    baseline_incidence={"A00": 0.1, "J09": 5.0, "A90": 2.0},
    outbreak_probability=0.02
)
```

### 2. Estudio de Cohorte

```python
from app.generators import CohortGenerator

cohort = CohortGenerator(seed=42)
data = cohort.generate(
    n_subjects=5000,
    followup_years=10,
    exposure="smoking",
    outcome="lung_cancer",
    confounders=["age", "sex", "occupation"],
    attrition_rate=0.15
)
```

### 3. Ensayo Clinico

```python
from app.regression_generator import RegressionGenerator

rct = RegressionGenerator(seed=42)
trial = rct._cox_ph(
    n=500,
    hazard_ratios={"treatment_B": 0.65, "stage_IV": 3.2},
    baseline_hazard=0.1,
    censoring_rate=0.25
)
```

---

## Testing CIE-10 (ciecl)

El directorio raiz contiene scripts para testing del paquete R `ciecl`:

| Base | Tipo Error | Filas |
|------|-----------|-------|
| 01_codigos_perfectos | Control | 500K |
| 02_sin_puntos | E110 vs E11.0 | 500K |
| 03_minusculas | e11.0 | 500K |
| 04_con_espacios | E 11.0 | 500K |
| 05_truncados | E11 | 500K |
| 06_invalidos | Z99.X | 500K |
| 07_siglas | IAM, DM2 | 500K |

```bash
# Generar bases testing
Rscript -e "source('R/generate_cie10.R')"

# Ejecutar QMDs
cd qmd && quarto render *.qmd
```

---

## Claude Code Integration

### Skills

```bash
/synthetic-gen <schema> <rows>    # Generar base
/epidemic-gen <model> <days>      # Curva epidemica
/survival-gen <n> <followup>      # Supervivencia
/cohort-gen <n> <periods>         # Cohorte longitudinal
```

### Agents

```bash
@epidemiologist      # Modelos SIR/SEIR, R0
@biostatistician    # Supervivencia, ensayos
@cohort-designer     # Estudios longitudinales
@epi-validator       # Calidad datos
```

---

## Referencias

### Repositorios
- [epiverse-trace/tutorials-early](https://github.com/epiverse-trace/tutorials-early) - Curvas epidemicas
- [UCL-ARC/r-amr-epidemiology](https://github.com/UCL-ARC/r-amr-epidemiology) - R epidemiologia
- [reconhub/learn](https://github.com/reconhub/learn) - Training epidemics

### Estandares
- CIE-10 (OMS/MINSAL Chile)
- SNOMED-CT
- HL7 FHIR

---

## Contribuir

```bash
# Fork y clone
git clone https://github.com/YOUR_USERNAME/synthetic-health-db.git

# Branch
git checkout -b feat/nuevo-generador

# Tests
pytest tests/ -v
Rscript -e "devtools::test()"

# PR
gh pr create --title "feat: Add nuevo generador"
```

---

## License

MIT License - Ver [LICENSE](LICENSE) para detalles.

---

<div align="center">

**Desarrollado para investigacion en salud publica**

[Reportar Bug](https://github.com/Rodotasso/synthetic-health-db/issues) | [Solicitar Feature](https://github.com/Rodotasso/synthetic-health-db/issues)

</div>
