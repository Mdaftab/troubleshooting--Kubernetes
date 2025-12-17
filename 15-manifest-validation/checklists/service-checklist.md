# 🌐 Service Pre-Flight Checklist

Use this checklist before applying any Service manifest.

## Quick Commands

```bash
# Validate Service:
kubectl apply -f service.yaml --dry-run=server

# Check if target pods exist:
kubectl get pods -l <your-selector-labels>

# After applying, check endpoints:
kubectl get endpoints <service-name>
```

---

## 📋 Complete Checklist

### 1️⃣ Syntax & Structure

- [ ] **YAML syntax valid**
- [ ] **apiVersion**: `v1`
- [ ] **kind**: `Service` (capital S)
- [ ] **metadata.name**: DNS-compatible (this becomes the DNS name!)

```yaml
# ✅ Good:
apiVersion: v1
kind: Service
metadata:
  name: my-backend      # Accessible as: my-backend.namespace.svc.cluster.local

# ❌ Bad:
metadata:
  name: My_Backend      # Invalid DNS name!
```

---

### 2️⃣ Selector ⚠️ CRITICAL

- [ ] **Selector labels match Pod labels EXACTLY**
- [ ] **Target pods exist** with matching labels
- [ ] **No typos** in label values

```yaml
# Pod has:
metadata:
  labels:
    app: backend
    tier: api

# ✅ Service selector matches:
spec:
  selector:
    app: backend        # Must match pod label exactly!

# ❌ Service selector doesn't match:
spec:
  selector:
    app: back-end       # Typo! Different from pod label
```

**Verify:**
```bash
# Check pod labels:
kubectl get pods --show-labels

# Check if selector matches any pods:
kubectl get pods -l app=backend
```

---

### 3️⃣ Ports ⚠️ CRITICAL

- [ ] **port**: What clients connect to (Service port)
- [ ] **targetPort**: Where container listens (must match containerPort)
- [ ] **Ports are integers** (not strings)
- [ ] **targetPort matches container's actual port**

```yaml
# Container listens on 8080:
containers:
- name: app
  ports:
  - containerPort: 8080

# ✅ Service targetPort matches:
spec:
  ports:
  - port: 80            # Clients use this
    targetPort: 8080    # Must match containerPort!

# ❌ Service targetPort wrong:
spec:
  ports:
  - port: 80
    targetPort: 80      # Container listens on 8080, not 80!
```

**Port flow:**
```
Client → Service:port → Pod:targetPort → Container:containerPort → App
```

---

### 4️⃣ Service Type

- [ ] **Correct type** for use case
- [ ] **nodePort** (if NodePort) in valid range (30000-32767)

| Type | When to Use |
|------|-------------|
| ClusterIP (default) | Internal services |
| NodePort | Dev/test, direct node access |
| LoadBalancer | Production, external access |
| Headless (clusterIP: None) | StatefulSets |

```yaml
# ✅ NodePort with valid port:
spec:
  type: NodePort
  ports:
  - port: 80
    nodePort: 30080     # Valid: 30000-32767

# ❌ NodePort with invalid port:
spec:
  type: NodePort
  ports:
  - port: 80
    nodePort: 8080      # Invalid! Must be 30000-32767
```

---

### 5️⃣ Headless Service (Special Case)

- [ ] **clusterIP: None** for headless
- [ ] Used with StatefulSet or when you need direct pod IPs

```yaml
# ✅ Correct headless service:
spec:
  clusterIP: None       # This makes it headless
  selector:
    app: database
```

---

## 🔧 Validation Commands

```bash
# 1. Validate Service manifest
kubectl apply -f service.yaml --dry-run=server

# 2. After applying - check endpoints (MOST IMPORTANT!)
kubectl get endpoints <service-name>

# If endpoints show <none>, selector doesn't match any pods!

# 3. Test DNS resolution
kubectl run test --rm -it --image=busybox -- nslookup <service-name>

# 4. Test connectivity
kubectl run test --rm -it --image=busybox -- wget -qO- http://<service-name>:<port>

# 5. Debug with describe
kubectl describe svc <service-name>
```

---

## 🔍 Common Problems & Checks

### No Endpoints

```bash
kubectl get endpoints my-service
# Shows: <none>

# FIX: Check selector matches pod labels
kubectl get pods --show-labels
kubectl describe svc my-service | grep Selector
```

### Connection Refused

```bash
# Check targetPort matches containerPort
kubectl describe pod <pod-name> | grep Port
kubectl describe svc <service-name> | grep TargetPort
```

### DNS Not Resolving

```bash
# Check CoreDNS is running
kubectl get pods -n kube-system -l k8s-app=kube-dns

# Test DNS from another pod
kubectl run dns-test --rm -it --image=busybox -- nslookup <service-name>
```

---

## ✅ Final Check

Before `kubectl apply`:

```
□ Pods with matching labels exist
□ Selector matches pod labels (case-sensitive!)
□ targetPort matches containerPort
□ Service type appropriate
□ Dry-run passes
```

After `kubectl apply`:

```
□ kubectl get endpoints <name> shows pod IPs
□ DNS resolution works
□ Traffic flows correctly
```

