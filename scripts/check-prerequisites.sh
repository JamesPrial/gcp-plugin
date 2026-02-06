#!/bin/bash
# Check all prerequisites for the Google Cloud plugin
# Run manually: bash ${CLAUDE_PLUGIN_ROOT}/scripts/check-prerequisites.sh

echo "=== Google Cloud Plugin Prerequisites Check ==="
echo ""

all_good=true

# Check gcloud
echo -n "gcloud CLI: "
if command -v gcloud &>/dev/null; then
  version=$(gcloud version --format="value(Google Cloud SDK)" 2>/dev/null)
  echo "INSTALLED (v$version)"

  # Check auth
  echo -n "  Authentication: "
  account=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>/dev/null)
  if [ -n "$account" ]; then
    echo "OK ($account)"
  else
    echo "NOT AUTHENTICATED - run: gcloud auth login"
    all_good=false
  fi

  # Check project
  echo -n "  Active project: "
  project=$(gcloud config get-value project 2>/dev/null)
  if [ -n "$project" ] && [ "$project" != "(unset)" ]; then
    echo "$project"
  else
    echo "NOT SET - run: gcloud config set project PROJECT_ID"
    all_good=false
  fi
else
  echo "NOT INSTALLED"
  echo "  Install: https://cloud.google.com/sdk/docs/install"
  all_good=false
fi

echo ""

# Check firebase
echo -n "Firebase CLI: "
if command -v firebase &>/dev/null; then
  version=$(firebase --version 2>/dev/null)
  echo "INSTALLED (v$version)"

  # Check auth
  echo -n "  Authentication: "
  if firebase login:list 2>/dev/null | grep -q "@"; then
    echo "OK"
  else
    echo "NOT AUTHENTICATED - run: firebase login"
    all_good=false
  fi
else
  echo "NOT INSTALLED"
  echo "  Install: npm install -g firebase-tools"
  all_good=false
fi

echo ""

# Check node
echo -n "Node.js: "
if command -v node &>/dev/null; then
  version=$(node --version 2>/dev/null)
  echo "INSTALLED ($version)"
else
  echo "NOT INSTALLED"
  echo "  Install: https://nodejs.org/"
  all_good=false
fi

echo ""

# Optional tools
echo "--- Optional Tools ---"

echo -n "kubectl: "
if command -v kubectl &>/dev/null; then
  version=$(kubectl version --client --short 2>/dev/null || kubectl version --client -o json 2>/dev/null | grep -o '"gitVersion"[^,]*' | head -1)
  echo "INSTALLED"
else
  echo "not installed (needed for GKE)"
fi

echo -n "docker: "
if command -v docker &>/dev/null; then
  echo "INSTALLED"
else
  echo "not installed (needed for container builds)"
fi

echo ""

# Summary
if [ "$all_good" = true ]; then
  echo "All required prerequisites are met."
else
  echo "Some prerequisites are missing. See above for details."
fi
