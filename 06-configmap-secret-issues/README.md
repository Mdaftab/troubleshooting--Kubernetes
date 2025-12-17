# ⚙️ ConfigMap & Secret Troubleshooting

This section covers configuration-related issues with ConfigMaps and Secrets.

## 📋 Scenarios

| # | Scenario | Issue | Difficulty |
|---|----------|-------|------------|
| 01 | Missing ConfigMap | Pod fails due to missing ConfigMap | ⭐ Easy |
| 02 | Missing Secret | Pod fails due to missing Secret | ⭐ Easy |
| 03 | Wrong Key Reference | Environment variable not set | ⭐⭐ Medium |

## 🔍 ConfigMap vs Secret

```
┌─────────────────────────────────────────────────────────────────┐
│                                                                  │
│  ConfigMap                          Secret                       │
│  ──────────                         ──────                       │
│  • Plain text data                  • Base64 encoded data        │
│  • Config files                     • Passwords, tokens          │
│  • Environment variables            • TLS certificates           │
│  • Command arguments                • API keys                   │
│                                                                  │
│  Both can be:                                                    │
│  • Mounted as volumes                                           │
│  • Exposed as environment variables                             │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## 🛠️ Key Commands

```bash
# ConfigMaps
kubectl get configmaps
kubectl describe configmap <name>
kubectl get configmap <name> -o yaml

# Secrets
kubectl get secrets
kubectl describe secret <name>
kubectl get secret <name> -o jsonpath='{.data.<key>}' | base64 -d

# Create ConfigMap
kubectl create configmap my-config --from-literal=key1=value1
kubectl create configmap my-config --from-file=config.txt

# Create Secret
kubectl create secret generic my-secret --from-literal=password=secret123
kubectl create secret generic my-secret --from-file=tls.crt
```

## 🎯 Usage Patterns

### Environment Variables
```yaml
env:
- name: DATABASE_URL
  valueFrom:
    configMapKeyRef:
      name: app-config
      key: database_url
- name: DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: db-secret
      key: password
```

### Volume Mounts
```yaml
volumes:
- name: config-volume
  configMap:
    name: app-config
- name: secret-volume
  secret:
    secretName: app-secret

volumeMounts:
- name: config-volume
  mountPath: /etc/config
- name: secret-volume
  mountPath: /etc/secrets
```

