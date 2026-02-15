# Migration Plan: Legacy → Platform Architecture

## Pre-Migration Checklist

- [ ] Backup all existing Terraform state files
- [ ] Document current resource inventory (`terraform state list` per workspace)
- [ ] Freeze all deployments during migration window
- [ ] Notify all teams of maintenance window

---

## Phase 1: State Inventory (Day 1)

Run against each existing workspace to capture current state:

```bash
# For each environment
for ENV in dev stg prod; do
  cd stacks/app-stack
  terraform init \
    -backend-config="hostname=artifactory.cib.echonet" \
    -backend-config="organization=pbgbplprimedb-terraformbe-local-${ENV}" \
    -backend-config="workspaces.name=${ENV}-app"
  terraform state list > ../../migration/state-${ENV}.txt
  terraform state pull > ../../migration/state-${ENV}.json
  cd ../..
done
```

---

## Phase 2: State Migration (Day 2)

The refactored code changes module paths. Terraform will see old module addresses
as destroys and new addresses as creates. Use `terraform state mv` to remap:

```bash
# VM resources: old path → new path
terraform state mv \
  'module.vm.cibcloud_redhat_vmware_iv2.vm' \
  'module.vm.cibcloud_redhat_vmware_iv2.vm'

# Apache resources: old path → new path
terraform state mv \
  'module.apache.cibcloud_apache_web_iv2.apache' \
  'module.apache.cibcloud_apache_web_iv2.apache'
```

Because our refactored modules keep the same resource type and logical name
(`cibcloud_redhat_vmware_iv2.vm`, `cibcloud_apache_web_iv2.apache`), the
state addresses remain identical. The key difference is the module source
path change, which Terraform handles without state moves.

**Critical:** The LB module is NEW (was never deployed). No state migration needed.

### What changes require state moves

| Change | State Move Required? |
|--------|---------------------|
| Module source path (`../../workloads/` → `../../modules/`) | NO — Terraform tracks by resource address, not source path |
| Resource naming (`${name}-${count.index}` → `${prefix}-${name}-${format(...)}`) | YES — `name` attribute changes, but resource address stays same. Plan will show in-place update, not destroy/create |
| New LB module added | NO — net new resource, will be created |
| New platform outputs | NO — outputs don't affect state |

### VM Name Change Handling

The VM name pattern changes from `devvm-0` to `PB-GLOBALPRIMEDB-dev-globalprimedb-devvm-00`.
This is an **attribute change**, not an address change. Terraform will plan an **in-place update**
if `cibcloud_redhat_vmware_iv2` supports `name` updates. If name is a ForceNew attribute:

```bash
# Option A: Accept the recreate (recommended for dev/stg)
# Just run plan/apply — VMs will be replaced

# Option B: Import with new name (for prod — zero downtime)
# 1. Rename VM in cibcloud console first
# 2. Then apply — no changes detected
```

---

## Phase 3: Backend Migration (Day 2)

Old workspace naming: `${ENV}-app`
New workspace naming: `${ECOSYSTEM}-${APP_NAME}-${ENV}`

```bash
# Initialize with new backend config
./scripts/init-backend.sh PB-GLOBALPRIMEDB globalprimedb dev stacks/app-stack

# Migrate state from old workspace to new
terraform state pull > /tmp/state-backup.json  # from old
terraform state push /tmp/state-backup.json     # to new
```

---

## Phase 4: Validate (Day 3)

For each environment, run plan and confirm zero changes (except new LB):

```bash
# Generate tfvars
./scripts/generate-tfvars.sh PB-GLOBALPRIMEDB dev stacks/app-stack

# Init with new backend
./scripts/init-backend.sh PB-GLOBALPRIMEDB globalprimedb dev stacks/app-stack

# Plan — expect ONLY the new LB resource as "to be created"
cd stacks/app-stack
terraform plan
```

Expected output:
```
Plan: 1 to add, 0 to change, 0 to destroy.
  + module.lb.cibcloud_avi_lb_iv2.lb
```

---

## Phase 5: Apply New LB (Day 3)

```bash
# Apply in order: dev → stg → prod
# Each requires approval via Jenkins pipeline
```

---

## Rollback Plan

If migration fails at any point:

1. State files are backed up in `migration/state-*.json`
2. Push old state back: `terraform state push migration/state-${ENV}.json`
3. Old code is in git history — revert commit
4. Old workspace names still exist in Artifactory backend

---

## Post-Migration

- [ ] Delete old workspace entries after 30-day soak period
- [ ] Update Jenkins job configurations to use new pipeline
- [ ] Train teams on new parameter-driven workflow
- [ ] Set up scheduled drift detection (prod: daily, stg: weekly)
