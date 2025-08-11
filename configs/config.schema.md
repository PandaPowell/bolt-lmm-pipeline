Configuration Schema for BOLT-LMM Pipeline

This document defines all variables expected in configs/config.sh.
It is written in Markdown for readability, but each variable is shown in a format that can be easily adapted to Bash.

Variables

PHENOFILE

Type: Path (string)

Description: Absolute path to the UK Biobank phenotype file.

Example:

PHENOFILE="/data/ukb/data/67864-2009984-45839/r/ukb45839.tab"

CONSENT1

Type: Path (string)

Description: Path to participant withdrawals list.

Example:

CONSENT1="/data/ukb/participant_withdrawals/"

CONSENT2

Type: Path (string)

Description: Path to BGEN sample file.

Example:

CONSENT2="/data/ukb/bulk-data/22828/v3/ukb_imp_chr1-chr22_v3.sample"

ORIGIN

Type: Path (string)

Description: Path to directory containing the original pipeline scripts.

Example:

ORIGIN="/opt/scripts/BoltScript"

PHENOTYPE

Type: String

Description: Phenotype UDI (UKBB field ID).

Example:

PHENOTYPE="f.23236.2.0"

EU

Type: Enum ["YES", "NO"]

Description: Restrict to European-ancestry individuals if YES.

Example:

EU="YES"

Usage

Copy these definitions into your configs/config.sh.

Ensure all file paths exist and are readable.

Run the pipeline:

bash scripts/run_pipeline.sh
bash work/BOLT-LMM.sh
