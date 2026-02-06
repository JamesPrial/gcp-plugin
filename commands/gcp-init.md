---
description: Initialize or configure a GCP project with authenticated gcloud CLI, set default region/zone, and verify prerequisites
argument-hint: "[project-id]"
allowed-tools: ["Bash(gcloud:*)", "Bash(which:*)", "Bash(firebase:*)"]
---

Perform GCP project initialization for the user. Follow these steps:

## 1. Check Prerequisites

Run these checks:
- `which gcloud` - verify gcloud CLI is installed
- `which firebase` - verify firebase CLI is installed
- `which node` - verify Node.js is installed (needed for MCP servers)

If any required tool is missing, inform the user with install instructions:
- gcloud: https://cloud.google.com/sdk/docs/install
- firebase: `npm install -g firebase-tools`
- node: https://nodejs.org/

## 2. Check Authentication

- Run `gcloud auth list --filter=status:ACTIVE --format="value(account)"` to check active account
- If no active account, instruct user to run `gcloud auth login`

## 3. Set Project

- If `$ARGUMENTS` is provided, use it as the project ID: `gcloud config set project $ARGUMENTS`
- If no argument, run `gcloud projects list --format="table(projectId,name)"` and ask user to choose
- Confirm the project: `gcloud config get-value project`

## 4. Set Region and Zone

Ask the user for their preferred region. Common choices:
- `us-central1` (Iowa) - lowest latency for US
- `us-east1` (South Carolina)
- `europe-west1` (Belgium)
- `asia-east1` (Taiwan)

Set defaults:
```
gcloud config set compute/region REGION
gcloud config set compute/zone REGION-a
gcloud config set run/region REGION
gcloud config set functions/region REGION
```

## 5. Enable Common APIs

Ask the user which services they plan to use, then enable the relevant APIs:

Core (always enable):
- `gcloud services enable cloudresourcemanager.googleapis.com`

Compute:
- `gcloud services enable run.googleapis.com`
- `gcloud services enable cloudfunctions.googleapis.com`
- `gcloud services enable cloudbuild.googleapis.com`
- `gcloud services enable artifactregistry.googleapis.com`

Data:
- `gcloud services enable firestore.googleapis.com`
- `gcloud services enable bigquery.googleapis.com`
- `gcloud services enable sqladmin.googleapis.com`

Firebase:
- `gcloud services enable firebase.googleapis.com`

## 6. Check Firebase Auth

- Run `firebase login:list` to check Firebase authentication
- If not authenticated, instruct user to run `firebase login`

## 7. Report Summary

Display a summary:
- Active GCP account
- Active project ID
- Default region/zone
- Enabled APIs
- Firebase auth status
