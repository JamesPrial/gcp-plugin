# Load Balancing Reference

## Load Balancer Types

| Type | Scope | Proxy | Protocol |
|------|-------|-------|----------|
| External HTTP(S) | Global | Yes | HTTP/HTTPS |
| Internal HTTP(S) | Regional | Yes | HTTP/HTTPS |
| External TCP Proxy | Global | Yes | TCP |
| External SSL Proxy | Global | Yes | SSL |
| External TCP/UDP Network | Regional | No | TCP/UDP |
| Internal TCP/UDP | Regional | No | TCP/UDP |

## External HTTP(S) Load Balancer

### Components

1. **Forwarding rule** - IP address and port
2. **Target proxy** - Routes to URL map
3. **URL map** - Routes requests to backend services
4. **Backend service** - Health checks and backends
5. **Health check** - Monitors backend health

### Create for Cloud Run

```bash
# Reserve global IP
gcloud compute addresses create lb-ip --global

# Create serverless NEG
gcloud compute network-endpoint-groups create NEG_NAME \
  --region=REGION \
  --network-endpoint-type=serverless \
  --cloud-run-service=SERVICE

# Create backend service
gcloud compute backend-services create BACKEND \
  --global \
  --load-balancing-scheme=EXTERNAL_MANAGED

# Add NEG to backend
gcloud compute backend-services add-backend BACKEND \
  --global \
  --network-endpoint-group=NEG_NAME \
  --network-endpoint-group-region=REGION

# Create URL map
gcloud compute url-maps create URL_MAP \
  --default-service=BACKEND

# Create target proxy
gcloud compute target-http-proxies create PROXY \
  --url-map=URL_MAP

# Create forwarding rule
gcloud compute forwarding-rules create FWD_RULE \
  --global \
  --target-http-proxy=PROXY \
  --address=lb-ip \
  --ports=80
```

### Add SSL (HTTPS)

```bash
# Create managed SSL certificate
gcloud compute ssl-certificates create CERT \
  --domains=example.com \
  --global

# Create HTTPS target proxy
gcloud compute target-https-proxies create PROXY \
  --url-map=URL_MAP \
  --ssl-certificates=CERT

# Create HTTPS forwarding rule
gcloud compute forwarding-rules create FWD_RULE \
  --global \
  --target-https-proxy=PROXY \
  --address=lb-ip \
  --ports=443
```

### URL Map Routing

```yaml
# url-map.yaml
defaultService: projects/PROJECT/global/backendServices/default
hostRules:
  - hosts: ["api.example.com"]
    pathMatcher: api
  - hosts: ["app.example.com"]
    pathMatcher: app
pathMatchers:
  - name: api
    defaultService: projects/PROJECT/global/backendServices/api-backend
    routeRules:
      - matchRules:
          - prefixMatch: /v2/
        service: projects/PROJECT/global/backendServices/api-v2-backend
  - name: app
    defaultService: projects/PROJECT/global/backendServices/app-backend
```

## Cloud CDN

```bash
# Enable CDN on backend service
gcloud compute backend-services update BACKEND \
  --global \
  --enable-cdn

# Set cache policy
gcloud compute backend-services update BACKEND \
  --global \
  --enable-cdn \
  --cache-mode=CACHE_ALL_STATIC \
  --default-ttl=3600

# Invalidate cache
gcloud compute url-maps invalidate-cdn-cache URL_MAP \
  --path="/images/*"
```

## Cloud Armor (WAF)

```bash
# Create security policy
gcloud compute security-policies create POLICY

# Add rate limiting rule
gcloud compute security-policies rules create 1000 \
  --security-policy=POLICY \
  --action=rate-based-ban \
  --rate-limit-threshold-count=100 \
  --rate-limit-threshold-interval-sec=60 \
  --ban-duration-sec=600

# Add IP allowlist
gcloud compute security-policies rules create 900 \
  --security-policy=POLICY \
  --src-ip-ranges="203.0.113.0/24" \
  --action=allow

# Attach to backend
gcloud compute backend-services update BACKEND \
  --global \
  --security-policy=POLICY
```

## Health Checks

```bash
# HTTP health check
gcloud compute health-checks create http HC_NAME \
  --port=8080 \
  --request-path=/health \
  --check-interval=10s \
  --timeout=5s \
  --healthy-threshold=2 \
  --unhealthy-threshold=3

# TCP health check
gcloud compute health-checks create tcp HC_NAME \
  --port=3306 \
  --check-interval=10s
```
