#!/bin/bash
set -euo pipefail
cd $(dirname "$0")/.."

source "configs/config.sh"

echo "[00] Checking tools and paths…"

need_bins=(awk cut sort uniq egrep tr head grep sed)

# Choose a BOLT binary
BOLT_BIN=""
if command -v bolt-icpc >/dev/null 2>&1; then
  BOLT_BIN="bolt-icpc"
elif command -v bolt >/dev/null 2>&1; then
  BOLT_BIN="bolt"
fi

need_bins+=("${BOLT_BIN:-bolt-icpc}" plink2)

for b in "${need_bins[@]}"; do
  if ! command -v "$b" >/dev/null 2>&1; then
    echo "Missing tool: $b" >&2
    exit 1
  fi
done

echo "Using BOLT binary: ${BOLT_BIN}"

# Required files/dirs
[[ -f "$PHENOFILE" ]] || { echo "PHENOFILE not found: $PHENOFILE" >&2; exit 1; }
[[ -d "$PLINK_ROOT" ]] || echo "Warning: PLINK_ROOT not found: $PLINK_ROOT" >&2
[[ -d "$BGEN_ROOT" ]]  || echo "Warning: BGEN_ROOT not found:  $BGEN_ROOT" >&2
[[ -d "$ORIGIN" ]]     || echo "Warning: ORIGIN not found:     $ORIGIN" >&2
[[ -f "$CONSENT2" ]]   || echo "Warning: CONSENT2 sample not found: $CONSENT2" >&2
if [[ ! -d "$CONSENT1" ]]; then
  echo "Warning: CONSENT1 directory not found: $CONSENT1" >&2
fi

mkdir -p work results

echo "[00] OK""
