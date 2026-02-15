# Operational Workflow

## Architecture Overview

```
cloud-terra-infra-builder/
├── platform/                          # LAYER 1: Never changes
│   ├── versions.tf                    #   Terraform + provider versions
│   ├── provider.tf                    #   cibcloud provider config
│   ├── variables.tf                   #   Platform variables with validation
│   ├── locals.tf                      #   Naming prefix + common tags
│   └── outputs.tf                     #   Exports for downstream modules
│
├── modules/                           # LAYER 2: Reusable workload modules
│   ├── redhatvm/
│   │   ├── variables.tf               #   Flat vars (no complex objects)
│   │   ├── main.tf                    #   cibcloud_redhat_vmware_iv2
│   │   └── outputs.tf                 #   VM IDs, names
│   ├── apache/
│   │   ├── variables.tf
│   │   ├── main.tf                    #   cibcloud_apache_web_iv2
│   │   └── outputs.tf                 #   Apache IDs, port, domain
│   └── lb/
│       ├── variables.tf
│       ├── main.tf                    #   cibcloud_avi_lb_iv2
│       └── outputs.tf                 #   LB ID, name
│
├── stacks/                            # LAYER 3: Composition (what to build)
│   └── app-stack/
│       ├── main.tf                    #   Wires platform + modules
│       ├── variables.tf               #   All inputs (flat, Jenkins-friendly)
│       └── outputs.tf                 #   Aggregated outputs
│
├── env-config/                        # LAYER 4: Values only
│   ├── defaults/                      #   Tier defaults (dev/stg/prod)
│   │   ├── dev.tfvars
│   │   ├── stg.tfvars
│   │   └── prod.tfvars
│   └── ecosystems/                    #   Per-ecosystem overrides
│       └── PB-GLOBALPRIMEDB/
│           ├── common.tfvars          #   Shared across all envs
│           ├── dev/override.tfvars
│           ├── stg/override.tfvars
│           └── prod/override.tfvars
│
├── scripts/                           # LAYER 5: Pipeline automation
│   ├── generate-tfvars.sh             #   Merges config layers
│   ├── init-backend.sh                #   Dynamic backend init
│   ├── validate-plan.sh               #   Destroy guardrails
│   └── drift-detect.sh                #   Drift detection
│
├── policies/                          # Guardrail policies
│   ├── naming.tf
│   └── guardrails.tf
│
├── Jenkinsfile                        # CI/CD pipeline
├── MIGRATION.md                       # Migration plan
└── OPERATIONS.md                      # This file
```

---

## How Users Provision Infrastructure

### Workflow 1: Standard Deployment (Jenkins UI)

1. Open Jenkins job `cloud-terra-infra-builder`
2. Click "Build with Parameters"
3. Fill in:
   - `ECOSYSTEM` = `PB-GLOBALPRIMEDB`
   - `ENV` = `dev`
   - `APP_NAME` = `globalprimedb`
   - `STACK` = `app-stack`
   - `ACTION` = `plan`
4. Review plan output
5. Re-run with `ACTION` = `apply`
6. Approve at gate

### Workflow 2: Scale Up (Jenkins UI)

Same as above, but override specific parameters:
- `VM_COUNT` = `5`
- `VM_CPU` = `16`
- `VM_RAM` = `32`

Only the overridden values change. Everything else comes from config files.

### Workflow 3: API / Portal Trigger

```bash
curl -X POST "https://jenkins.cib.echonet/job/cloud-terra-infra-builder/buildWithParameters" \
  --user "${USER}:${TOKEN}" \
  --data-urlencode "ECOSYSTEM=PB-GLOBALPRIMEDB" \
  --data-urlencode "ENV=dev" \
  --data-urlencode "APP_NAME=globalprimedb" \
  --data-urlencode "STACK=app-stack" \
  --data-urlencode "ACTION=apply" \
  --data-urlencode "VM_COUNT=3"
```

