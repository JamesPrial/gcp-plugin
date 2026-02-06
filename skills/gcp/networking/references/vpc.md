# VPC Networking Reference

## Network Management

```bash
# Create custom VPC
gcloud compute networks create VPC_NAME --subnet-mode=custom

# Create auto VPC (auto-creates subnets in each region)
gcloud compute networks create VPC_NAME --subnet-mode=auto

# Delete network
gcloud compute networks delete VPC_NAME

# List networks
gcloud compute networks list

# Describe network
gcloud compute networks describe VPC_NAME
```

## Subnet Management

```bash
# Create subnet
gcloud compute networks subnets create SUBNET \
  --network=VPC_NAME \
  --region=REGION \
  --range=10.0.0.0/24

# Create subnet with secondary ranges (for GKE)
gcloud compute networks subnets create SUBNET \
  --network=VPC_NAME \
  --region=REGION \
  --range=10.0.0.0/24 \
  --secondary-range=pods=10.1.0.0/16,services=10.2.0.0/20

# Enable Private Google Access
gcloud compute networks subnets update SUBNET \
  --region=REGION \
  --enable-private-ip-google-access

# Enable flow logs
gcloud compute networks subnets update SUBNET \
  --region=REGION \
  --enable-flow-logs

# Expand IP range
gcloud compute networks subnets expand-ip-range SUBNET \
  --region=REGION \
  --prefix-length=20
```

## Firewall Rules

```bash
# Create rule
gcloud compute firewall-rules create RULE \
  --network=VPC_NAME \
  --allow=tcp:80,tcp:443 \
  --source-ranges=0.0.0.0/0 \
  --target-tags=web-server \
  --priority=1000 \
  --direction=INGRESS

# Egress rule
gcloud compute firewall-rules create RULE \
  --network=VPC_NAME \
  --allow=tcp:3306 \
  --destination-ranges=10.0.1.0/24 \
  --target-tags=db-client \
  --direction=EGRESS

# Deny rule
gcloud compute firewall-rules create RULE \
  --network=VPC_NAME \
  --action=DENY \
  --rules=tcp:22 \
  --source-ranges=0.0.0.0/0 \
  --priority=900

# List rules
gcloud compute firewall-rules list --filter="network=VPC_NAME"

# Delete rule
gcloud compute firewall-rules delete RULE
```

## Cloud NAT

```bash
# Create router
gcloud compute routers create ROUTER \
  --network=VPC_NAME \
  --region=REGION

# Create NAT
gcloud compute routers nats create NAT_NAME \
  --router=ROUTER \
  --region=REGION \
  --nat-all-subnet-ip-ranges \
  --auto-allocate-nat-external-ips

# With specific subnets
gcloud compute routers nats create NAT_NAME \
  --router=ROUTER \
  --region=REGION \
  --nat-custom-subnet-ip-ranges=SUBNET \
  --auto-allocate-nat-external-ips

# Update min ports per VM
gcloud compute routers nats update NAT_NAME \
  --router=ROUTER \
  --region=REGION \
  --min-ports-per-vm=256
```

## Serverless VPC Access

```bash
# Create connector
gcloud compute networks vpc-access connectors create CONNECTOR \
  --region=REGION \
  --network=VPC_NAME \
  --range=10.8.0.0/28 \
  --min-instances=2 \
  --max-instances=10 \
  --machine-type=e2-micro

# List connectors
gcloud compute networks vpc-access connectors list --region=REGION

# Use with Cloud Run
gcloud run deploy SERVICE \
  --vpc-connector=CONNECTOR \
  --vpc-egress=all-traffic

# Delete connector
gcloud compute networks vpc-access connectors delete CONNECTOR --region=REGION
```

## Static IP Addresses

```bash
# Reserve regional external IP
gcloud compute addresses create IP_NAME --region=REGION

# Reserve global external IP (for GCLB)
gcloud compute addresses create IP_NAME --global

# Reserve internal IP
gcloud compute addresses create IP_NAME \
  --region=REGION \
  --subnet=SUBNET \
  --addresses=10.0.0.100

# List addresses
gcloud compute addresses list
gcloud compute addresses describe IP_NAME --region=REGION
```

## VPC Peering

```bash
# Create peering connection
gcloud compute networks peerings create PEERING_NAME \
  --network=VPC_NAME \
  --peer-network=PEER_VPC \
  --peer-project=PEER_PROJECT

# List peerings
gcloud compute networks peerings list --network=VPC_NAME

# Delete peering
gcloud compute networks peerings delete PEERING_NAME --network=VPC_NAME
```

## Private Service Connect

Connect to Google APIs and third-party services privately:

```bash
# Create endpoint
gcloud compute forwarding-rules create ENDPOINT \
  --region=REGION \
  --network=VPC_NAME \
  --subnet=SUBNET \
  --target-service-attachment=SERVICE_ATTACHMENT \
  --address=INTERNAL_IP
```
