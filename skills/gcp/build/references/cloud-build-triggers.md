# Cloud Build Triggers Reference

## Trigger Types

### GitHub Push Trigger

```bash
gcloud builds triggers create github \
  --repo-name=REPO \
  --repo-owner=OWNER \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --name=deploy-on-main-push
```

### GitHub PR Trigger

```bash
gcloud builds triggers create github \
  --repo-name=REPO \
  --repo-owner=OWNER \
  --pull-request-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --comment-control=COMMENTS_ENABLED \
  --name=pr-check
```

### Tag Trigger

```bash
gcloud builds triggers create github \
  --repo-name=REPO \
  --repo-owner=OWNER \
  --tag-pattern="^v.*" \
  --build-config=cloudbuild.yaml \
  --name=release-on-tag
```

### Pub/Sub Trigger

```bash
gcloud builds triggers create pubsub \
  --topic=projects/PROJECT/topics/TOPIC \
  --build-config=cloudbuild.yaml \
  --name=pubsub-trigger \
  --substitutions=_PAYLOAD='$(body)'
```

### Webhook Trigger

```bash
gcloud builds triggers create webhook \
  --name=webhook-trigger \
  --secret=projects/PROJECT/secrets/SECRET/versions/latest \
  --build-config=cloudbuild.yaml \
  --substitutions=_REF='$(body.ref)'
```

### Manual Trigger

```bash
gcloud builds triggers create manual \
  --name=manual-deploy \
  --build-config=cloudbuild.yaml \
  --repo=REPO \
  --repo-type=GITHUB \
  --branch=main
```

## Trigger Configuration

### Substitutions

```bash
gcloud builds triggers create github \
  --repo-name=REPO \
  --repo-owner=OWNER \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --substitutions=_REGION=us-central1,_DEPLOY_ENV=production
```

### Included/Excluded Files

```bash
# Only trigger on changes to specific paths
gcloud builds triggers create github \
  --repo-name=REPO \
  --repo-owner=OWNER \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --included-files="src/**,package.json" \
  --ignored-files="docs/**,*.md"
```

### Service Account

```bash
gcloud builds triggers create github \
  --repo-name=REPO \
  --repo-owner=OWNER \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --service-account=projects/PROJECT/serviceAccounts/SA_EMAIL
```

## Manage Triggers

```bash
# List triggers
gcloud builds triggers list

# Describe trigger
gcloud builds triggers describe TRIGGER_ID

# Run trigger manually
gcloud builds triggers run TRIGGER_ID --branch=main

# Run with substitutions
gcloud builds triggers run TRIGGER_ID \
  --branch=main \
  --substitutions=_DEPLOY_ENV=staging

# Disable trigger
gcloud builds triggers update TRIGGER_ID --disabled

# Enable trigger
gcloud builds triggers update TRIGGER_ID --no-disabled

# Delete trigger
gcloud builds triggers delete TRIGGER_ID
```

## Common Trigger Patterns

### Deploy on Push to Main

```bash
gcloud builds triggers create github \
  --repo-name=my-app \
  --repo-owner=my-org \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --name=deploy-production
```

### PR Preview Deployment

```bash
gcloud builds triggers create github \
  --repo-name=my-app \
  --repo-owner=my-org \
  --pull-request-pattern="^main$" \
  --build-config=cloudbuild-preview.yaml \
  --name=deploy-preview
```

### Release on Semantic Version Tag

```bash
gcloud builds triggers create github \
  --repo-name=my-app \
  --repo-owner=my-org \
  --tag-pattern="^v[0-9]+\\.[0-9]+\\.[0-9]+$" \
  --build-config=cloudbuild-release.yaml \
  --name=release-build
```

### Multi-Environment with Branch Pattern

```bash
# Staging
gcloud builds triggers create github \
  --repo-name=my-app \
  --repo-owner=my-org \
  --branch-pattern="^develop$" \
  --build-config=cloudbuild.yaml \
  --substitutions=_DEPLOY_ENV=staging \
  --name=deploy-staging

# Production
gcloud builds triggers create github \
  --repo-name=my-app \
  --repo-owner=my-org \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --substitutions=_DEPLOY_ENV=production \
  --name=deploy-production
```