### Workflow 4: Onboard a New Ecosystem

```bash
# 1. Create ecosystem config directory
mkdir -p env-config/ecosystems/PB-NEWAPP/{dev,stg,prod}

# 2. Create common.tfvars
cat > env-config/ecosystems/PB-NEWAPP/common.tfvars <<'EOF'
ecosystem   = "PB-NEWAPP"
region      = "EMEA"
country     = "GB"
owner_uid   = "H30042"
vm_site     = "LDN"
vm_timezone = "Europe/London"
EOF

# 3. Create per-env overrides
cat > env-config/ecosystems/PB-NEWAPP/dev/override.tfvars <<'EOF'
env           = "dev"
app_name      = "newapp"
vm_name       = "newapp-dev"
apache_domain = "dev.newapp.cib.echonet"
lb_name       = "dev-newapp-lb"
EOF

# 4. Commit and push — no Terraform code changes needed
# 5. Run Jenkins with ECOSYSTEM=PB-NEWAPP, ENV=dev, APP_NAME=newapp
```

### Workflow 5: Drift Detection (Scheduled)

Configure Jenkins cron trigger for prod:
```groovy
// In Jenkins job config > Build Triggers > Build periodically
// Run daily at 6 AM UTC for prod drift detection
H 6 * * * % ACTION=drift-detect;ECOSYSTEM=PB-GLOBALPRIMEDB;ENV=prod;APP_NAME=globalprimedb;STACK=app-stack
```

---

## tfvars Merge Order (Priority)

```
LOWEST   env-config/defaults/dev.tfvars              (tier baseline)
    ↓    env-config/ecosystems/PB-X/common.tfvars    (ecosystem shared)
    ↓    env-config/ecosystems/PB-X/dev/override.tfvars  (env specific)
HIGHEST  Jenkins parameter overrides (VM_COUNT=5)    (runtime override)
```

Last value wins. This means:
- Defaults set safe baselines for each tier
- Ecosystem common sets org-specific values (region, owner, site)
- Env overrides set environment-specific names and domains
- Jenkins parameters allow one-off scaling without config file changes

---

## State Isolation

Each deployment gets its own isolated state:

```
Backend organization: pb-globalprimedb-terraformbe-local-dev
Workspace name:       PB-GLOBALPRIMEDB-globalprimedb-dev

State path:
  terraform-state/PB-GLOBALPRIMEDB/globalprimedb/dev/terraform.tfstate
```

Teams cannot accidentally modify another team's infrastructure.

---

## Approval Matrix

| Environment | Action  | Approvers                    |
|-------------|---------|------------------------------|
| dev         | apply   | Any team member              |
| stg         | apply   | infra-leads, dev-leads       |
| prod        | apply   | infra-leads, vp-approvers    |
| prod        | destroy | vp-approvers ONLY            |
| any         | plan    | No approval needed           |

---

## Guardrails Summary

| Guardrail | Enforcement Point | Behavior |
|-----------|-------------------|----------|
| Destroy in prod blocked | validate-plan.sh + Jenkinsfile | Hard block unless FORCE_DESTROY=true |
| >5 destructive ops blocked | validate-plan.sh | Hard block, requires review |
| Dev over-provisioning | policies/guardrails.tf | Warning during plan |
| RAM < CPU check | policies/guardrails.tf | Warning during plan |
| Variable format validation | platform/variables.tf | Hard block at plan time |
| Parameter validation | Jenkinsfile | Hard block before init |

---

## Adding a New Workload Module

1. Create `modules/<name>/` with `variables.tf`, `main.tf`, `outputs.tf`
2. Use flat variables only (no nested objects)
3. Accept `name_prefix` and `tags` from platform layer
4. Add module call in the relevant stack's `main.tf`
5. Add corresponding variables to the stack's `variables.tf`
6. Add Jenkins parameters if runtime override is needed
7. Add defaults to `env-config/defaults/*.tfvars`
