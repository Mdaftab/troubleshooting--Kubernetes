# 🚀 Deployment Pre-Flight Checklist

Use this checklist before applying any Deployment manifest.

## Quick Command

```bash
# Run this first:
kubectl apply -f deployment.yaml --dry-run=server
kubectl diff -f deployment.yaml
```

---

## 📋 Complete Checklist

### 1️⃣ Syntax & Structure

- [ ] **YAML syntax valid** - No tabs, correct indentation
- [ ] **apiVersion**: `apps/v1`
- [ ] **kind**: `Deployment` (capital D)
- [ ] **metadata.name**: DNS-compatible (lowercase, hyphens OK, no underscores)

```yaml
# ✅ Good names:
metadata:
  name: my-app
  name: backend-service-v2

# ❌ Bad names:
metadata:
  name: My_App          # No uppercase or underscores
  name: my.app          # No dots
```

---

### 2️⃣ Selectors & Labels ⚠️ CRITICAL

- [ ] **selector.matchLabels** matches **template.metadata.labels** EXACTLY

```yaml
# ✅ Correct - Labels match:
spec:
  selector:
    matchLabels:
      app: myapp        # ←── These MUST match
  template:
    metadata:
      labels:
        app: myapp      # ←── These MUST match

# ❌ Wrong - Labels don't match:
spec:
  selector:
    matchLabels:
      app: my-app       # ←── Different!
  template:
    metadata:
      labels:
        app: myapp      # ←── Different!
```

**Verify with:**
```bash
kubectl get deployment <name> -o yaml | grep -A5 selector
kubectl get deployment <name> -o yaml | grep -A10 template:
```

---

### 3️⃣ Container Image

- [ ] **Image uses specific tag** (NOT `:latest`)
- [ ] **Image exists** (can be pulled)
- [ ] **Registry accessible** from cluster

```yaml
# ✅ Good:
image: nginx:1.25.3
image: myregistry.com/app:v2.1.0
image: myregistry.com/app@sha256:abc123...

# ❌ Bad:
image: nginx:latest     # Never use latest!
image: nginx            # Defaults to latest!
image: ngnix:1.25.3     # Typo!
```

**Verify image:**
```bash
docker pull nginx:1.25.3
```

---

### 4️⃣ Ports

- [ ] **containerPort** matches what application listens on
- [ ] **Port numbers** are integers (not strings)
- [ ] **Named ports** for clarity (recommended)

```yaml
# ✅ Good:
ports:
- name: http
  containerPort: 80     # Integer

# ❌ Bad:
ports:
- containerPort: "80"   # String - WRONG!
- containerPort: 80000  # Invalid port number
```

---

### 5️⃣ Resources ⚠️ HIGHLY RECOMMENDED

- [ ] **requests.memory** set
- [ ] **requests.cpu** set
- [ ] **limits.memory** set (prevents OOM)
- [ ] **limits.cpu** set
- [ ] **requests <= limits**

```yaml
# ✅ Good:
resources:
  requests:
    memory: "128Mi"
    cpu: "100m"
  limits:
    memory: "256Mi"
    cpu: "500m"

# ❌ Bad:
resources:
  requests:
    memory: "256Mi"     # Requests > Limits!
  limits:
    memory: "128Mi"     # Lower than requests!
```

---

### 6️⃣ Probes ⚠️ HIGHLY RECOMMENDED

- [ ] **livenessProbe** configured
- [ ] **readinessProbe** configured
- [ ] **Probe paths exist** in application
- [ ] **Probe ports correct**
- [ ] **initialDelaySeconds** appropriate for startup time

```yaml
# ✅ Good:
livenessProbe:
  httpGet:
    path: /healthz      # Must exist!
    port: 80            # Must be correct!
  initialDelaySeconds: 15
  periodSeconds: 20

readinessProbe:
  httpGet:
    path: /ready
    port: 80
  initialDelaySeconds: 5
  periodSeconds: 10
```

---

### 7️⃣ Strategy (for Updates)

- [ ] **strategy.type** appropriate (RollingUpdate or Recreate)
- [ ] **maxSurge/maxUnavailable** set for RollingUpdate

```yaml
# ✅ Good - Zero downtime:
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1
    maxUnavailable: 0
```

---

### 8️⃣ ConfigMap/Secret References

- [ ] Referenced **ConfigMaps exist**
- [ ] Referenced **Secrets exist**
- [ ] **Key names correct**

```bash
# Verify ConfigMap exists:
kubectl get configmap <name>

# Verify Secret exists:
kubectl get secret <name>
```

---

## 🔧 Validation Commands

```bash
# 1. Basic validation
kubectl apply -f deployment.yaml --dry-run=client -o yaml

# 2. Server-side validation
kubectl apply -f deployment.yaml --dry-run=server

# 3. See differences
kubectl diff -f deployment.yaml

# 4. Lint with kube-linter
kube-linter lint deployment.yaml

# 5. Validate schema
kubeval deployment.yaml
```

---

## ✅ Final Check

Before `kubectl apply`:

```
□ Dry-run passes (client AND server)
□ Diff looks correct
□ No lint errors
□ Team review (for production)
```

