# Artifact Registry Reference

## Repository Management

```bash
# Create Docker repository
gcloud artifacts repositories create REPO \
  --repository-format=docker \
  --location=REGION \
  --description="Docker images"

# Create npm repository
gcloud artifacts repositories create REPO \
  --repository-format=npm \
  --location=REGION

# Create Python repository
gcloud artifacts repositories create REPO \
  --repository-format=python \
  --location=REGION

# Create Maven repository
gcloud artifacts repositories create REPO \
  --repository-format=maven \
  --location=REGION

# List repositories
gcloud artifacts repositories list --location=REGION

# Delete repository
gcloud artifacts repositories delete REPO --location=REGION
```

## Docker Images

### Authentication

```bash
# Configure Docker to authenticate with Artifact Registry
gcloud auth configure-docker REGION-docker.pkg.dev
```

### Push and Pull

```bash
# Tag an image for Artifact Registry
docker tag SOURCE_IMAGE REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG

# Push image
docker push REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG

# Pull image
docker pull REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG
```

### Manage Images

```bash
# List images
gcloud artifacts docker images list REGION-docker.pkg.dev/PROJECT/REPO

# List tags for an image
gcloud artifacts docker tags list REGION-docker.pkg.dev/PROJECT/REPO/IMAGE

# Delete an image
gcloud artifacts docker images delete REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG

# Delete untagged images
gcloud artifacts docker images delete REGION-docker.pkg.dev/PROJECT/REPO/IMAGE \
  --delete-tags
```

## npm Packages

```bash
# Configure npm to use Artifact Registry
gcloud artifacts print-settings npm --repository=REPO --location=REGION

# Add to .npmrc
@SCOPE:registry=https://REGION-npm.pkg.dev/PROJECT/REPO/
//REGION-npm.pkg.dev/PROJECT/REPO/:_authToken=""
//REGION-npm.pkg.dev/PROJECT/REPO/:always-auth=true

# Publish
npm publish --registry https://REGION-npm.pkg.dev/PROJECT/REPO/
```

## Python Packages

```bash
# Configure pip
gcloud artifacts print-settings python --repository=REPO --location=REGION

# Install from Artifact Registry
pip install --index-url https://REGION-python.pkg.dev/PROJECT/REPO/simple/ PACKAGE

# Upload with twine
twine upload --repository-url https://REGION-python.pkg.dev/PROJECT/REPO/ dist/*
```

## Cleanup Policies

```json
{
  "cleanupPolicies": {
    "delete-old-untagged": {
      "action": "DELETE",
      "condition": {
        "tagState": "UNTAGGED",
        "olderThan": "2592000s"
      }
    },
    "keep-latest-tagged": {
      "action": "KEEP",
      "mostRecentVersions": {
        "keepCount": 5
      }
    }
  }
}
```

```bash
gcloud artifacts repositories set-cleanup-policies REPO \
  --location=REGION \
  --policy=cleanup-policy.json
```

## Vulnerability Scanning

Artifact Registry automatically scans container images for vulnerabilities when Container Analysis is enabled.

```bash
# View vulnerabilities
gcloud artifacts docker images list REGION-docker.pkg.dev/PROJECT/REPO \
  --show-occurrences \
  --occurrence-filter="kind=\"VULNERABILITY\""
```
