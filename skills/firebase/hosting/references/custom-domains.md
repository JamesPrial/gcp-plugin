# Firebase Hosting Custom Domains Reference

## Add a Custom Domain

1. Go to Firebase Console > Hosting > Custom Domains
2. Click "Add custom domain"
3. Enter domain name (e.g., `example.com`)
4. Verify ownership via DNS TXT record
5. Add DNS A records pointing to Firebase

## DNS Configuration

### Root Domain (example.com)

Add A records:
```
example.com    A    151.101.1.195
example.com    A    151.101.65.195
```

### Subdomain (app.example.com)

Add CNAME record:
```
app.example.com    CNAME    PROJECT-ID.web.app.
```

## SSL Certificates

- Automatic SSL via Let's Encrypt
- Provisioned after DNS verification
- Can take up to 24 hours
- Auto-renewed before expiration

## Multiple Domains

```json
{
  "hosting": {
    "public": "dist",
    "rewrites": [{"source": "**", "destination": "/index.html"}]
  }
}
```

Multiple custom domains can point to the same Hosting site.

## Domain Verification

### Quick Verification (TXT Record)

Add TXT record to DNS:
```
_firebase.example.com    TXT    firebase-project-id-verification-code
```

### Advanced Verification

For domains managed by third-party services, Firebase may require additional verification steps via the Console.

## Removing a Custom Domain

1. Firebase Console > Hosting > Custom Domains
2. Click domain > Remove
3. Remove DNS records from your DNS provider

## Troubleshooting

- **SSL not provisioning**: Verify DNS records are correct, wait up to 24h
- **Domain not resolving**: Check A records or CNAME is correct
- **Mixed content**: Ensure all resources use HTTPS
- **www redirect**: Add both `example.com` and `www.example.com`, configure redirect
