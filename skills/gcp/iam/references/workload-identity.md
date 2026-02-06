# Workload Identity Federation Reference

## Overview

Workload Identity Federation enables external services to authenticate to GCP without service account keys. External workloads exchange their native credentials for short-lived GCP access tokens.

## GitHub Actions Setup

### Step 1: Create Workload Identity Pool

```bash
gcloud iam workload-identity-pools create github-pool \
  --location="global" \
  --display-name="GitHub Actions Pool"
```

### Step 2: Create Provider

```bash
gcloud iam workload-identity-pools providers create-oidc github-provider \
  --location="global" \
  --workload-identity-pool=github-pool \
  --display-name="GitHub Provider" \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository,attribute.actor=assertion.actor" \
  --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-condition="assertion.repository_owner=='YOUR_GITHUB_ORG'"
```

### Step 3: Grant Access

```bash
# Get the pool's full name
gcloud iam workload-identity-pools describe github-pool \
  --location="global" \
  --format="value(name)"

# Allow pool to impersonate a service account
gcloud iam service-accounts add-iam-policy-binding SA_EMAIL \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/github-pool/attribute.repository/ORG/REPO"
```

### Step 4: GitHub Actions Workflow

```yaml
name: Deploy
on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write  # Required for OIDC

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - id: auth
        uses: google-github-actions/auth@v2
        with:
          workload_identity_provider: 'projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/github-pool/providers/github-provider'
          service_account: 'SA_EMAIL'

      - uses: google-github-actions/setup-gcloud@v2

      - run: gcloud run deploy SERVICE --source . --region REGION
```

## AWS Workload Federation

### Create Provider for AWS

```bash
gcloud iam workload-identity-pools providers create-aws aws-provider \
  --location="global" \
  --workload-identity-pool=POOL \
  --account-id="AWS_ACCOUNT_ID" \
  --display-name="AWS Provider"
```

### Grant Access

```bash
gcloud iam service-accounts add-iam-policy-binding SA_EMAIL \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/POOL/attribute.aws_role/arn:aws:sts::AWS_ACCOUNT:assumed-role/ROLE"
```

## Azure AD Federation

### Create OIDC Provider for Azure

```bash
gcloud iam workload-identity-pools providers create-oidc azure-provider \
  --location="global" \
  --workload-identity-pool=POOL \
  --display-name="Azure Provider" \
  --issuer-uri="https://login.microsoftonline.com/TENANT_ID/v2.0" \
  --attribute-mapping="google.subject=assertion.sub"
```

## Attribute Mapping

Control which external identities map to which GCP identities:

| Source | Mapping |
|--------|---------|
| GitHub repo | `attribute.repository=assertion.repository` |
| GitHub actor | `attribute.actor=assertion.actor` |
| GitHub ref | `attribute.ref=assertion.ref` |
| AWS role ARN | `attribute.aws_role=assertion.arn` |
| OIDC subject | `google.subject=assertion.sub` |

## Attribute Conditions

Restrict which external identities can authenticate:

```bash
# Only specific repository
--attribute-condition="assertion.repository=='org/repo'"

# Only main branch
--attribute-condition="assertion.ref=='refs/heads/main'"

# Multiple conditions
--attribute-condition="assertion.repository_owner=='org' && assertion.ref=='refs/heads/main'"
```

## Management Commands

```bash
# List pools
gcloud iam workload-identity-pools list --location=global

# List providers
gcloud iam workload-identity-pools providers list \
  --workload-identity-pool=POOL --location=global

# Delete provider
gcloud iam workload-identity-pools providers delete PROVIDER \
  --workload-identity-pool=POOL --location=global

# Delete pool
gcloud iam workload-identity-pools delete POOL --location=global
```
