---
description: Show a dashboard of all GCP and Firebase resources in the current project
argument-hint: "[service-filter]"
allowed-tools: ["Bash(gcloud:*)", "Bash(firebase:*)", "Bash(kubectl:*)"]
---

Generate an infrastructure dashboard showing all GCP and Firebase resources in the current project.

## 1. Get Project Context

```
gcloud config get-value project
gcloud config get-value compute/region
```

## 2. Query Resources

Query each service and display results. If `$ARGUMENTS` is provided, only show matching services.

### Cloud Run Services
```
gcloud run services list --format="table(metadata.name,status.url,status.conditions[0].status)" --quiet
```

### Cloud Functions
```
gcloud functions list --gen2 --format="table(name,state,httpsTrigger.url)" --quiet
```

### GKE Clusters
```
gcloud container clusters list --format="table(name,location,currentNodeCount,status)" --quiet
```

### Cloud SQL Instances
```
gcloud sql instances list --format="table(name,databaseVersion,settings.tier,state,ipAddresses[0].ipAddress)" --quiet
```

### Cloud Storage Buckets
```
gcloud storage buckets list --format="table(name,location,storageClass)" --quiet
```

### Artifact Registry Repositories
```
gcloud artifacts repositories list --format="table(name,format,location)" --quiet
```

### Firebase Hosting Sites
```
firebase hosting:sites:list 2>/dev/null
```

### Firestore Database
```
gcloud firestore databases list --format="table(name,type,locationId)" --quiet
```

## 3. Display Dashboard

Format the output as a clean, scannable dashboard:

```
=== GCP Infrastructure Dashboard ===
Project: PROJECT_ID
Region:  REGION

--- Cloud Run Services ---
SERVICE_NAME    URL                              STATUS
my-api          https://my-api-xxxx.run.app      Ready

--- Cloud Functions ---
FUNCTION_NAME   STATE    URL
process-data    ACTIVE   https://...

--- Databases ---
TYPE        NAME        STATUS
Cloud SQL   my-db       RUNNABLE
Firestore   (default)   ACTIVE

--- Storage ---
BUCKET_NAME         LOCATION    CLASS
my-project-assets   US          STANDARD

[No GKE clusters found]
```

## 4. Summary

- Count total resources by type
- Note any resources in unhealthy state
- Provide link to Cloud Console: `https://console.cloud.google.com/home/dashboard?project=PROJECT_ID`
