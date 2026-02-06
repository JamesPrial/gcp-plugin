---
name: gcp-kubernetes
description: This skill should be used when the user asks about "GKE", "Google Kubernetes Engine", "Kubernetes on GCP", "GKE Autopilot", "GKE cluster", "kubectl on GCP", "container orchestration on GCP", or managing Kubernetes workloads in Google Cloud.
version: 0.1.0
---

# Google Kubernetes Engine (GKE)

## Cluster Creation

### Autopilot (Recommended for Most Workloads)

```bash
gcloud container clusters create-auto CLUSTER \
  --region=REGION \
  --project=PROJECT
```

Autopilot manages nodes automatically. Pay per pod resource request.

### Standard

```bash
gcloud container clusters create CLUSTER \
  --region=REGION \
  --num-nodes=3 \
  --machine-type=e2-standard-4 \
  --enable-autoscaling \
  --min-nodes=1 \
  --max-nodes=10 \
  --enable-ip-alias \
  --workload-pool=PROJECT.svc.id.goog
```

### Autopilot vs Standard

| Feature | Autopilot | Standard |
|---------|-----------|----------|
| Node management | Automatic | Manual |
| Pricing | Per pod | Per node |
| Node pools | No | Yes |
| GPU support | Yes | Yes |
| DaemonSets | Limited | Full |
| Root access | No | Yes |
| Best for | Most workloads | Custom requirements |

## Connect to Cluster

```bash
# Get credentials for kubectl
gcloud container clusters get-credentials CLUSTER --region=REGION

# Verify connection
kubectl get nodes
kubectl cluster-info
```

## Workload Deployment

### Deploy an Application

```bash
# Create deployment
kubectl create deployment APP --image=IMAGE

# Expose as service
kubectl expose deployment APP --port=80 --target-port=8080 --type=LoadBalancer

# Or use YAML
kubectl apply -f deployment.yaml
```

### deployment.yaml

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: my-app
  template:
    metadata:
      labels:
        app: my-app
    spec:
      serviceAccountName: my-ksa
      containers:
        - name: app
          image: REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG
          ports:
            - containerPort: 8080
          env:
            - name: DB_HOST
              valueFrom:
                secretKeyRef:
                  name: db-secret
                  key: host
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              cpu: 500m
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /health
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: my-app
spec:
  selector:
    app: my-app
  ports:
    - port: 80
      targetPort: 8080
  type: LoadBalancer
```

## Scaling

```bash
# Manual scaling
kubectl scale deployment APP --replicas=5

# Horizontal Pod Autoscaler
kubectl autoscale deployment APP --min=2 --max=10 --cpu-percent=70

# View HPA status
kubectl get hpa
```

## Workload Identity

Connect GKE workloads to GCP services without keys:

```bash
# Create GCP service account
gcloud iam service-accounts create GSA_NAME

# Grant roles to GSA
gcloud projects add-iam-policy-binding PROJECT \
  --member="serviceAccount:GSA_NAME@PROJECT.iam.gserviceaccount.com" \
  --role="roles/storage.objectViewer"

# Create Kubernetes service account
kubectl create serviceaccount KSA_NAME

# Bind KSA to GSA
gcloud iam service-accounts add-iam-policy-binding GSA_NAME@PROJECT.iam.gserviceaccount.com \
  --role="roles/iam.workloadIdentityUser" \
  --member="serviceAccount:PROJECT.svc.id.goog[NAMESPACE/KSA_NAME]"

# Annotate KSA
kubectl annotate serviceaccount KSA_NAME \
  iam.gke.io/gcp-service-account=GSA_NAME@PROJECT.iam.gserviceaccount.com
```

## Common kubectl Commands

```bash
# Pods
kubectl get pods
kubectl describe pod POD
kubectl logs POD
kubectl logs POD -f  # follow
kubectl exec -it POD -- /bin/sh

# Deployments
kubectl get deployments
kubectl rollout status deployment/APP
kubectl rollout undo deployment/APP
kubectl rollout history deployment/APP

# Services
kubectl get services
kubectl get ingress

# Config and secrets
kubectl create secret generic SECRET --from-literal=key=value
kubectl create configmap CONFIG --from-file=config.yaml

# Namespaces
kubectl get namespaces
kubectl create namespace NAMESPACE
```

## Cluster Management

```bash
# List clusters
gcloud container clusters list

# Describe cluster
gcloud container clusters describe CLUSTER --region=REGION

# Resize node pool
gcloud container clusters resize CLUSTER --node-pool=POOL --num-nodes=5 --region=REGION

# Upgrade cluster
gcloud container clusters upgrade CLUSTER --region=REGION

# Delete cluster
gcloud container clusters delete CLUSTER --region=REGION
```

For cluster management details, read `${CLAUDE_PLUGIN_ROOT}/skills/kubernetes/references/gke-clusters.md`.
For workload patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/kubernetes/references/workloads.md`.
For Autopilot specifics, read `${CLAUDE_PLUGIN_ROOT}/skills/kubernetes/references/autopilot.md`.
