#!/bin/bash
# GCP authentication and project context check
# Runs on SessionStart to inject GCP context

context_parts=()

# Check if gcloud is installed
if ! command -v gcloud &>/dev/null; then
  context_parts+=("gcloud CLI is NOT installed. Install from: https://cloud.google.com/sdk/docs/install")
else
  # Get gcloud version
  gcloud_version=$(gcloud version --format="value(Google Cloud SDK)" 2>/dev/null)
  if [ -n "$gcloud_version" ]; then
    context_parts+=("gcloud CLI version: $gcloud_version")
  fi

  # Check active account
  active_account=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>/dev/null)
  if [ -n "$active_account" ]; then
    context_parts+=("GCP authenticated as: $active_account")
  else
    context_parts+=("WARNING: No active gcloud account. Run: gcloud auth login")
  fi

  # Check active project
  project=$(gcloud config get-value project 2>/dev/null)
  if [ -n "$project" ] && [ "$project" != "(unset)" ]; then
    context_parts+=("Active GCP project: $project")

    # Get default region
    region=$(gcloud config get-value compute/region 2>/dev/null)
    if [ -n "$region" ] && [ "$region" != "(unset)" ]; then
      context_parts+=("Default region: $region")
    fi
  else
    context_parts+=("WARNING: No GCP project set. Run: gcloud config set project PROJECT_ID")
  fi
fi

# Check if firebase is installed
if ! command -v firebase &>/dev/null; then
  context_parts+=("Firebase CLI is NOT installed. Install with: npm install -g firebase-tools")
else
  firebase_version=$(firebase --version 2>/dev/null)
  if [ -n "$firebase_version" ]; then
    context_parts+=("Firebase CLI version: $firebase_version")
  fi
fi

# Output as additionalContext if we have any context
if [ ${#context_parts[@]} -gt 0 ]; then
  additional_context=$(printf '%s\n' "${context_parts[@]}" | paste -sd '. ' -)
  echo "{\"additionalContext\": \"GCP Plugin Context: ${additional_context}\"}"
fi

exit 0
