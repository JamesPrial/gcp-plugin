---
name: gcp-iam
description: This skill should be used when the user asks about "IAM roles", "service accounts", "GCP permissions", "workload identity", "access control in GCP", "role bindings", "custom roles", "service account keys", or needs to manage identity and access on Google Cloud Platform.
version: 0.1.0
---

# GCP Identity and Access Management (IAM)

## Core Concepts

- **Principal**: Who (user, service account, group, domain)
- **Role**: Set of permissions (viewer, editor, admin, or custom)
- **Policy Binding**: Connects principal + role on a resource
- **Resource Hierarchy**: Organization > Folder > Project > Resource (policies inherit downward)

## Service Accounts

### Create and Manage

```bash
# Create a service account
gcloud iam service-accounts create SA_NAME \
  --display-name="Description" \
  --project=PROJECT_ID

# List service accounts
gcloud iam service-accounts list --project=PROJECT_ID

# Describe a service account
gcloud iam service-accounts describe SA_EMAIL
```

### Grant Roles to a Service Account

```bash
# Grant a role at project level
gcloud projects add-iam-policy-binding PROJECT_ID \
  --member="serviceAccount:SA@PROJECT.iam.gserviceaccount.com" \
  --role="roles/ROLE_NAME"

# Grant Cloud Run invoker role
gcloud run services add-iam-policy-binding SERVICE \
  --member="serviceAccount:SA@PROJECT.iam.gserviceaccount.com" \
  --role="roles/run.invoker" \
  --region=REGION
```

### Impersonation (Preferred Over Keys)

```bash
# Allow a user to impersonate a SA
gcloud iam service-accounts add-iam-policy-binding SA_EMAIL \
  --member="user:USER@DOMAIN.com" \
  --role="roles/iam.serviceAccountTokenCreator"

# Use impersonation in gcloud
gcloud config set auth/impersonate_service_account SA_EMAIL
```

### Service Account Keys (Avoid When Possible)

```bash
# Create a key (prefer workload identity or impersonation instead)
gcloud iam service-accounts keys create key.json --iam-account=SA_EMAIL

# List keys
gcloud iam service-accounts keys list --iam-account=SA_EMAIL

# Delete a key
gcloud iam service-accounts keys delete KEY_ID --iam-account=SA_EMAIL
```

## Role Bindings

### Common Predefined Roles

| Role | Description |
|------|-------------|
| `roles/viewer` | Read-only access to all resources |
| `roles/editor` | Read-write access (excludes IAM) |
| `roles/owner` | Full access including IAM |
| `roles/run.invoker` | Invoke Cloud Run services |
| `roles/run.admin` | Full Cloud Run management |
| `roles/cloudfunctions.invoker` | Invoke Cloud Functions |
| `roles/storage.objectViewer` | Read GCS objects |
| `roles/storage.objectAdmin` | Full GCS object management |
| `roles/cloudsql.client` | Connect to Cloud SQL |
| `roles/bigquery.dataViewer` | Read BigQuery data |
| `roles/bigquery.jobUser` | Run BigQuery jobs |
| `roles/container.developer` | Deploy to GKE |
| `roles/iam.serviceAccountUser` | Act as a service account |

### View and Manage Policies

```bash
# View IAM policy for a project
gcloud projects get-iam-policy PROJECT_ID

# Add a binding
gcloud projects add-iam-policy-binding PROJECT_ID \
  --member="user:EMAIL" --role="roles/ROLE"

# Remove a binding
gcloud projects remove-iam-policy-binding PROJECT_ID \
  --member="user:EMAIL" --role="roles/ROLE"
```

## Least Privilege Principles

1. **Use predefined roles** rather than primitive roles (viewer/editor/owner)
2. **Grant at the narrowest scope** (resource > project > folder > org)
3. **Use service accounts** for application identities, not user accounts
4. **Prefer workload identity** over service account keys
5. **Review with Policy Analyzer**: `gcloud asset analyze-iam-policy`
6. **Use IAM Conditions** for time-based or attribute-based access

## Workload Identity Federation

Enable external services (GitHub Actions, AWS, Azure) to authenticate to GCP without service account keys.

For detailed workload identity setup, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/iam/references/workload-identity.md`.
For complete roles reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/iam/references/roles-permissions.md`.
For service account management details, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/iam/references/service-accounts.md`.
