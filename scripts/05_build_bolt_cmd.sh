#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source "configs/config.sh"

WORKDIR="work"
mkdir -p "$WORKDIR" results

NOW=$(date +'%Y-%m-%d')
OUT="$NOW"_"$OUTDIR"
RESULTS_DIR="results/$OUT"
mkdir -p "$RESULTS_DIR"

# Determine BOLT binary at runtime inside the generated script
BOLT_BIN="bolt-icpc"
command -v bolt-icpc >/dev/null 2>&1 || BOLT_BIN="bolt"

outfile="$WORKDIR/BOLT-LMM.sh"
cat > "$outfile" <<EOF
#!/usr/bin/env bash
set -euo pipefail
COV="$WORKDIR/ukb-Covariates.txt"
PHE="$WORKDIR/ukb-Phenotype.txt"
PLINK="$PLINK_ROOT"
IMP="$BGEN_ROOT"
NOW="$NOW"
OUT="$OUT"
RESULTS_DIR="$RESULTS_DIR"
BOLT_BIN="$BOLT_BIN"

mkdir -p "\$RESULTS_DIR"

# Build command
cmd=("\$BOLT_BIN" \
  --bed="\$PLINK/ukb_cal_chr{1:22}_v2.bed" \
  --bim="\$PLINK/ukb_snp_chr{1:22}_v2.bim" \
  --fam="ukb_cal_all_corrected.fam" \
  --phenoFile="\$PHE" \
  --phenoCol="$PHENOTYPE" \
  --covarFile="\$COV" \
  --covarMaxLevels=30 )
EOF

# Append covariates
for C in "${cCOVARIATES[@]}"; do
  echo "cmd+=(--covarCol=$C)" >> "$outfile"
done
for Q in "${qCOVARIATES[@]}"; do
  echo "cmd+=(--qCovarCol=$Q)" >> "$outfile"
done

# PCs 1–20 as qCovarCol (as in original script)
echo "cmd+=(--qCovarCol=f.22009.0.{1:20})" >> "$outfile"

# Trailing options
cat >> "$outfile" <<'EOF'
cmd+=( \
  --LDscoresFile=/opt/tools/BOLT-LMM/tables/LDSCORE.1000G_EUR.tab.gz \
  --geneticMapFile=/opt/tools/BOLT-LMM/tables/genetic_map_hg19_withX.txt.gz \
  --lmmForceNonInf \
  --numThreads='"$THREADS"' \
  --statsFile="\$RESULTS_DIR/GWAS_OUTPUT.gz" \
  --bgenFile="\$IMP/ukb_imp_chr{1:22}_v3.bgen" \
  --bgenMinMAF=1e-3 \
  --bgenMinINFO=0.3 \
  --sampleFile="\$IMP/ukb_imp_chr1-chr22_v3.sample" \
  --statsFileBgenSnps="\$RESULTS_DIR/GWAS-OUTPUT-BGEN.gz" \
  --verboseStats )

# Optional removes if files exist
if [[ -s work/ukb-Exclude.txt ]]; then cmd+=(--remove=work/ukb-Exclude.txt); fi
if [[ -s bolt.in_plink_but_not_imputed.FID_IID.1022.txt ]]; then cmd+=(--remove=bolt.in_plink_but_not_imputed.FID_IID.1022.txt); fi

echo "Running: ${cmd[*]}" >&2
"${cmd[@]}"
EOF

chmod +x "$outfile"
echo "[05] Wrote $outfile"
