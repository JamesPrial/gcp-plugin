---
name: gcp-core
description: This skill should be used when the user asks about "Google Cloud Platform", "GCP", "gcloud CLI", "gcloud commands", "cloud infrastructure on Google", or any GCP service including Compute Engine, Cloud Run, Cloud Functions, Cloud Storage, IAM, VPC, or Cloud Build. Routes to specific GCP service skills and provides core gcloud CLI patterns.
version: 0.1.0
---

# Google Cloud Platform - Core

## Service Routing

Route the user's question to the appropriate sub-skill:

- **Compute/Deploy/Containers/Serverless** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/compute/SKILL.md`
  - Compute Engine VMs, Cloud Run containers, Cloud Functions serverless
- **Storage/Buckets/Objects/Registry** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/storage/SKILL.md`
  - Cloud Storage buckets, Artifact Registry for containers and packages
- **IAM/Roles/Permissions/Service Accounts** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/iam/SKILL.md`
  - Identity and Access Management, service accounts, workload identity
- **VPC/Networking/Firewall/Load Balancing** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/networking/SKILL.md`
  - Virtual Private Cloud, firewall rules, load balancers, Cloud NAT
- **CI/CD/Cloud Build/Triggers** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/build/SKILL.md`
  - Cloud Build pipelines, build triggers, cloudbuild.yaml
- **BigQuery/Firestore/Cloud SQL/Vertex AI** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/data/SKILL.md`
  - Data and AI services (separate skill tree)
- **GKE/Kubernetes** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/kubernetes/SKILL.md`
  - Google Kubernetes Engine clusters and workloads
- **Firebase** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/SKILL.md`
  - Firebase Hosting, Auth, Functions, Rules, Emulators, App Check

## MCP Tools

The bundled gcloud MCP server provides structured tools as `mcp__gcloud__*`. Prefer MCP tools for programmatic operations. Fall back to `gcloud` CLI via Bash when MCP tools do not cover the operation.

For MCP tool details, read `${CLAUDE_PLUGIN_ROOT}/skills/mcp-tools/SKILL.md`.

## gcloud CLI Quick Reference

### Authentication

```bash
gcloud auth login                              # Browser-based login
gcloud auth application-default login          # Application Default Credentials
gcloud auth list                               # List authenticated accounts
gcloud auth activate-service-account --key-file=KEY.json  # Service account auth
```

### Project & Configuration

```bash
gcloud config set project PROJECT_ID           # Set active project
gcloud config get-value project                # Get current project
gcloud config set compute/region REGION        # Set default region
gcloud config set compute/zone ZONE            # Set default zone
gcloud config configurations list              # List named configs
gcloud config configurations activate CONFIG   # Switch config
```

### Common Flags

- `--project=PROJECT_ID` - Override active project
- `--region=REGION` - Specify region
- `--zone=ZONE` - Specify zone
- `--format=json` - JSON output (useful for parsing)
- `--format="value(FIELD)"` - Extract a single field
- `--filter="EXPRESSION"` - Filter results
- `--quiet` - Suppress prompts

### API Management

```bash
gcloud services enable SERVICE_NAME            # Enable an API
gcloud services list --enabled                 # List enabled APIs
gcloud services list --available               # List all available APIs
```

### Common APIs to Enable

- `run.googleapis.com` - Cloud Run
- `cloudfunctions.googleapis.com` - Cloud Functions
- `cloudbuild.googleapis.com` - Cloud Build
- `artifactregistry.googleapis.com` - Artifact Registry
- `compute.googleapis.com` - Compute Engine
- `container.googleapis.com` - GKE
- `sqladmin.googleapis.com` - Cloud SQL
- `bigquery.googleapis.com` - BigQuery
- `firestore.googleapis.com` - Firestore
- `aiplatform.googleapis.com` - Vertex AI
