# Service Accounts Reference

## Lifecycle Management

```bash
# Create
gcloud iam service-accounts create SA_NAME \
  --display-name="Human-readable name" \
  --description="Purpose of this SA" \
  --project=PROJECT_ID

# List
gcloud iam service-accounts list --project=PROJECT_ID

# Describe
gcloud iam service-accounts describe SA_EMAIL

# Update display name
gcloud iam service-accounts update SA_EMAIL \
  --display-name="New name"

# Disable (preserve, prevent use)
gcloud iam service-accounts disable SA_EMAIL

# Enable
gcloud iam service-accounts enable SA_EMAIL

# Delete
gcloud iam service-accounts delete SA_EMAIL
```

## Key Management (Prefer Workload Identity Instead)

```bash
# Create key (downloads JSON file)
gcloud iam service-accounts keys create key.json \
  --iam-account=SA_EMAIL

# List keys
gcloud iam service-accounts keys list --iam-account=SA_EMAIL

# Delete a key
gcloud iam service-accounts keys delete KEY_ID --iam-account=SA_EMAIL
```

**Key rotation best practices:**
1. Create new key
2. Update applications to use new key
3. Verify old key is no longer in use
4. Delete old key
5. Target: rotate every 90 days

## Impersonation

Impersonation allows acting as a service account without downloading keys.

```bash
# Grant impersonation permission
gcloud iam service-accounts add-iam-policy-binding SA_EMAIL \
  --member="user:ADMIN@DOMAIN.com" \
  --role="roles/iam.serviceAccountTokenCreator"

# Configure gcloud to impersonate
gcloud config set auth/impersonate_service_account SA_EMAIL

# Use inline
gcloud compute instances list --impersonate-service-account=SA_EMAIL

# Clear impersonation
gcloud config unset auth/impersonate_service_account
```

## Common Service Account Patterns

### Cloud Run Service Account

```bash
# Create dedicated SA for a Cloud Run service
gcloud iam service-accounts create my-service-sa \
  --display-name="My Service SA"

# Grant necessary roles
gcloud projects add-iam-policy-binding PROJECT \
  --member="serviceAccount:my-service-sa@PROJECT.iam.gserviceaccount.com" \
  --role="roles/cloudsql.client"

gcloud projects add-iam-policy-binding PROJECT \
  --member="serviceAccount:my-service-sa@PROJECT.iam.gserviceaccount.com" \
  --role="roles/storage.objectViewer"

# Deploy Cloud Run with this SA
gcloud run deploy SERVICE \
  --service-account=my-service-sa@PROJECT.iam.gserviceaccount.com
```

### Cloud Build Service Account

The default Cloud Build SA is `PROJECT_NUMBER@cloudbuild.gserviceaccount.com`. Grant it only the roles it needs:

```bash
gcloud projects add-iam-policy-binding PROJECT \
  --member="serviceAccount:PROJECT_NUMBER@cloudbuild.gserviceaccount.com" \
  --role="roles/run.admin"
```

### Cross-Project Access

```bash
# Grant SA in Project A access to resources in Project B
gcloud projects add-iam-policy-binding PROJECT_B \
  --member="serviceAccount:sa@PROJECT_A.iam.gserviceaccount.com" \
  --role="roles/storage.objectViewer"
```

## Default Service Accounts

| Service | Default SA |
|---------|-----------|
| Compute Engine | `PROJECT_NUMBER-compute@developer.gserviceaccount.com` |
| Cloud Build | `PROJECT_NUMBER@cloudbuild.gserviceaccount.com` |
| Cloud Run (gen1) | `PROJECT_NUMBER-compute@developer.gserviceaccount.com` |
| Cloud Functions | `PROJECT_ID@appspot.gserviceaccount.com` |

**Best practice**: Create dedicated service accounts instead of using defaults.
