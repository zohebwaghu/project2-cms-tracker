# CMS Public Data Analysis & Trend Tracker

**Stack:** R, RStudio, Tableau, Biostatistics  
**Period:** January 2024 – May 2024  
**Domain:** Healthcare Affordability, Biopharma Market Dynamics

---

## Overview

This project performs rigorous quantitative analysis on 50GB+ of CMS (Centers for Medicare & Medicaid Services) public datasets to identify systemic challenges in healthcare affordability. Tableau dashboards track long-term market incentives and dynamics in the biopharma sector. Key findings were synthesized into co-authored white papers explaining regulatory frameworks to broad audiences.

---

## Data Sources

| Dataset | Size | Description |
|---|---|---|
| Medicare Part D Prescriber Data | ~12 GB/yr | Drug spending by provider and drug |
| Medicare Provider Utilization | ~8 GB/yr | Service utilization and payment |
| Medicaid Drug Rebate Program | ~3 GB | Drug pricing and manufacturer rebates |
| CMS Open Payments | ~6 GB/yr | Financial relationships between industry and providers |
| Hospital Price Transparency | ~20 GB | Standard charge files from hospitals |

---

## Methodology

### Data Processing (R)

- Chunked file reading via `data.table::fread()` to handle 50GB+ without memory overflow
- Normalization of drug names using RxNorm crosswalk tables
- Biostatistical methods: regression analysis, time-series decomposition, Gini coefficient for spending inequality

### Tableau Dashboards

- **Affordability Tracker:** Year-over-year drug spending per beneficiary by state
- **Market Dynamics Board:** Brand vs. generic substitution rates, rebate trends, manufacturer concentration (HHI)
- **Biopharma Pipeline:** Clinical stage → launch correlation with CMS coverage decisions

---

## Key Findings

- Identified a sustained 8–12% annual increase in per-beneficiary Part D spending driven by specialty drugs
- Brand-to-generic substitution rates varied up to 3× across states, highlighting formulary policy disparities
- Top 1% of drugs accounted for >40% of total Medicare Part D expenditure

---

## Setup

### R Requirements

```r
install.packages(c("data.table", "dplyr", "ggplot2", "tidyr", "readr",
                   "stringr", "lubridate", "lme4", "broom"))
```

### Running the Analysis

```r
source("analysis/cms_analysis.R")
```

---

## File Structure

```
project2-cms-tracker/
├── README.md
├── analysis/
│   └── cms_analysis.R      # Main analysis script
├── data/
│   ├── raw/                # Raw CMS files (gitignored — too large)
│   └── processed/          # Aggregated summary tables
└── reports/
    └── white_paper_draft.md
```
