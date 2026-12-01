# Predictive Multiplicity in Survival Models

This repository contains the code, datasets, and reproducible experimental pipeline for the paper **"Predictive Multiplicity in Survival Models: A Method for Quantifying Model Uncertainty in Predictive Maintenance Applications"**.

## Overview

In predictive maintenance, survival models with nearly identical aggregate performance (e.g., Concordance index) can yield conflicting failure risk predictions for individual assets. We formalize and quantify this phenomenon using three survival multiplicity metrics—**ambiguity**, **discrepancy**, and **obscurity**—across 22,500 Random Survival Forest (RSF) configurations on six industrial benchmarks.

## Benchmark Datasets

| Dataset | Application Domain | Features ($P$) | Censoring (%) | Max Time ($T_{\max}$) |
| :--- | :--- | :---: | :---: | :---: |
| `FD001` | Turbofan Engine | 16 | 17.0% | 250.0 |
| `FD002` | Turbofan Engine | 16 | 16.9% | 250.0 |
| `FD003` | Turbofan Engine | 16 | 37.0% | 250.0 |
| `FD004` | Turbofan Engine | 16 | 41.8% | 250.0 |
| `SCANIA` | Heavy-Duty Truck Fleet | 20 | 80.0% | 473.0 |
| `NASA` | Rotating Machinery | 16 | 84.5% | 950.0 |

## Key Results

### Multiplicity Surface Across Continuous Tolerances

![Predictive Multiplicity Heatmap](figures/heatmap.png)

### Summary at $\epsilon = 0.05$ and $\delta = 0.05$

| Dataset | Best $C$-index | Ambiguity ($A$) | Discrepancy ($D$) | Obscurity ($O$) |
| :--- | :---: | :---: | :---: | :---: |
| `FD001` | 0.892 | 0.850 | 0.550 | 0.016 |
| `FD002` | 0.754 | 1.000 | 0.865 | 0.489 |
| `FD003` | 0.910 | 1.000 | 0.950 | 0.699 |
| `FD004` | 0.833 | 1.000 | 0.860 | 0.519 |
| `SCANIA` | 0.853 | 0.915 | 0.580 | 0.410 |
| `NASA` | 0.960 | 0.870 | 0.510 | 0.315 |

## Repository Structure

- `data/` — Preprocessed benchmark datasets (`train_FD001.csv`–`train_FD004.csv`, `train_scania.csv`, `train_bearing.csv`).
- `R/` — Modular R scripts for task creation (`task.R`), data splitting (`data_split.R`), RSF modeling (`modeling.R`), grid training (`batch_train_runner.R`), and multiplicity metrics (`pms_on_crank.R`).
- `results/` — Trained 22,500-configuration RSF outputs (`perf_*_rfsrc.rds`, `crank_*_rfsrc.rds`, `resp_*_rfsrc.rds`).
- `figures/` — Generated visualizations (`heatmap.png`).
- `reproduce_results.R` — Reproduces all tables and `figures/heatmap.png` from `results/`.

## Reproducing the Results

1. Install the required R packages:
   ```r
   source("R/install_packages.R")
   ```
2. Run the full reproduction script to generate tables and `figures/heatmap.png`:
   ```bash
   Rscript reproduce_results.R
   ```
3. To re-train the 22,500-configuration grid from scratch for any dataset:
   ```r
   source("R/batch_train_runner.R")
   run_experiment("FD001", "rfsrc")
   ```
