#!/usr/bin/env bash
################################################################################
# drift-detect.sh
#
# Runs terraform plan in drift-detection mode (no changes, just detect).
# Returns exit code 2 if drift is found, 0 if clean, 1 on error.
#
# Usage:
#   ./scripts/drift-detect.sh <STACK_DIR>
################################################################################
set -uo pipefail

STACK_DIR="${1:?Usage: $0 <STACK_DIR>}"

echo "============================================="
echo " Drift Detection"
echo " Stack: ${STACK_DIR}"
echo "============================================="

cd "${STACK_DIR}"

# Run plan in detailed-exitcode mode
# Exit code 0 = no changes, 1 = error, 2 = changes detected
terraform plan -detailed-exitcode -input=false -no-color 2>&1 | tee drift-report.txt
EXIT_CODE=${PIPESTATUS[0]}

case ${EXIT_CODE} in
  0)
    echo ""
    echo "DRIFT STATUS: CLEAN — no drift detected."
    ;;
  2)
    echo ""
    echo "DRIFT STATUS: DRIFT DETECTED — infrastructure has diverged from state."
    echo "Review drift-report.txt for details."
    ;;
  *)
    echo ""
    echo "DRIFT STATUS: ERROR — plan failed with exit code ${EXIT_CODE}."
    ;;
esac

exit ${EXIT_CODE}
