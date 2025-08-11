#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source "configs/config.sh"

copy_if_missing() {
  local src="$1" dst="$2"
  if [[ -f "$dst" ]]; then
    echo "[04] Exists: $dst"
  else
    if [[ -f "$src" ]]; then
      cp "$src" "$dst"
      echo "[04] Copied: $src -> $dst"
    else
      echo "[04] Warning: missing source $src" >&2
    fi
  fi
}

copy_if_missing "$ORIGIN/ukb_cal_all_corrected.fam" "ukb_cal_all_corrected.fam"
copy_if_missing "$ORIGIN/bolt.in_plink_but_not_imputed.FID_IID.1022.txt" "bolt.in_plink_but_not_imputed.FID_IID.1022.txt"
