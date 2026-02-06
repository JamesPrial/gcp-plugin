# Compute Engine Reference

## Instance Management

```bash
# Create instance with all options
gcloud compute instances create INSTANCE \
  --zone=ZONE \
  --machine-type=e2-medium \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --boot-disk-size=20GB \
  --boot-disk-type=pd-ssd \
  --tags=http-server,https-server \
  --metadata-from-file=startup-script=startup.sh \
  --service-account=SA_EMAIL \
  --scopes=cloud-platform \
  --network=VPC \
  --subnet=SUBNET \
  --no-address  # No external IP

# List instances
gcloud compute instances list
gcloud compute instances list --filter="zone:us-central1-a AND status:RUNNING"

# Start/stop/delete
gcloud compute instances start INSTANCE --zone=ZONE
gcloud compute instances stop INSTANCE --zone=ZONE
gcloud compute instances delete INSTANCE --zone=ZONE

# Resize machine type (must stop first)
gcloud compute instances stop INSTANCE --zone=ZONE
gcloud compute instances set-machine-type INSTANCE --machine-type=e2-standard-4 --zone=ZONE
gcloud compute instances start INSTANCE --zone=ZONE
```

## Machine Type Families

| Family | Prefix | Use Case |
|--------|--------|----------|
| General Purpose | `e2`, `n2`, `n2d` | Balanced workloads |
| Compute Optimized | `c2`, `c2d` | CPU-intensive, HPC |
| Memory Optimized | `m2`, `m3` | Large in-memory databases |
| Accelerator Optimized | `a2`, `g2` | GPU/ML workloads |
| Tau | `t2d`, `t2a` | Scale-out workloads |

## Startup Scripts

```bash
# Inline metadata
--metadata=startup-script='#!/bin/bash
apt-get update
apt-get install -y nginx'

# From file
--metadata-from-file=startup-script=startup.sh

# From GCS
--metadata=startup-script-url=gs://BUCKET/startup.sh
```

## SSH and SCP

```bash
# SSH into instance
gcloud compute ssh INSTANCE --zone=ZONE

# SSH with specific user
gcloud compute ssh USER@INSTANCE --zone=ZONE

# SCP files
gcloud compute scp LOCAL_FILE INSTANCE:~/REMOTE_PATH --zone=ZONE
gcloud compute scp INSTANCE:~/REMOTE_PATH LOCAL_FILE --zone=ZONE

# SSH tunnel
gcloud compute ssh INSTANCE --zone=ZONE -- -L 8080:localhost:80
```

## Disks

```bash
# Create a persistent disk
gcloud compute disks create DISK --size=100GB --type=pd-ssd --zone=ZONE

# Attach to instance
gcloud compute instances attach-disk INSTANCE --disk=DISK --zone=ZONE

# Create snapshot
gcloud compute disks snapshot DISK --snapshot-names=SNAP --zone=ZONE
```

## Instance Groups and Autoscaling

```bash
# Create instance template
gcloud compute instance-templates create TEMPLATE \
  --machine-type=e2-medium \
  --image-family=debian-12 \
  --image-project=debian-cloud

# Create managed instance group
gcloud compute instance-groups managed create MIG \
  --template=TEMPLATE \
  --size=3 \
  --zone=ZONE

# Configure autoscaling
gcloud compute instance-groups managed set-autoscaling MIG \
  --max-num-replicas=10 \
  --target-cpu-utilization=0.7 \
  --zone=ZONE
```

## Metadata

```bash
# Set instance metadata
gcloud compute instances add-metadata INSTANCE \
  --metadata=key=value --zone=ZONE

# Set project-wide metadata
gcloud compute project-info add-metadata --metadata=key=value

# Query metadata from within instance
curl -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/attributes/key
```
