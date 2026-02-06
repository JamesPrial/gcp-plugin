---
name: gcp-networking
description: This skill should be used when the user asks about "VPC", "subnets", "firewall rules", "load balancers", "Cloud NAT", "private Google access", "serverless VPC connector", "IP addresses", or networking configuration in Google Cloud Platform.
version: 0.1.0
---

# GCP Networking

## VPC Networks

### Create a VPC

```bash
# Create a custom mode VPC (recommended)
gcloud compute networks create VPC_NAME \
  --subnet-mode=custom

# Create a subnet
gcloud compute networks subnets create SUBNET_NAME \
  --network=VPC_NAME \
  --region=REGION \
  --range=10.0.0.0/24
```

### List Networks

```bash
gcloud compute networks list
gcloud compute networks subnets list --network=VPC_NAME
```

## Firewall Rules

```bash
# Allow SSH
gcloud compute firewall-rules create allow-ssh \
  --network=VPC_NAME \
  --allow=tcp:22 \
  --source-ranges=0.0.0.0/0 \
  --target-tags=ssh

# Allow HTTP/HTTPS
gcloud compute firewall-rules create allow-http \
  --network=VPC_NAME \
  --allow=tcp:80,tcp:443 \
  --source-ranges=0.0.0.0/0

# Allow internal traffic
gcloud compute firewall-rules create allow-internal \
  --network=VPC_NAME \
  --allow=tcp,udp,icmp \
  --source-ranges=10.0.0.0/8

# List firewall rules
gcloud compute firewall-rules list --filter="network=VPC_NAME"
```

## Cloud NAT

Enable outbound internet access for VMs without external IPs:

```bash
# Create a router
gcloud compute routers create ROUTER_NAME \
  --network=VPC_NAME \
  --region=REGION

# Create NAT configuration
gcloud compute routers nats create NAT_NAME \
  --router=ROUTER_NAME \
  --region=REGION \
  --nat-all-subnet-ip-ranges \
  --auto-allocate-nat-external-ips
```

## Serverless VPC Connector

Connect Cloud Run, Cloud Functions, or App Engine to a VPC:

```bash
# Create a connector
gcloud compute networks vpc-access connectors create CONNECTOR_NAME \
  --region=REGION \
  --network=VPC_NAME \
  --range=10.8.0.0/28

# Use with Cloud Run
gcloud run deploy SERVICE \
  --vpc-connector=CONNECTOR_NAME \
  --vpc-egress=all-traffic
```

## Load Balancing

### Types

| Type | Use Case |
|------|----------|
| HTTP(S) LB | Web apps, global, CDN integration |
| TCP/SSL Proxy LB | Non-HTTP TCP with SSL termination |
| Network LB | High-performance, regional, passthrough |
| Internal HTTP(S) LB | Internal microservices |
| Internal TCP/UDP LB | Internal non-HTTP services |

### HTTP(S) Load Balancer (External)

Setting up an external HTTP(S) LB involves several components. Use Cloud Run with a custom domain for simpler web service load balancing.

For full networking reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/networking/references/vpc.md`.
For load balancing details, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/networking/references/load-balancing.md`.

## Private Google Access

Allow VMs without external IPs to access Google APIs:

```bash
gcloud compute networks subnets update SUBNET_NAME \
  --region=REGION \
  --enable-private-ip-google-access
```

## Static IP Addresses

```bash
# Reserve a static external IP
gcloud compute addresses create IP_NAME --region=REGION

# Reserve a global static IP (for load balancers)
gcloud compute addresses create IP_NAME --global

# List reserved IPs
gcloud compute addresses list
```
