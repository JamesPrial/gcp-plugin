# Google Cloud Plugin

A Claude Code plugin providing comprehensive GCP and Firebase development support.

## Components

- **14 skill directories** with hierarchical routing for all GCP/Firebase services
- **4 commands**: gcp-init, deploy, firebase-init, infra-status
- **5 agents**: gcp-ops, firebase-ops, infra-architect, data-engineer, gcp-debugger
- **2 bundled MCP servers**: gcloud MCP (`@google-cloud/gcloud-mcp`) and Firebase MCP (`firebase-tools`)
- **SessionStart hooks**: Auto-detect GCP project and Firebase configuration

## Prerequisites

- `gcloud` CLI (Google Cloud SDK)
- `firebase` CLI (`firebase-tools`)
- Node.js (for MCP servers via npx)
- Optional: `kubectl`, `docker`

## Skill Hierarchy

Router skills (gcp, data, firebase) direct to focused leaf skills. Each leaf skill has a lean SKILL.md body with detailed reference files for depth.

## MCP Servers

Both MCP servers start automatically when the plugin is enabled:
- **gcloud MCP**: Executes gcloud commands through structured MCP tools. Uses active `gcloud auth` credentials.
- **Firebase MCP**: 30+ tools for project management, auth, Firestore, rules, and more. Uses `firebase login` credentials.
