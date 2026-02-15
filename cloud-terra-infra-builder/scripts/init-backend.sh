#!/usr/bin/env bash
################################################################################
# init-backend.sh
#
# Dynamically configures the Terraform remote backend for state isolation.
#
# State path pattern:
#   terraform-state/<ECOSYSTEM>/<APP_NAME>/<ENV>/terraform.tfstate
#
# Workspace name:
#   <ECOSYSTEM>-<APP_NAME>-<ENV>
#
# Usage:
#   ./scripts/init-backend.sh <ECOSYSTEM> <APP_NAME> <ENV> <STACK_DIR>
################################################################################
set -euo pipefail

ECOSYSTEM="${1:?Usage: $0 <ECOSYSTEM> <APP_NAME> <ENV> <STACK_DIR>}"
APP_NAME="${2:?Usage: $0 <ECOSYSTEM> <APP_NAME> <ENV> <STACK_DIR>}"
ENV="${3:?Usage: $0 <ECOSYSTEM> <APP_NAME> <ENV> <STACK_DIR>}"
STACK_DIR="${4:?Usage: $0 <ECOSYSTEM> <APP_NAME> <ENV> <STACK_DIR>}"

# Backend configuration
BACKEND_HOSTNAME="${TF_BACKEND_HOSTNAME:-artifactory.cib.echonet}"
ORG_PREFIX="${TF_BACKEND_ORG_PREFIX:-terraformbe-local}"

# Construct isolated state path
ORGANIZATION="${ECOSYSTEM,,}-${ORG_PREFIX}-${ENV}"
WORKSPACE="${ECOSYSTEM}-${APP_NAME}-${ENV}"

echo "============================================="
echo " Backend Configuration"
echo "============================================="
echo " Hostname    : ${BACKEND_HOSTNAME}"
echo " Organization: ${ORGANIZATION}"
echo " Workspace   : ${WORKSPACE}"
echo " Stack       : ${STACK_DIR}"
echo "============================================="

cd "${STACK_DIR}"

# Clean previous init to avoid stale state
rm -rf .terraform/terraform.tfstate

terraform init \
  -input=false \
  -backend-config="hostname=${BACKEND_HOSTNAME}" \
  -backend-config="organization=${ORGANIZATION}" \
  -backend-config="workspaces=[{name=\"${WORKSPACE}\"}]"

echo "Backend initialized: ${WORKSPACE}"
