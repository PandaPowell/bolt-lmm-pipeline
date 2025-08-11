#!/bin/bash

# User edits this and saves as configs/config.sh (ignored by git)
PHENOFILE="/path/to/ukb45839.tab"
CONSENT1="/path/to/participant_withdrawals/"
CONSENT2="/path/to/ukb_imp_chr1-chr22_v3.sample"
ORIGIN="/opt/scripts/BoltScript"    # location of reference .fam & exclusion template

PHENOTYPE="f.23236.2.0"
EU="YES"

# Categorical covariates
cCOVARIATES=("f.22000.0.0" "f.31.0.0" "f.54.0.0")

# Quantitative covariates
qCOVARIATES=("f.21022.0.0")

# PC start (PC1 through PC40 implied)
PC1="f.22009.0.1"

# UKB plink/bgen roots (paths only, not files)
PLINK_ROOT="/data/ukb/bulk-data/22418/v2"
BGEN_ROOT="/data/ukb/bulk-data/22828/v3"

THREADS=8
OUTDIR="GWAS_OUTPUT"
