# GKE Autopilot Reference

## Overview

Autopilot is a mode of operation for GKE that manages the entire cluster infrastructure. Google manages nodes, scaling, security, and other configuration. You only define workloads.

## Create Autopilot Cluster

```bash
gcloud container clusters create-auto CLUSTER \
  --region=REGION \
  --project=PROJECT

# With private cluster
gcloud container clusters create-auto CLUSTER \
  --region=REGION \
  --enable-private-nodes \
  --enable-master-authorized-networks \
  --master-authorized-networks=CIDR

# With specific release channel
gcloud container clusters create-auto CLUSTER \
  --region=REGION \
  --release-channel=regular
```

## Compute Classes

Autopilot supports different compute classes for workloads:

| Class | Description | Use Case |
|-------|-------------|----------|
| `general-purpose` (default) | Balanced CPU and memory | Most workloads |
| `balanced` | Higher memory-to-CPU ratio | Memory-intensive apps |
| `scale-out` | Cost-effective, Arm-based | Scale-out workloads |
| `performance` | High-performance CPUs | Compute-intensive |
| `accelerator` | GPU-attached | ML, rendering |

### Specify Compute Class

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
spec:
  template:
    metadata:
      annotations:
        cloud.google.com/compute-class: "balanced"
    spec:
      containers:
        - name: app
          image: IMAGE
          resources:
            requests:
              cpu: "500m"
              memory: "1Gi"
```

## GPU Workloads

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: gpu-workload
spec:
  template:
    metadata:
      annotations:
        cloud.google.com/compute-class: "accelerator"
    spec:
      nodeSelector:
        cloud.google.com/gke-accelerator: nvidia-tesla-t4
      containers:
        - name: gpu-app
          image: IMAGE
          resources:
            limits:
              nvidia.com/gpu: 1
            requests:
              cpu: "2"
              memory: "8Gi"
```

## Resource Requests (Required)

Autopilot requires resource requests for all containers:

```yaml
spec:
  containers:
    - name: app
      resources:
        requests:
          cpu: 250m        # Required
          memory: 512Mi    # Required
          ephemeral-storage: 1Gi  # Optional
        limits:
          cpu: 500m        # Optional
          memory: 1Gi      # Optional
```

### Minimum Resources

| Resource | Minimum |
|----------|---------|
| CPU | 250m |
| Memory | 512Mi |
| Ephemeral storage | 10Mi |

### Resource Granularity

- CPU: 250m increments
- Memory: 256Mi increments
- Autopilot adjusts requests to fit predefined compute classes

## Autopilot Restrictions

Compared to Standard GKE, Autopilot has some restrictions:

1. **No SSH to nodes** - Nodes are managed by Google
2. **No privileged containers** - Security restriction
3. **No host networking** - Pods use pod networking
4. **Limited DaemonSets** - Only for specific use cases (monitoring, logging)
5. **No custom node configurations** - Node settings managed by Google
6. **Resource requests required** - Must specify CPU and memory requests

## Pricing

Autopilot pricing is per-pod:

```
Cost = (CPU requested * CPU price) + (Memory requested * Memory price) + (Ephemeral storage * storage price)
```

Per-second billing with 1-minute minimum.

## Scaling

Autopilot handles node provisioning automatically:
- Nodes added when pods are pending
- Nodes removed when underutilized
- No node pool management needed
- No cluster autoscaler configuration needed

## Workload Separation

Use Kubernetes namespaces and resource quotas:

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: team-quota
  namespace: team-a
spec:
  hard:
    requests.cpu: "10"
    requests.memory: "20Gi"
    pods: "50"
```

## Migration from Standard to Autopilot

There is no in-place migration. Create a new Autopilot cluster and migrate workloads:

1. Create Autopilot cluster
2. Add resource requests to all workloads
3. Remove node-specific configurations (nodeSelector for node types, etc.)
4. Remove privileged container settings
5. Deploy workloads to new cluster
6. Switch traffic
7. Delete old Standard cluster
