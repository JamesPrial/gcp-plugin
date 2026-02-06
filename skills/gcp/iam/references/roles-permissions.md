# IAM Roles and Permissions Reference

## Role Types

1. **Basic roles**: Owner, Editor, Viewer (broad, avoid in production)
2. **Predefined roles**: Service-specific, maintained by Google
3. **Custom roles**: User-defined, specific permissions

## Common Predefined Roles by Service

### Compute Engine
| Role | Description |
|------|-------------|
| `roles/compute.viewer` | Read-only access |
| `roles/compute.instanceAdmin.v1` | Full instance control |
| `roles/compute.networkAdmin` | Network management |
| `roles/compute.securityAdmin` | Firewall and SSL |

### Cloud Run
| Role | Description |
|------|-------------|
| `roles/run.viewer` | Read-only access |
| `roles/run.invoker` | Invoke services |
| `roles/run.developer` | Deploy services |
| `roles/run.admin` | Full control |

### Cloud Functions
| Role | Description |
|------|-------------|
| `roles/cloudfunctions.viewer` | Read-only |
| `roles/cloudfunctions.invoker` | Invoke functions |
| `roles/cloudfunctions.developer` | Deploy functions |
| `roles/cloudfunctions.admin` | Full control |

### Cloud Storage
| Role | Description |
|------|-------------|
| `roles/storage.objectViewer` | Read objects |
| `roles/storage.objectCreator` | Create objects |
| `roles/storage.objectAdmin` | Full object control |
| `roles/storage.admin` | Full storage control |

### BigQuery
| Role | Description |
|------|-------------|
| `roles/bigquery.dataViewer` | Read data |
| `roles/bigquery.dataEditor` | Read/write data |
| `roles/bigquery.jobUser` | Run queries |
| `roles/bigquery.admin` | Full control |

### Firestore
| Role | Description |
|------|-------------|
| `roles/datastore.viewer` | Read data |
| `roles/datastore.user` | Read/write data |

### GKE
| Role | Description |
|------|-------------|
| `roles/container.viewer` | Read-only |
| `roles/container.developer` | Deploy workloads |
| `roles/container.admin` | Full control |

### IAM
| Role | Description |
|------|-------------|
| `roles/iam.serviceAccountUser` | Act as SA |
| `roles/iam.serviceAccountTokenCreator` | Impersonate SA |
| `roles/iam.serviceAccountAdmin` | Manage SAs |
| `roles/iam.securityAdmin` | Manage IAM policies |

## Custom Roles

```bash
# Create from permissions list
gcloud iam roles create ROLE_ID \
  --project=PROJECT \
  --title="Custom Role" \
  --description="Purpose" \
  --permissions=storage.objects.get,storage.objects.list \
  --stage=GA

# Create from YAML
gcloud iam roles create ROLE_ID \
  --project=PROJECT \
  --file=role.yaml

# List custom roles
gcloud iam roles list --project=PROJECT

# Update
gcloud iam roles update ROLE_ID \
  --project=PROJECT \
  --add-permissions=storage.objects.create
```

### role.yaml

```yaml
title: "Custom Object Reader"
description: "Can read objects and list buckets"
stage: GA
includedPermissions:
  - storage.objects.get
  - storage.objects.list
  - storage.buckets.list
```

## IAM Conditions

Restrict access based on attributes:

```bash
gcloud projects add-iam-policy-binding PROJECT \
  --member="user:EMAIL" \
  --role="roles/storage.objectViewer" \
  --condition="expression=request.time < timestamp('2025-12-31T00:00:00Z'),title=temp-access,description=Temporary access"
```

## Policy Analyzer

```bash
# Analyze who has access to a resource
gcloud asset analyze-iam-policy \
  --organization=ORG_ID \
  --identity="user:EMAIL" \
  --full-resource-name="//storage.googleapis.com/projects/_/buckets/BUCKET"
```

## Audit Logging

```bash
# View IAM audit logs
gcloud logging read 'protoPayload.methodName="SetIamPolicy"' \
  --project=PROJECT --limit=20
```
