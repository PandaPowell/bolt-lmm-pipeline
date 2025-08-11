#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source "configs/config.sh"

WORKDIR="work"
mkdir -p "$WORKDIR"

header=$(head -n 1 "$PHENOFILE" | tr "\t" "\n")

get_col() {
  local field="$1"
  local idx
  idx=$(echo "$header" | awk -v VAR="$field" '$0==VAR{print NR}')
  if [[ -z "$idx" ]]; then
    echo "Error: field '$field' not found in PHENOFILE header" >&2
    exit 1
  fi
  echo "$idx"
}

# Build column list: ID + categorical + quantitative + PCs
COLS=(1)

for C in "${cCOVARIATES[@]}"; do
  echo "[01] Locating categorical covariate: $C"
  COLS+=("$(get_col "$C")")
done

for Q in "${qCOVARIATES[@]}"; do
  echo "[01] Locating quantitative covariate: $Q"
  COLS+=("$(get_col "$Q")")
done

# PCs: from PC1 to PC40
PC1c=$(get_col "$PC1")
PC40c=$(( PC1c + 39 ))

# Compose cut list
IFS=, read -r -a _tmp <<< "${COLS[*]}"  # space->comma via join below
col_list=$(printf ",%s" "${COLS[@]}")
col_list=${col_list:1}  # drop leading comma
col_list="$col_list,$PC1c-$PC40c"

echo "[01] Cutting covariate columns: $col_list"
cut -f "$col_list" "$PHENOFILE" > "$WORKDIR/ukb-Covariates.txt"

# Transform genotyping array batch -> array type if present
ARRAY_HDR="f.22000.0.0"
ARRAYc=$(head -n 1 "$WORKDIR/ukb-Covariates.txt" | tr "\t" "\n" | awk -v VAR="$ARRAY_HDR" '$0==VAR{print NR}')
if [[ -n "${ARRAYc:-}" ]]; then
  echo "[01] Recoding genotyping array column ($ARRAY_HDR at col $ARRAYc)"
  awk -v VAR="$ARRAYc" 'NR==1{print; next} NR>1{ if($VAR<0){$VAR="1"} else if($VAR!="NA"){$VAR="2"}; print }' \
    OFS='\t' "$WORKDIR/ukb-Covariates.txt" > "$WORKDIR/.cov.tmp" && \
    mv "$WORKDIR/.cov.tmp" "$WORKDIR/ukb-Covariates.txt"
fi

# Prepend FID/IID columns (FID = IID = first column)
awk 'NR==1{$1="FID\tIID"; print; next} NR>1{print $1,$0}' OFS='\t' \
  "$WORKDIR/ukb-Covariates.txt" > "$WORKDIR/.cov.tmp" && \
  mv "$WORKDIR/.cov.tmp" "$WORKDIR/ukb-Covariates.txt"

echo "[01] Wrote $WORKDIR/ukb-Covariates.txt"
