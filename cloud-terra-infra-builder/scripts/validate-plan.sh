#!/usr/bin/env bash
################################################################################
# validate-plan.sh
#
# Parses terraform plan output to detect destructive operations.
# Blocks destroy in prod unless FORCE_DESTROY=true.
#
# Usage:
#   ./scripts/validate-plan.sh <ENV> <PLAN_LOG_FILE>
################################################################################
set -euo pipefail

ENV="${1:?Usage: $0 <ENV> <PLAN_LOG_FILE>}"
PLAN_LOG="${2:?Usage: $0 <ENV> <PLAN_LOG_FILE>}"

FORCE_DESTROY="${FORCE_DESTROY:-false}"

echo "============================================="
echo " Plan Validation"
echo "============================================="
echo " Environment  : ${ENV}"
echo " Force Destroy: ${FORCE_DESTROY}"
echo "============================================="

# Count operations
CREATES=$(grep -c "will be created" "${PLAN_LOG}" 2>/dev/null || echo "0")
UPDATES=$(grep -c "will be updated" "${PLAN_LOG}" 2>/dev/null || echo "0")
DESTROYS=$(grep -c "will be destroyed" "${PLAN_LOG}" 2>/dev/null || echo "0")
REPLACES=$(grep -c "must be replaced" "${PLAN_LOG}" 2>/dev/null || echo "0")

echo ""
echo " Plan Summary:"
echo "   Creates  : ${CREATES}"
echo "   Updates  : ${UPDATES}"
echo "   Destroys : ${DESTROYS}"
echo "   Replaces : ${REPLACES}"
echo ""

# Guardrail: block destroy in prod
if [[ "${ENV}" == "prod" && "${DESTROYS}" -gt 0 && "${FORCE_DESTROY}" != "true" ]]; then
  echo "BLOCKED: Plan contains ${DESTROYS} destroy operation(s) in PROD."
  echo ""
  echo "To override, set FORCE_DESTROY=true and obtain VP-level approval."
  exit 1
fi

# Guardrail: warn on replace (replace = destroy + create)
if [[ "${ENV}" == "prod" && "${REPLACES}" -gt 0 ]]; then
  echo "WARNING: Plan contains ${REPLACES} replace operation(s) in PROD."
  echo "Replace operations will destroy and recreate resources."
  echo ""
fi

# Guardrail: block large-scale changes without explicit approval
TOTAL_DESTRUCTIVE=$((DESTROYS + REPLACES))
if [[ "${TOTAL_DESTRUCTIVE}" -gt 5 ]]; then
  echo "BLOCKED: Plan contains ${TOTAL_DESTRUCTIVE} destructive operations (>5 threshold)."
  echo "This requires explicit approval. Set FORCE_DESTROY=true after review."
  exit 1
fi

echo "Plan validation PASSED."
