# GKE Clusters Reference

## Cluster Creation Options

```bash
gcloud container clusters create CLUSTER \
  --region=REGION \
  --num-nodes=3 \
  --machine-type=e2-standard-4 \
  --disk-size=100GB \
  --disk-type=pd-ssd \
  --enable-autoscaling --min-nodes=1 --max-nodes=10 \
  --enable-autorepair \
  --enable-autoupgrade \
  --enable-ip-alias \
  --enable-network-policy \
  --enable-vertical-pod-autoscaling \
  --workload-pool=PROJECT.svc.id.goog \
  --release-channel=regular \
  --network=VPC --subnetwork=SUBNET \
  --cluster-secondary-range-name=pods \
  --services-secondary-range-name=services \
  --enable-master-authorized-networks \
  --master-authorized-networks=CIDR_RANGE
```

## Node Pools

```bash
# Create node pool
gcloud container node-pools create POOL \
  --cluster=CLUSTER \
  --region=REGION \
  --machine-type=e2-standard-8 \
  --num-nodes=3 \
  --enable-autoscaling --min-nodes=0 --max-nodes=10 \
  --node-labels=workload=batch \
  --node-taints=dedicated=batch:NoSchedule

# List pools
gcloud container node-pools list --cluster=CLUSTER --region=REGION

# Resize pool
gcloud container node-pools update POOL \
  --cluster=CLUSTER --region=REGION \
  --enable-autoscaling --min-nodes=1 --max-nodes=20

# Delete pool
gcloud container node-pools delete POOL --cluster=CLUSTER --region=REGION
```

## GPU Node Pools

```bash
gcloud container node-pools create gpu-pool \
  --cluster=CLUSTER --region=REGION \
  --machine-type=n1-standard-4 \
  --accelerator=type=nvidia-tesla-t4,count=1 \
  --num-nodes=1 \
  --enable-autoscaling --min-nodes=0 --max-nodes=4
```

## Cluster Upgrades

```bash
# Check available versions
gcloud container get-server-config --region=REGION

# Upgrade control plane
gcloud container clusters upgrade CLUSTER \
  --region=REGION \
  --master

# Upgrade node pools
gcloud container clusters upgrade CLUSTER \
  --region=REGION \
  --node-pool=POOL

# Set maintenance window
gcloud container clusters update CLUSTER \
  --region=REGION \
  --maintenance-window-start="2024-01-01T02:00:00Z" \
  --maintenance-window-end="2024-01-01T06:00:00Z" \
  --maintenance-window-recurrence="FREQ=WEEKLY;BYDAY=SA,SU"
```

## Release Channels

| Channel | Description |
|---------|-------------|
| `rapid` | Latest features, less stable |
| `regular` | Balance of features and stability (default) |
| `stable` | Most stable, newest features last |
| `None` | Manual version management |

```bash
gcloud container clusters update CLUSTER \
  --region=REGION \
  --release-channel=regular
```

## Private Clusters

```bash
gcloud container clusters create CLUSTER \
  --region=REGION \
  --enable-private-nodes \
  --enable-private-endpoint \
  --master-ipv4-cidr=172.16.0.0/28 \
  --enable-master-authorized-networks \
  --master-authorized-networks=ADMIN_CIDR
```

## Monitoring

```bash
# Enable managed Prometheus
gcloud container clusters update CLUSTER \
  --region=REGION \
  --enable-managed-prometheus

# View cluster operations
gcloud container operations list --region=REGION
```
