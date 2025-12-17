# 🔴 Common Kubernetes Errors Quick Reference

Quick diagnosis and fix guide for common K8s errors.

---

## Pod Status Errors

### ImagePullBackOff / ErrImagePull

**Symptoms:**
```
NAME      READY   STATUS             RESTARTS   AGE
my-pod    0/1     ImagePullBackOff   0          2m
```

**Causes:**
- Image name typo
- Tag doesn't exist
- Private registry without imagePullSecret
- Network issues

**Debug:**
```bash
kubectl describe pod <name> | grep -A 20 Events
```

**Fixes:**
```bash
# Check image name
docker pull <image>

# Add imagePullSecret for private registries
kubectl create secret docker-registry my-secret \
  --docker-server=<registry> \
  --docker-username=<user> \
  --docker-password=<password>
```

---

### CrashLoopBackOff

**Symptoms:**
```
NAME      READY   STATUS             RESTARTS   AGE
my-pod    0/1     CrashLoopBackOff   5          5m
```

**Causes:**
- Application error on startup
- Wrong command/args
- Missing config/secrets
- Insufficient resources
- Permission issues

**Debug:**
```bash
kubectl logs <pod-name>
kubectl logs <pod-name> --previous    # Previous crash
kubectl describe pod <pod-name>       # Exit code
```

**Common Exit Codes:**
| Code | Meaning |
|------|---------|
| 0 | Success (but exited) |
| 1 | General error |
| 137 | OOMKilled (128+9) |
| 139 | Segfault (128+11) |
| 143 | Graceful termination (128+15) |

---

### Pending

**Symptoms:**
```
NAME      READY   STATUS    RESTARTS   AGE
my-pod    0/1     Pending   0          5m
```

**Causes:**
- Insufficient CPU/memory on nodes
- No matching nodeSelector/affinity
- Taints without tolerations
- PVC not bound
- ResourceQuota exceeded

**Debug:**
```bash
kubectl describe pod <name> | grep -A 10 Events
kubectl describe nodes | grep -A 5 "Allocated resources"
kubectl get pvc                       # Check PVC if using storage
```

**Fixes:**
```bash
# Check node capacity
kubectl describe nodes | grep -A 10 "Capacity:"

# Reduce resource requests
# Or add more nodes
```

---

### OOMKilled

**Symptoms:**
```bash
kubectl describe pod <name>
# Last State: Terminated
#   Reason: OOMKilled
#   Exit Code: 137
```

**Causes:**
- Container exceeded memory limit
- Memory leak in application
- Limit set too low

**Debug:**
```bash
kubectl top pod <name>                # Current usage
kubectl describe pod <name>           # Check limits
```

**Fix:**
```yaml
resources:
  limits:
    memory: "512Mi"    # Increase limit
```

---

### CreateContainerConfigError

**Symptoms:**
```
NAME      READY   STATUS                       AGE
my-pod    0/1     CreateContainerConfigError   1m
```

**Causes:**
- Missing ConfigMap
- Missing Secret
- Wrong key reference

**Debug:**
```bash
kubectl describe pod <name> | grep -A 20 Events
kubectl get configmap <name>
kubectl get secret <name>
```

---

## Service Errors

### No Endpoints

**Symptoms:**
```bash
kubectl get endpoints my-service
# NAME         ENDPOINTS   AGE
# my-service   <none>      5m
```

**Causes:**
- Selector doesn't match pod labels
- No pods running
- Pods not ready (readinessProbe failing)

**Debug:**
```bash
kubectl describe svc my-service | grep Selector
kubectl get pods --show-labels
kubectl get pods -l <selector>
```

**Fix:**
- Match selector to pod labels exactly (case-sensitive!)

---

### Connection Refused

**Causes:**
- Wrong targetPort
- App not listening on expected port
- Pod not ready

**Debug:**
```bash
kubectl get endpoints <service>
kubectl exec <pod> -- netstat -tlnp
kubectl exec <pod> -- curl localhost:<port>
```

---

## Deployment Errors

### Stuck Rollout

**Symptoms:**
```bash
kubectl rollout status deployment/my-app
# Waiting for deployment "my-app" rollout to finish...
# (stuck)
```

**Causes:**
- New pods can't start (image issue, resources, etc.)
- Probes failing
- maxUnavailable=0 with failing new pods

**Debug:**
```bash
kubectl get rs                        # Check ReplicaSets
kubectl get pods                      # Check new pods
kubectl describe deployment my-app
```

**Fix:**
```bash
# Rollback
kubectl rollout undo deployment/my-app

# Or fix the issue and let it continue
kubectl set image deployment/my-app <container>=<fixed-image>
```

---

## RBAC Errors

### Forbidden

**Symptoms:**
```
Error from server (Forbidden): pods is forbidden: User "system:serviceaccount:default:my-sa" 
cannot list resource "pods" in API group "" in the namespace "default"
```

**Debug:**
```bash
kubectl auth can-i list pods --as=system:serviceaccount:default:my-sa
kubectl auth can-i --list --as=system:serviceaccount:default:my-sa
kubectl get rolebinding,clusterrolebinding -A | grep my-sa
```

**Fix:**
Create Role and RoleBinding with required permissions.

---

## Storage Errors

### PVC Pending

**Symptoms:**
```
NAME     STATUS    VOLUME   CAPACITY   ACCESS MODES   AGE
my-pvc   Pending                                      5m
```

**Causes:**
- No matching PV
- StorageClass doesn't exist
- Access modes don't match
- Capacity insufficient

**Debug:**
```bash
kubectl describe pvc my-pvc
kubectl get pv
kubectl get storageclass
```

---

### MountVolume.SetUp Failed

**Causes:**
- PVC not bound
- Volume doesn't exist
- Permission issues
- Network storage unreachable

**Debug:**
```bash
kubectl describe pod <name> | grep -A 20 Events
kubectl get pvc
kubectl describe pv <pv-name>
```

---

## DNS Errors

### Name Resolution Failed

**Debug:**
```bash
# Check CoreDNS
kubectl get pods -n kube-system -l k8s-app=kube-dns
kubectl logs -n kube-system -l k8s-app=kube-dns

# Test from pod
kubectl run test --rm -it --image=busybox -- nslookup kubernetes
kubectl run test --rm -it --image=busybox -- cat /etc/resolv.conf
```

---

## 🚑 Emergency Commands

```bash
# Force delete stuck pod
kubectl delete pod <name> --force --grace-period=0

# Restart all pods in deployment
kubectl rollout restart deployment/<name>

# Get all failing pods
kubectl get pods -A | grep -v Running | grep -v Completed

# Recent events (cluster-wide)
kubectl get events -A --sort-by='.lastTimestamp' | tail -30

# Emergency scale down
kubectl scale deployment <name> --replicas=0

# Remove stuck finalizer
kubectl patch pod <name> -p '{"metadata":{"finalizers":[]}}' --type=merge
```

