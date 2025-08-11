BOLT-LMM Pipeline

Minimal instructions for preparing inputs and running BOLT-LMM on UK Biobank–formatted data.

Overview

This bash-based pipeline extracts covariates, phenotype, and exclusion lists from a UKB-like phenotype table, then writes a ready-to-run BOLT-LMM.sh command. Outputs are organized in a dated results folder.

Requirements

Linux/macOS with bash

coreutils, awk, grep, sed

BOLT-LMM and PLINK/PLINK2 on PATH

Access to UKB phenotype table and genotype resources (not included)

Install (Conda)

conda env create -f envs/environment.yml
conda activate bolt-lmm-pipeline

Setup

Copy and edit the configuration.

cp configs/config.example.sh configs/config.sh
$EDITOR configs/config.sh

Set paths for PHENOFILE, CONSENT1, CONSENT2, ORIGIN, PLINK_ROOT, BGEN_ROOT, and choose PHENOTYPE and EU. Adjust covariates if needed.

Run

Generate inputs and the BOLT command.

bash scripts/run_pipeline.sh

Launch BOLT-LMM.

bash work/BOLT-LMM.sh

Outputs appear under results/DATE_GWAS_OUTPUT/.

Repository layout

├─ configs/               # config.example.sh (copy to config.sh)
├─ envs/                  # environment.yml, Dockerfile (optional)
├─ scripts/               # step scripts + run_pipeline.sh
├─ examples/              # tiny fabricated files for smoke tests
├─ work/                  # intermediates (created at run time)
└─ results/               # outputs (created at run time)
