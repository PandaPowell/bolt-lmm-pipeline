# BOLT-LMM Pipeline

Minimal instructions for preparing inputs and running **BOLT-LMM** on UK Biobank–formatted data.

---

## Overview

This bash-based pipeline:

- Extracts covariates, phenotype, and exclusion lists from a UKB-like phenotype table
- Writes a ready-to-run `BOLT-LMM.sh` command
- Organizes outputs in a dated `results/` folder

---

## Requirements

- **Linux/macOS** with bash
- `coreutils`, `awk`, `grep`, `sed`
- **BOLT-LMM** and **PLINK/PLINK2** available in `PATH`
- Access to UKB phenotype table and genotype resources *(not included)*

---

## Install (Conda)

```bash
conda env create -f envs/environment.yml
conda activate bolt-lmm-pipeline
