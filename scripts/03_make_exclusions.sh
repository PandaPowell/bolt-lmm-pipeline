#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source "configs/config.sh"

WORKDIR="work"
mkdir -p "$WORKDIR"

: "${CAUCASIAN:=f.22006.0.0}"  # default if not set in config

header=$(head -n 1 "$PHENOFILE" | tr "\t" "\n")
CAUCASIANc=$(echo "$header" | awk -v VAR="$CAUCASIAN" '$0==VAR{print NR}')
if [[ -z "$CAUCASIANc" ]]; then
  echo "Warning: ancestry field '$CAUCASIAN' not found; EU filter will be skipped." >&2
fi

# Non‑EU list (by f.22006.0.0 != 1)
if [[ -n "$CAUCASIANc" ]]; then
  cut -f "1,$CAUCASIANc" "$PHENOFILE" > "$WORKDIR/ukb-NonEU.tmp"
  awk 'NR>1{ if($2!=1) print $1 }' "$WORKDIR/ukb-NonEU.tmp" | sort | uniq > "$WORKDIR/ukb-NonEU.txt"
  rm -f "$WORKDIR/ukb-NonEU.tmp"
  echo "[03] Wrote $WORKDIR/ukb-NonEU.txt"
fi

# Withdrawals / exclusions
> "$WORKDIR/ukb-Exclude.txt"
if [[ -d "$CONSENT1" ]]; then
  if compgen -G "$CONSENT1/*.csv" > /dev/null; then
    cat "$CONSENT1"/*.csv | sort | uniq >> "$WORKDIR/ukb-Exclude.txt"
    echo "[03] Added withdrawals from $CONSENT1/*.csv"
  else
    echo "[03] No CSVs in $CONSENT1"
  fi
else
  echo "[03] CONSENT1 directory not found: $CONSENT1" >&2
fi

if [[ -f "$CONSENT2" ]]; then
  cut -f1 -d" " "$CONSENT2" | egrep '^\-' | sort | uniq >> "$WORKDIR/ukb-Exclude.txt" || true
  echo "[03] Added non-concordance IDs from sample file"
else
  echo "[03] CONSENT2 sample file not found: $CONSENT2" >&2
fi

# EU restriction
if [[ "${EU^^}" == "YES" && -f "$WORKDIR/ukb-NonEU.txt" ]]; then
  cat "$WORKDIR/ukb-NonEU.txt" >> "$WORKDIR/ukb-Exclude.txt"
  echo "[03] Appended Non‑EU IDs to exclusion list"
fi

# Deduplicate
if [[ -s "$WORKDIR/ukb-Exclude.txt" ]]; then
  sort "$WORKDIR/ukb-Exclude.txt" | uniq > "$WORKDIR/.ex.tmp" && mv "$WORKDIR/.ex.tmp" "$WORKDIR/ukb-Exclude.txt"
  echo "[03] Wrote $WORKDIR/ukb-Exclude.txt"
else
  echo "[03] Warning: exclusion list is empty"
fi
