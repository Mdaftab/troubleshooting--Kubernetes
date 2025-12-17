# 🏭 Production Readiness Checklist

Complete checklist for production-grade Kubernetes deployments.

---

## 📋 Master Checklist

### 1️⃣ Container Image

| Check | Status |
|-------|--------|
| Specific version tag (not :latest) | ☐ |
| Image scanned for vulnerabilities | ☐ |
| Image from trusted registry | ☐ |
| Image size optimized | ☐ |
| Non-root user configured | ☐ |

```yaml
# ✅ Production-ready:
image: myregistry.com/app:v2.1.0
# OR with digest for immutability:
image: myregistry.com/app@sha256:abc123...
```

---

### 2️⃣ Resource Management

| Check | Status |
|-------|--------|
| CPU requests set | ☐ |
| Memory requests set | ☐ |
| CPU limits set | ☐ |
| Memory limits set | ☐ |
| Values based on actual usage data | ☐ |

```yaml
# ✅ Production-ready:
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "1000m"
```

**Sizing guide:**
- Start with observed usage + 20% buffer
- Memory limits = 2x requests (typically)
- Monitor and adjust based on metrics

---

### 3️⃣ Health Checks

| Check | Status |
|-------|--------|
| Liveness probe configured | ☐ |
| Readiness probe configured | ☐ |
| Startup probe (for slow-starting apps) | ☐ |
| Probe endpoints actually exist | ☐ |
| Timeout values appropriate | ☐ |

```yaml
# ✅ Production-ready:
livenessProbe:
  httpGet:
    path: /healthz
    port: 8080
  initialDelaySeconds: 30
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 3

readinessProbe:
  httpGet:
    path: /ready
    port: 8080
  initialDelaySeconds: 5
  periodSeconds: 5
  failureThreshold: 3

startupProbe:
  httpGet:
    path: /healthz
    port: 8080
  failureThreshold: 30
  periodSeconds: 10
```

---

### 4️⃣ High Availability

| Check | Status |
|-------|--------|
| Multiple replicas (≥2 for HA) | ☐ |
| Pod anti-affinity configured | ☐ |
| Spread across availability zones | ☐ |
| PodDisruptionBudget defined | ☐ |

```yaml
# ✅ Production-ready:
spec:
  replicas: 3
  
  template:
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: topology.kubernetes.io/zone
        whenUnsatisfiable: DoNotSchedule
        labelSelector:
          matchLabels:
            app: myapp

      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
          - labelSelector:
              matchLabels:
                app: myapp
            topologyKey: kubernetes.io/hostname
```

```yaml
# PodDisruptionBudget:
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: myapp-pdb
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: myapp
```

---

### 5️⃣ Security

| Check | Status |
|-------|--------|
| Non-root user | ☐ |
| Read-only root filesystem | ☐ |
| No privilege escalation | ☐ |
| Capabilities dropped | ☐ |
| Network policies defined | ☐ |
| Secrets in Secret objects (not ConfigMaps) | ☐ |

```yaml
# ✅ Production-ready security context:
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 1000
    fsGroup: 2000
    
  containers:
  - name: app
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities:
        drop:
          - ALL
```

---

### 6️⃣ Deployment Strategy

| Check | Status |
|-------|--------|
| Rolling update strategy configured | ☐ |
| maxUnavailable set appropriately | ☐ |
| maxSurge set appropriately | ☐ |
| Revision history limit set | ☐ |

```yaml
# ✅ Zero-downtime deployment:
spec:
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  revisionHistoryLimit: 10
```

---

### 7️⃣ Configuration Management

| Check | Status |
|-------|--------|
| ConfigMaps for non-sensitive config | ☐ |
| Secrets for sensitive data | ☐ |
| Secrets encrypted at rest | ☐ |
| Environment variables named clearly | ☐ |

---

### 8️⃣ Observability

| Check | Status |
|-------|--------|
| Logging to stdout/stderr | ☐ |
| Metrics endpoint exposed | ☐ |
| Prometheus annotations (if applicable) | ☐ |
| Distributed tracing configured | ☐ |

```yaml
# ✅ Prometheus annotations:
metadata:
  annotations:
    prometheus.io/scrape: "true"
    prometheus.io/port: "9090"
    prometheus.io/path: "/metrics"
```

---

### 9️⃣ Graceful Shutdown

| Check | Status |
|-------|--------|
| terminationGracePeriodSeconds set | ☐ |
| Application handles SIGTERM | ☐ |
| PreStop hook (if needed) | ☐ |

```yaml
# ✅ Graceful shutdown:
spec:
  terminationGracePeriodSeconds: 60
  
  containers:
  - name: app
    lifecycle:
      preStop:
        exec:
          command: ["/bin/sh", "-c", "sleep 10"]
```

---

### 🔟 Labels & Annotations

| Check | Status |
|-------|--------|
| app label present | ☐ |
| version label present | ☐ |
| Consistent labeling scheme | ☐ |

```yaml
# ✅ Standard labels:
metadata:
  labels:
    app.kubernetes.io/name: myapp
    app.kubernetes.io/version: "1.0.0"
    app.kubernetes.io/component: backend
    app.kubernetes.io/part-of: myplatform
    app.kubernetes.io/managed-by: kubectl
```

---

## 🎯 Quick Production Validation

```bash
# 1. Validate manifest
kubectl apply -f deployment.yaml --dry-run=server

# 2. Lint for best practices
kube-linter lint deployment.yaml

# 3. Check for deprecated APIs
pluto detect-files -d deployment.yaml

# 4. Review security
kubectl auth can-i --list --as=system:serviceaccount:namespace:sa-name

# 5. After deployment - verify
kubectl get deployment <name> -o wide
kubectl get pods -l app=<name> -o wide
kubectl top pods -l app=<name>
```

---

## ❌ Production Anti-Patterns

```yaml
# DON'T DO THIS:

# 1. No resource limits
resources: {}

# 2. Latest tag
image: nginx:latest

# 3. Running as root
securityContext: {}

# 4. Single replica
replicas: 1

# 5. No probes
# (missing livenessProbe/readinessProbe)

# 6. Secrets in plain text
env:
- name: DB_PASSWORD
  value: "mysecretpassword"  # USE SECRET INSTEAD!
```

