# gcloud MCP Server Tools Reference

## Server Details

- **Package**: `@google-cloud/gcloud-mcp`
- **Repository**: [googleapis/gcloud-mcp](https://github.com/googleapis/gcloud-mcp)
- **Tool prefix**: `mcp__gcloud__*`

## How It Works

The gcloud MCP server provides a structured interface for executing gcloud CLI commands. It wraps gcloud commands with safety restrictions, preventing commands that:
- Run arbitrary inputs
- Initiate interactive sessions
- Execute potentially destructive operations without confirmation

## Authentication

- Uses the active `gcloud auth` account
- Permissions are tied to the authenticated account's IAM roles
- For least privilege: use service account impersonation

```bash
# Check active account
gcloud auth list --filter=status:ACTIVE --format="value(account)"

# Impersonate a service account for restricted access
gcloud config set auth/impersonate_service_account SA_EMAIL
```

## Available Services

The gcloud MCP server covers these GCP services:

### Compute Engine
- List, describe, create, and manage VM instances
- Manage disks, images, and snapshots
- Configure machine types and network interfaces

### Cloud Run
- Deploy and manage Cloud Run services
- Configure traffic splitting and revisions
- Manage custom domains

### Cloud Functions
- Deploy and manage Cloud Functions (gen1 and gen2)
- View function logs and configuration
- Manage triggers and event sources

### Cloud Storage
- List and manage buckets
- Upload, download, and manage objects
- Configure bucket policies and lifecycle rules

### BigQuery
- Run queries and manage datasets
- Create and manage tables
- List dataset configurations

### GKE (Google Kubernetes Engine)
- List and manage clusters
- Configure node pools
- Get cluster credentials

### IAM
- Manage service accounts
- View and set IAM policy bindings
- List roles and permissions

### Cloud Build
- Submit builds
- List build history
- Manage build triggers

### Networking
- List and manage VPC networks
- Configure firewall rules
- Manage IP addresses

## Usage Pattern

When using gcloud MCP tools, the server translates structured inputs into gcloud CLI commands and returns structured outputs. This is safer and more predictable than running raw CLI commands via Bash.

## Fallback to CLI

If a gcloud MCP tool doesn't cover a specific operation, use the gcloud CLI directly via Bash:

```bash
# Example: operation not covered by MCP
gcloud compute instances add-metadata INSTANCE --metadata key=value --zone ZONE
```

Always check MCP tool availability first before falling back to CLI.
