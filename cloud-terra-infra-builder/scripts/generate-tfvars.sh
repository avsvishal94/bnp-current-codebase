#!/usr/bin/env bash
################################################################################
# generate-tfvars.sh
#
# Merges tfvars layers in priority order (last wins):
#   1. env-config/defaults/${ENV}.tfvars          (tier defaults)
#   2. env-config/ecosystems/${ECOSYSTEM}/common.tfvars (ecosystem shared)
#   3. env-config/ecosystems/${ECOSYSTEM}/${ENV}/override.tfvars (env override)
#   4. Jenkins parameter overrides (passed as key=value args)
#
# Output: generated.auto.tfvars in the stack directory
#
# Usage:
#   ./scripts/generate-tfvars.sh <ECOSYSTEM> <ENV> <STACK_DIR> [KEY=VALUE ...]
################################################################################
set -euo pipefail

ECOSYSTEM="${1:?Usage: $0 <ECOSYSTEM> <ENV> <STACK_DIR> [KEY=VALUE ...]}"
ENV="${2:?Usage: $0 <ECOSYSTEM> <ENV> <STACK_DIR> [KEY=VALUE ...]}"
STACK_DIR="${3:?Usage: $0 <ECOSYSTEM> <ENV> <STACK_DIR> [KEY=VALUE ...]}"
shift 3

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUTPUT="${STACK_DIR}/generated.auto.tfvars"

echo "# ============================================="
echo "# Auto-generated tfvars — DO NOT EDIT MANUALLY"
echo "# Ecosystem : ${ECOSYSTEM}"
echo "# Environment: ${ENV}"
echo "# Generated  : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "# ============================================="

# Collect tfvars files in merge order
TFVAR_FILES=()

DEFAULTS="${REPO_ROOT}/env-config/defaults/${ENV}.tfvars"
if [[ -f "${DEFAULTS}" ]]; then
  TFVAR_FILES+=("${DEFAULTS}")
fi

COMMON="${REPO_ROOT}/env-config/ecosystems/${ECOSYSTEM}/common.tfvars"
if [[ -f "${COMMON}" ]]; then
  TFVAR_FILES+=("${COMMON}")
fi

OVERRIDE="${REPO_ROOT}/env-config/ecosystems/${ECOSYSTEM}/${ENV}/override.tfvars"
if [[ -f "${OVERRIDE}" ]]; then
  TFVAR_FILES+=("${OVERRIDE}")
fi

# Start building the merged output
# We use associative array to deduplicate (last write wins)
declare -A VARS

# Parse each tfvars file
for f in "${TFVAR_FILES[@]}"; do
  echo "# Merging: ${f}" >&2
  while IFS= read -r line; do
    # Skip comments and empty lines
    [[ "${line}" =~ ^[[:space:]]*# ]] && continue
    [[ "${line}" =~ ^[[:space:]]*$ ]] && continue

    # Extract key from lines like: key = value or key = "value"
    if [[ "${line}" =~ ^[[:space:]]*([a-zA-Z_][a-zA-Z0-9_]*)[[:space:]]*= ]]; then
      key="${BASH_REMATCH[1]}"
      VARS["${key}"]="${line}"
    fi
  done < "${f}"
done

# Apply Jenkins parameter overrides (KEY=VALUE format)
for override in "$@"; do
  if [[ "${override}" =~ ^([a-zA-Z_][a-zA-Z0-9_]*)=(.+)$ ]]; then
    key="${BASH_REMATCH[1]}"
    val="${BASH_REMATCH[2]}"
    # Quote strings, leave numbers bare
    if [[ "${val}" =~ ^[0-9]+$ ]]; then
      VARS["${key}"]="${key} = ${val}"
    else
      VARS["${key}"]="${key} = \"${val}\""
    fi
    echo "# Override: ${key}=${val}" >&2
  fi
done

# Write merged output
{
  echo "################################################################################"
  echo "# Auto-generated tfvars — DO NOT EDIT MANUALLY"
  echo "# Ecosystem  : ${ECOSYSTEM}"
  echo "# Environment: ${ENV}"
  echo "# Generated  : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "################################################################################"
  echo ""

  # Sort keys for deterministic output
  for key in $(echo "${!VARS[@]}" | tr ' ' '\n' | sort); do
    echo "${VARS[${key}]}"
  done
} > "${OUTPUT}"

echo "# Written: ${OUTPUT}" >&2
echo "${OUTPUT}"
