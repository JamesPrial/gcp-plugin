---
description: Deploy current project to GCP or Firebase, auto-detecting the deployment target
argument-hint: "[target: cloud-run|firebase|functions|hosting]"
allowed-tools: ["Bash(gcloud:*)", "Bash(firebase:*)", "Bash(docker:*)", "Read", "Glob"]
---

Perform a smart deployment of the current project. Auto-detect the deployment target or use the user's specified target.

## 1. Detect Target

If `$ARGUMENTS` is provided, use that as the deployment target. Otherwise, auto-detect by checking for:

1. **firebase.json** -> Firebase project (check which services are configured)
   - If `hosting` key exists -> Firebase Hosting
   - If `functions` key exists -> Firebase Functions
2. **Dockerfile** -> Cloud Run (container deployment)
3. **cloudbuild.yaml** -> Cloud Build pipeline
4. **app.yaml** -> App Engine (inform user this is legacy, suggest Cloud Run)
5. Look for function source files matching Cloud Functions patterns

If multiple targets detected, ask the user which to deploy.

## 2. Pre-Deployment Checks

- Verify authentication: `gcloud config get-value project`
- For Firebase: verify `firebase use` shows active project
- Check for uncommitted changes and warn the user

## 3. Deploy

### Firebase Hosting
```
firebase deploy --only hosting
```
Report the hosting URL after deployment.

### Firebase Functions
```
firebase deploy --only functions
```
Report deployed function endpoints.

### Cloud Run (from source)
```
gcloud run deploy SERVICE_NAME --source . --region REGION --allow-unauthenticated
```
Ask for service name if not obvious from project structure. Report the service URL.

### Cloud Run (from Dockerfile)
```
gcloud run deploy SERVICE_NAME --source . --region REGION
```

### Cloud Build
```
gcloud builds submit --config=cloudbuild.yaml .
```
Stream the build logs.

## 4. Post-Deployment

- Display the deployment URL
- Show relevant logs command for monitoring
- Suggest next steps (e.g., "set up a custom domain", "configure CI/CD triggers")
