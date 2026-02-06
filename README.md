# Google Cloud Plugin for Claude Code

A comprehensive Claude Code plugin for Google Cloud Platform and Firebase development. Provides specialized agents, auto-activating skills, slash commands, bundled MCP servers, and session hooks.

## Features

- **Skills**: Hierarchical knowledge covering Compute, Storage, IAM, Networking, Cloud Build, BigQuery, Firestore, Cloud SQL, Vertex AI, GKE, and all Firebase services
- **Commands**: `/google-cloud:gcp-init`, `/google-cloud:deploy`, `/google-cloud:firebase-init`, `/google-cloud:infra-status`
- **Agents**: GCP operations, Firebase operations, infrastructure architect, data engineer, GCP debugger
- **MCP Servers**: Bundled `@google-cloud/gcloud-mcp` and `firebase-tools` MCP servers
- **Hooks**: Auto-detect GCP project and Firebase config on session start

## Prerequisites

- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install) (`gcloud` CLI)
- [Firebase CLI](https://firebase.google.com/docs/cli) (`npm install -g firebase-tools`)
- [Node.js](https://nodejs.org/) (for MCP servers via npx)
- Optional: `kubectl` (for GKE), `docker` (for container builds)

## Installation

```bash
# Install as a Claude Code plugin
claude plugin add /path/to/gcp-plugin

# Or test locally
claude --plugin-dir /path/to/gcp-plugin
```

## Setup

1. Authenticate with Google Cloud:
   ```bash
   gcloud auth login
   gcloud config set project YOUR_PROJECT_ID
   ```

2. Authenticate with Firebase:
   ```bash
   firebase login
   ```

3. The plugin's MCP servers will start automatically and use these credentials.

## Usage

### Skills (Auto-Activate)

Skills activate automatically based on your questions:
- "How do I deploy to Cloud Run?" -> GCP Compute skill
- "Set up Firestore security rules" -> Firebase Rules skill
- "Optimize my BigQuery costs" -> BigQuery skill

### Commands

- `/google-cloud:gcp-init` - Set up GCP project, authenticate, enable APIs
- `/google-cloud:deploy` - Auto-detect and deploy to the right GCP/Firebase target
- `/google-cloud:firebase-init` - Initialize Firebase with selected features
- `/google-cloud:infra-status` - Dashboard of all GCP resources in current project

### Agents

Agents trigger automatically for complex tasks:
- **gcp-ops**: Executes gcloud commands and manages GCP resources
- **firebase-ops**: Manages Firebase deployments and services
- **infra-architect**: Designs GCP architectures (read-only, uses Opus)
- **data-engineer**: Data operations, queries, and schema design
- **gcp-debugger**: Diagnoses GCP/Firebase errors and permission issues

## GCP Services Covered

### Core Infrastructure
- Compute Engine, Cloud Run, Cloud Functions
- Cloud Storage, Artifact Registry
- IAM, Service Accounts, Workload Identity
- VPC, Firewall, Load Balancing
- Cloud Build, CI/CD

### Data & AI
- BigQuery
- Firestore
- Cloud SQL, AlloyDB
- Vertex AI

### Kubernetes
- GKE (Standard and Autopilot)

### Firebase
- Hosting, Authentication, Cloud Functions
- Security Rules, Emulator Suite, App Check

## License

MIT
