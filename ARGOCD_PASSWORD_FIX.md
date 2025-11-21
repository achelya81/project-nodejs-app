# ArgoCD Password Authentication Fix

## Problem

The ArgoCD deployment workflow was not properly setting the admin password. The bcrypt hash was not being correctly encoded in the Kubernetes secret, resulting in authentication failures.

## Root Cause

1. The Helm chart's `configs.secret.argocdServerAdminPassword` parameter was not properly handling the bcrypt hash
2. The hash needed to be manually set in the `argocd-secret` after deployment
3. The base64 encoding of the bcrypt hash was not being done correctly

## Solution

The workflow has been updated with the following changes:

### 1. Install htpasswd Tool

Added a step to ensure `htpasswd` is installed before generating the password:

```yaml
- name: Install htpasswd
  run: |
    sudo apt-get update
    sudo apt-get install -y apache2-utils
```

### 2. Generate and Verify Bcrypt Hash

Enhanced password generation with validation:

```yaml
- name: Generate ArgoCD Admin Password
  run: |
    # Generate password
    ADMIN_PASSWORD=$(openssl rand -base64 16 | tr -d "=+/" | cut -c1-16)
    
    # Hash with bcrypt
    HASHED_PASSWORD=$(htpasswd -nbBC 10 "" "$ADMIN_PASSWORD" | tr -d ':\n' | sed 's/$2y/$2a/')
    
    # Verify hash format (must start with $2a$ or $2b$)
    if [[ ! $HASHED_PASSWORD =~ ^\$2[ab]\$[0-9]{2}\$ ]]; then
      echo "ERROR: Invalid bcrypt hash generated!"
      exit 1
    fi
```

### 3. Deploy ArgoCD Without Password Parameter

Removed the password parameter from Helm deployment to avoid conflicts:

```yaml
helm install argocd argo/argo-cd \
  --namespace argocd \
  --create-namespace \
  --set server.service.type=ClusterIP \
  # Removed: --set configs.secret.argocdServerAdminPassword=...
```

### 4. Manually Set Password in Secret

Added a dedicated step to properly set the password after deployment:

```yaml
- name: Set ArgoCD Admin Password
  run: |
    # Wait for secret to exist
    kubectl wait --for=condition=complete --timeout=60s \
      secret/argocd-secret -n argocd
    
    # Update secret with proper base64 encoding
    kubectl patch secret argocd-secret -n argocd \
      -p "{\"data\":{\"admin.password\":\"$(echo -n "$HASHED_PASSWORD" | base64 -w0)\"}}"
    
    # Verify the hash
    STORED_HASH=$(kubectl get secret argocd-secret -n argocd \
      -o jsonpath="{.data.admin\.password}" | base64 --decode)
    
    if [[ $STORED_HASH =~ ^\$2[ab]\$[0-9]{2}\$ ]]; then
      echo "Password hash verified successfully"
    else
      echo "ERROR: Password hash verification failed!"
      exit 1
    fi
```

### 5. Restart ArgoCD Server

Added a step to restart the server to apply the new password:

```yaml
- name: Restart ArgoCD Server
  run: |
    kubectl rollout restart deployment/argocd-server -n argocd
    kubectl rollout status deployment/argocd-server -n argocd --timeout=5m
```

## Manual Password Reset (If Needed)

If you need to reset the password manually:

```bash
# 1. Install htpasswd
sudo apt-get update && sudo apt-get install -y apache2-utils

# 2. Set your password
NEW_PASSWORD="YourSecurePassword123!"

# 3. Generate bcrypt hash
HASHED=$(htpasswd -nbBC 10 "" "$NEW_PASSWORD" | tr -d ':\n' | sed 's/$2y/$2a/')

# 4. Update the secret
kubectl patch secret argocd-secret -n argocd \
  -p "{\"data\":{\"admin.password\":\"$(echo -n "$HASHED" | base64 -w0)\"}}"

# 5. Restart ArgoCD server
kubectl rollout restart deployment/argocd-server -n argocd
kubectl rollout status deployment/argocd-server -n argocd

echo "Password reset to: $NEW_PASSWORD"
```

## Verification

After deployment, verify the password works:

```bash
# Start port-forward
kubectl port-forward -n argocd svc/argocd-server 8080:443 &

# Test login
argocd login localhost:8080 --username admin --password 'YOUR_PASSWORD' --insecure
```

You should see: `'admin:login' logged in successfully`

## Password Format Requirements

ArgoCD requires passwords to be stored as **bcrypt hashes** in the format:

```
$2a$10$XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

Where:
- `$2a$` or `$2b$` = bcrypt algorithm identifier
- `10` = cost factor (number of rounds)
- Remaining characters = salt + hash

## Testing

The workflow now includes validation at multiple points:

1. ✅ Verify bcrypt hash format after generation
2. ✅ Verify hash is correctly stored in secret
3. ✅ Restart server to apply changes
4. ✅ Provide clear password in workflow output

## Future Deployments

With these changes, future ArgoCD deployments will:

1. Generate a secure random password
2. Create a proper bcrypt hash
3. Store it correctly in the Kubernetes secret
4. Restart the server to apply changes
5. Display the password in the workflow summary

The password will work immediately after deployment completes.
