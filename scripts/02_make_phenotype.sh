#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source "configs/config.sh"

WORKDIR="work"
mkdir -p "$WORKDIR"

if [[ -z "${PHENOTYPE:-}" ]]; then
  echo "[02] PHENOTYPE not set; skipping phenotype extraction" >&2
  exit 0
fi

header=$(head -n 1 "$PHENOFILE" | tr "\t" "\n")
PHENOTYPEc=$(echo "$header" | awk -v VAR="$PHENOTYPE" '$0==VAR{print NR}')
if [[ -z "$PHENOTYPEc" ]]; then
  echo "Error: PHENOTYPE '$PHENOTYPE' not found in PHENOFILE header" >&2
  exit 1
fi

cut -f "1,$PHENOTYPEc" "$PHENOFILE" > "$WORKDIR/ukb-Phenotype.txt"
# Prepend FID/IID
awk 'NR==1{$1="FID\tIID"; print; next} NR>1{print $1,$0}' OFS='\t' \
  "$WORKDIR/ukb-Phenotype.txt" > "$WORKDIR/.phe.tmp" && \
  mv "$WORKDIR/.phe.tmp" "$WORKDIR/ukb-Phenotype.txt"

echo "[02] Wrote $WORKDIR/ukb-Phenotype.txt"
