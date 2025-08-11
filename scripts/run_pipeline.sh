#!/bin/bash

set -euo pipefail
source "$(dirname "$0")/../configs/config.sh"

bash scripts/00_check_env.sh
bash scripts/01_make_covariates.sh
bash scripts/02_make_phenotype.sh
bash scripts/03_make_exclusions.sh
bash scripts/04_stage_reference.sh
bash scripts/05_build_bolt_cmd.sh

echo "Pipeline ready. To run BOLT:"
echo "bash work/BOLT-LMM.sh"
