# 🌐 Service Manifest - Complete Anatomy

## Visual Structure with Annotations

```yaml
#═══════════════════════════════════════════════════════════════════
# SERVICE MANIFEST - COMPLETE ANATOMY
#═══════════════════════════════════════════════════════════════════

apiVersion: v1                   # ◄─ API version (v1 for Service)
kind: Service                    # ◄─ Resource type

#───────────────────────────────────────────────────────────────────
# METADATA SECTION
#───────────────────────────────────────────────────────────────────
metadata:
  name: my-service               # ◄─ REQUIRED: Service name (DNS name!)
  namespace: production          # ◄─ Optional: defaults to 'default'
  labels:
    app: my-app

#───────────────────────────────────────────────────────────────────
# SPEC SECTION
#───────────────────────────────────────────────────────────────────
spec:
  type: ClusterIP                # ◄─ Service type (see types below)
  
  #─────────────────────────────────────────────────────────────────
  # SELECTOR - Which Pods does this Service route to?
  # ⚠️  CRITICAL: Must match Pod labels exactly!
  #─────────────────────────────────────────────────────────────────
  selector:
    app: my-app                  # ◄─ Routes to pods with this label
  
  #─────────────────────────────────────────────────────────────────
  # PORTS
  #─────────────────────────────────────────────────────────────────
  ports:
  - name: http                   # ◄─ Port name (optional but recommended)
    port: 80                     # ◄─ Service port (what clients use)
    targetPort: 8080             # ◄─ Container port (where app listens)
    protocol: TCP                # ◄─ TCP or UDP
  - name: https
    port: 443
    targetPort: 8443
```

## 🔄 Traffic Flow Diagram

```
┌──────────────────────────────────────────────────────────────────────────┐
│                         SERVICE TRAFFIC FLOW                              │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                           │
│   CLIENT                                                                  │
│     │                                                                     │
│     │ Connects to: my-service:80                                         │
│     ▼                                                                     │
│   ┌─────────────────────────────┐                                        │
│   │        SERVICE              │                                        │
│   │    "my-service"             │                                        │
│   │                             │                                        │
│   │  ClusterIP: 10.96.45.123   │   ◄── Virtual IP (stable)              │
│   │  port: 80                   │   ◄── Clients connect here            │
│   │  targetPort: 8080           │   ◄── Forwarded to containers         │
│   │                             │                                        │
│   │  selector:                  │                                        │
│   │    app: my-app ────────────┼──────┐                                 │
│   └─────────────────────────────┘      │                                 │
│                │                       │ Label matching                  │
│                │ Load balanced         │                                 │
│      ┌─────────┼─────────┐            │                                 │
│      ▼         ▼         ▼            │                                 │
│   ┌──────┐  ┌──────┐  ┌──────┐       │                                 │
│   │ POD  │  │ POD  │  │ POD  │       │                                 │
│   │:8080 │  │:8080 │  │:8080 │  ◄────┘                                 │
│   │      │  │      │  │      │                                          │
│   │labels│  │labels│  │labels│                                          │
│   │app:  │  │app:  │  │app:  │                                          │
│   │my-app│  │my-app│  │my-app│                                          │
│   └──────┘  └──────┘  └──────┘                                          │
│                                                                           │
└──────────────────────────────────────────────────────────────────────────┘
```

## 📊 Service Types Explained

### 1. ClusterIP (Default - Internal Only)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: internal-service
spec:
  type: ClusterIP               # ◄─ Internal cluster access only
  selector:
    app: backend
  ports:
  - port: 80                    # ◄─ Accessible at internal-service:80
    targetPort: 8080
```

**Use for:** Internal services, databases, backend APIs

```
┌─────────────────────────┐
│     CLUSTER ONLY        │
│                         │
│  Pod ──► ClusterIP ──► Pod
│         10.96.x.x       │
└─────────────────────────┘
```

### 2. NodePort (External via Node IP)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: nodeport-service
spec:
  type: NodePort
  selector:
    app: frontend
  ports:
  - port: 80                    # ◄─ Internal cluster port
    targetPort: 8080            # ◄─ Container port
    nodePort: 30080             # ◄─ External port (30000-32767)
```

