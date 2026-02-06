---
name: gcp-firebase-mcp-tools
description: This skill should be used when the user asks about "MCP tools for GCP", "MCP tools for Firebase", "gcloud MCP", "Firebase MCP server", or when Claude needs guidance on which MCP tool to use for a GCP or Firebase operation. Provides a catalog of available tools from both bundled MCP servers.
version: 0.1.0
---

# GCP & Firebase MCP Tools

## Overview

This plugin bundles two official MCP servers that start automatically:

1. **gcloud MCP** (`@google-cloud/gcloud-mcp`) - Executes gcloud commands through structured MCP tools
2. **Firebase MCP** (`firebase-tools`) - 30+ tools for Firebase project management and operations

## When to Use MCP Tools vs CLI

**Prefer MCP tools when:**
- Performing structured CRUD operations (create/read/update/delete)
- Working with Firebase Auth users, Firestore documents, or security rules
- The operation maps directly to an available MCP tool
- Building automated workflows that benefit from structured inputs/outputs

**Use CLI via Bash when:**
- The MCP server doesn't cover the specific operation
- Complex operations requiring pipes, flags, or output formatting
- Operations requiring interactive confirmation
- Batch operations across multiple resources
- The MCP tool fails or returns an error (fall back to CLI)

## Tool Naming Convention

- gcloud MCP tools: `mcp__gcloud__*`
- Firebase MCP tools: `mcp__firebase__*`

## gcloud MCP Server

The gcloud MCP server executes gcloud commands through a structured interface. It uses the active `gcloud auth` credentials and respects the configured project.

**Key capabilities:**
- Execute gcloud CLI commands with security restrictions
- Prevents commands that run arbitrary inputs or initiate interactive sessions
- Permissions tied to the active gcloud account

**Authentication:** Uses the active `gcloud auth` account. For least privilege, authorize as a service account using impersonation.

For full gcloud MCP tool reference, read `${CLAUDE_PLUGIN_ROOT}/skills/mcp-tools/references/gcloud-mcp-tools.md`.

## Firebase MCP Server

The Firebase MCP server provides 30+ specialized tools organized by service area.

### Project Management Tools
- List Firebase projects
- Get project details and configuration
- Create and manage Firebase apps
- Download SDK configuration

### Authentication Tools
- Retrieve, create, update, delete user accounts
- Look up users by email or UID
- Set custom claims on users
- List users with pagination
- Disable/enable user accounts

### Firestore Tools
- Get, add, update, delete documents
- List documents in a collection
- Query documents with filters
- Manage composite indexes

### Security Rules Tools
- Get current security rules (Firestore, Storage, Realtime Database)
- Validate rule syntax
- Deploy updated rules

### Cloud Storage Tools
- List buckets and objects
- Upload and download files
- Set bucket and object permissions

### Cloud Functions Tools
- List deployed functions
- Get function details and configuration
- View function logs

### Additional Tools
- Firebase Hosting management
- Remote Config operations
- Cloud Messaging configuration
- Extensions management

**Authentication:** Uses the same credentials as `firebase login`. Supports user login, service accounts, and Application Default Credentials.

For full Firebase MCP tool reference, read `${CLAUDE_PLUGIN_ROOT}/skills/mcp-tools/references/firebase-mcp-tools.md`.

## Common Workflows

### Deploy a Cloud Run service
1. Use gcloud MCP tools to build and deploy, OR
2. Fall back to: `gcloud run deploy SERVICE --source .`

### Manage Firestore documents
1. Use Firebase MCP `mcp__firebase__*` tools for document CRUD
2. These are structured and safer than CLI equivalents

### Manage Firebase Auth users
1. Use Firebase MCP tools to list/create/update users
2. Avoids needing to write Admin SDK scripts

### Check security rules
1. Use Firebase MCP tool to retrieve current rules
2. Edit rules locally
3. Use Firebase MCP tool to validate and deploy

## Troubleshooting

If an MCP tool fails:
1. Check authentication: `gcloud auth list` or `firebase login:list`
2. Verify the correct project is active
3. Ensure the required API is enabled: `gcloud services enable API_NAME`
4. Fall back to CLI via Bash as a workaround
5. Check MCP server status with the `/mcp` command
