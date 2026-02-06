#!/bin/bash
# Firebase project detection
# Runs on SessionStart to detect Firebase project configuration

context_parts=()

# Check for firebase.json in the working directory
if [ -f "firebase.json" ]; then
  context_parts+=("Firebase project detected (firebase.json found)")

  # Detect configured services
  services=()
  if grep -q '"hosting"' firebase.json 2>/dev/null; then
    services+=("Hosting")
  fi
  if grep -q '"functions"' firebase.json 2>/dev/null; then
    services+=("Functions")
  fi
  if grep -q '"firestore"' firebase.json 2>/dev/null; then
    services+=("Firestore")
  fi
  if grep -q '"storage"' firebase.json 2>/dev/null; then
    services+=("Storage")
  fi
  if grep -q '"emulators"' firebase.json 2>/dev/null; then
    services+=("Emulators")
  fi
  if grep -q '"database"' firebase.json 2>/dev/null; then
    services+=("Realtime Database")
  fi

  if [ ${#services[@]} -gt 0 ]; then
    service_list=$(IFS=', '; echo "${services[*]}")
    context_parts+=("Configured Firebase services: $service_list")
  fi
fi

# Check for .firebaserc
if [ -f ".firebaserc" ]; then
  # Extract default project alias
  default_project=$(grep -o '"default"[[:space:]]*:[[:space:]]*"[^"]*"' .firebaserc 2>/dev/null | head -1 | sed 's/.*"default"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/')
  if [ -n "$default_project" ]; then
    context_parts+=("Firebase default project: $default_project")
  fi
fi

# Check for firestore.rules
if [ -f "firestore.rules" ]; then
  context_parts+=("Firestore security rules file found")
fi

# Check for storage.rules
if [ -f "storage.rules" ]; then
  context_parts+=("Storage security rules file found")
fi

# Output as additionalContext if we have any context
if [ ${#context_parts[@]} -gt 0 ]; then
  additional_context=$(printf '%s\n' "${context_parts[@]}" | paste -sd '. ' -)
  echo "{\"additionalContext\": \"Firebase Context: ${additional_context}\"}"
fi

exit 0