**Use for:** Development, testing, direct node access

```
┌─────────────────────────────────────────┐
│  EXTERNAL ──► NODE:30080                │
│                  │                      │
│                  ▼                      │
│            ClusterIP:80                 │
│                  │                      │
│                  ▼                      │
│              Pod:8080                   │
└─────────────────────────────────────────┘
```

### 3. LoadBalancer (Cloud Provider LB)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: loadbalancer-service
spec:
  type: LoadBalancer
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 8080
```

**Use for:** Production, cloud environments

```
┌─────────────────────────────────────────┐
│  INTERNET ──► Cloud LB (external IP)    │
│                    │                    │
│                    ▼                    │
│              ClusterIP:80               │
│                    │                    │
│          ┌────────┴────────┐           │
│          ▼        ▼        ▼           │
│        Pod      Pod      Pod           │
└─────────────────────────────────────────┘
```

### 4. Headless Service (For StatefulSets)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: headless-service
spec:
  clusterIP: None               # ◄─ This makes it headless!
  selector:
    app: database
  ports:
  - port: 5432
```

**Use for:** StatefulSets, DNS discovery without load balancing

```
DNS Returns all Pod IPs directly:
  headless-service → [10.244.1.1, 10.244.2.2, 10.244.3.3]
  
Individual pod DNS:
  pod-0.headless-service.namespace.svc.cluster.local
```

## 📋 Field Reference Table

| Field | Required | Default | Description |
|-------|----------|---------|-------------|
| `apiVersion` | ✅ Yes | - | `v1` |
| `kind` | ✅ Yes | - | `Service` |
| `metadata.name` | ✅ Yes | - | Service name (becomes DNS name) |
| `spec.type` | No | ClusterIP | Service type |
| `spec.selector` | No* | - | Label selector for pods |
| `spec.ports[].port` | ✅ Yes | - | Service port |
| `spec.ports[].targetPort` | No | Same as port | Container port |
| `spec.ports[].nodePort` | No | Auto-assigned | NodePort port (30000-32767) |
| `spec.clusterIP` | No | Auto-assigned | Set to "None" for headless |

*Selector is optional for ExternalName type

## 🎯 Critical Points to Remember

### ✅ MUST DO
1. **Selector MUST match Pod labels** - No match = no endpoints
2. **targetPort MUST match containerPort** - Where your app actually listens
3. **Use named ports** - Easier to manage and reference

### ❌ COMMON MISTAKES
1. Selector doesn't match pod labels (typos!)
2. targetPort doesn't match container port
3. Confusing port vs targetPort vs containerPort
4. Using NodePort in production without LoadBalancer

## 🔧 Quick kubectl Commands

```bash
# Get services
kubectl get svc
kubectl get svc -o wide

# Check endpoints (critical for debugging!)
kubectl get endpoints my-service

# Describe service
kubectl describe svc my-service

# Test DNS resolution
kubectl run test --rm -it --image=busybox -- nslookup my-service

# Test connectivity
kubectl run test --rm -it --image=busybox -- wget -qO- http://my-service:80

# Port forward for local testing
kubectl port-forward svc/my-service 8080:80
```

## 📝 Minimal Working Examples

### ClusterIP
```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-service
spec:
  selector:
    app: my-app         # MUST match pod labels!
  ports:
  - port: 80
    targetPort: 8080
```

### NodePort
```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-nodeport
spec:
  type: NodePort
  selector:
    app: my-app
  ports:
  - port: 80
    targetPort: 8080
    nodePort: 30080     # Optional, auto-assigned if omitted
```

### Headless
```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-headless
spec:
  clusterIP: None       # This makes it headless
  selector:
    app: my-stateful-app
  ports:
  - port: 80
```

