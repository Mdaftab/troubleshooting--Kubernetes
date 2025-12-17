# 🚀 Deployment Manifest - Complete Anatomy

## Visual Structure with Annotations

```yaml
#═══════════════════════════════════════════════════════════════════
# DEPLOYMENT MANIFEST - COMPLETE ANATOMY
#═══════════════════════════════════════════════════════════════════

apiVersion: apps/v1              # ◄─ API version (apps/v1 for Deployment)
kind: Deployment                 # ◄─ Resource type

#───────────────────────────────────────────────────────────────────
# METADATA SECTION - Who is this resource?
#───────────────────────────────────────────────────────────────────
metadata:
  name: my-app                   # ◄─ REQUIRED: Unique name (DNS-compatible)
  namespace: production          # ◄─ Optional: defaults to 'default'
  labels:                        # ◄─ Optional: for organizing/selecting
    app: my-app
    version: v1.0.0
    environment: production
  annotations:                   # ◄─ Optional: non-identifying metadata
    description: "Production deployment"
    owner: "platform-team"

#───────────────────────────────────────────────────────────────────
# SPEC SECTION - What should this Deployment do?
#───────────────────────────────────────────────────────────────────
spec:
  replicas: 3                    # ◄─ Number of pod replicas

  #─────────────────────────────────────────────────────────────────
  # SELECTOR - How does Deployment find its Pods?
  # ⚠️  CRITICAL: Must match template.metadata.labels
  #─────────────────────────────────────────────────────────────────
  selector:
    matchLabels:
      app: my-app                # ◄─ MUST match template labels below!

  #─────────────────────────────────────────────────────────────────
  # STRATEGY - How to update Pods?
  #─────────────────────────────────────────────────────────────────
  strategy:
    type: RollingUpdate          # ◄─ Options: RollingUpdate | Recreate
    rollingUpdate:
      maxSurge: 25%              # ◄─ Max pods above desired during update
      maxUnavailable: 25%        # ◄─ Max pods unavailable during update

  #─────────────────────────────────────────────────────────────────
  # REVISION HISTORY
  #─────────────────────────────────────────────────────────────────
  revisionHistoryLimit: 10       # ◄─ Number of old ReplicaSets to retain

  #─────────────────────────────────────────────────────────────────
  # POD TEMPLATE - What Pods should look like?
  #─────────────────────────────────────────────────────────────────
  template:
    metadata:
      labels:
        app: my-app              # ◄─ MUST match selector.matchLabels!
        version: v1.0.0
    
    #───────────────────────────────────────────────────────────────
    # POD SPEC - Container definitions
    #───────────────────────────────────────────────────────────────
    spec:
      #─────────────────────────────────────────────────────────────
      # CONTAINERS (main application)
      #─────────────────────────────────────────────────────────────
      containers:
      - name: app                # ◄─ Container name
        image: nginx:1.25.3      # ◄─ Image with specific tag (NOT :latest)
        
        # PORTS
        ports:
        - name: http
          containerPort: 80      # ◄─ Port the container listens on
          protocol: TCP
        
        # ENVIRONMENT VARIABLES
        env:
        - name: APP_ENV
          value: "production"
        - name: DB_HOST
          valueFrom:
            configMapKeyRef:
              name: app-config
              key: database_host
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: app-secrets
              key: db_password
        
        # RESOURCES - Always set in production!
        resources:
          requests:              # ◄─ Minimum guaranteed resources
            memory: "128Mi"
            cpu: "100m"          # ◄─ 100 millicores = 0.1 CPU
          limits:                # ◄─ Maximum allowed resources
            memory: "256Mi"
            cpu: "500m"
        
        # PROBES - Health checks
        livenessProbe:           # ◄─ Is the container alive?
          httpGet:
            path: /healthz
            port: 80
          initialDelaySeconds: 15
          periodSeconds: 20
          timeoutSeconds: 5
          failureThreshold: 3
        
        readinessProbe:          # ◄─ Is the container ready for traffic?
          httpGet:
            path: /ready
            port: 80
          initialDelaySeconds: 5
          periodSeconds: 10
          timeoutSeconds: 3
          failureThreshold: 3
        
        # VOLUME MOUNTS
        volumeMounts:
        - name: config-volume
          mountPath: /etc/config
          readOnly: true
        - name: data-volume
          mountPath: /data
      
      #─────────────────────────────────────────────────────────────
      # VOLUMES
      #─────────────────────────────────────────────────────────────
      volumes:
      - name: config-volume
        configMap:
          name: app-config
      - name: data-volume
        persistentVolumeClaim:
          claimName: app-data-pvc
      
      #─────────────────────────────────────────────────────────────
      # SCHEDULING
      #─────────────────────────────────────────────────────────────
      nodeSelector:
        disk: ssd
      
      tolerations:
      - key: "dedicated"
        operator: "Equal"
        value: "app"
        effect: "NoSchedule"
      
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            podAffinityTerm:
              labelSelector:
                matchLabels:
                  app: my-app
              topologyKey: kubernetes.io/hostname
```

## 📋 Field Reference Table

| Field | Required | Default | Description |
|-------|----------|---------|-------------|
| `apiVersion` | ✅ Yes | - | `apps/v1` for Deployment |
| `kind` | ✅ Yes | - | `Deployment` |
| `metadata.name` | ✅ Yes | - | Unique identifier |
| `metadata.namespace` | No | `default` | Namespace for the deployment |
| `spec.replicas` | No | 1 | Number of pod replicas |
| `spec.selector` | ✅ Yes | - | Must match template labels |
| `spec.strategy.type` | No | RollingUpdate | RollingUpdate or Recreate |
| `spec.template` | ✅ Yes | - | Pod template |
| `containers[].image` | ✅ Yes | - | Container image with tag |
| `containers[].resources` | No | None | CPU/memory limits (highly recommended) |
| `containers[].ports` | No | None | Exposed ports |
| `containers[].livenessProbe` | No | None | Health check (recommended) |
| `containers[].readinessProbe` | No | None | Ready check (recommended) |

## 🎯 Critical Points to Remember

### ✅ MUST DO
1. **Selector MUST match template labels** - Deployment won't work otherwise
2. **Use specific image tags** - Never use `:latest` in production
3. **Set resource requests and limits** - Prevents resource starvation
4. **Configure probes** - Enables self-healing

### ❌ COMMON MISTAKES
1. Selector labels don't match template labels
2. Using `:latest` image tag
3. No resource limits (causes OOM or CPU starvation)
4. Wrong port numbers
5. Probe path doesn't exist

## 🔧 Quick kubectl Commands

```bash
# Create/Update deployment
kubectl apply -f deployment.yaml

# Check rollout status
kubectl rollout status deployment/my-app

# View deployment details
kubectl describe deployment my-app

# Scale deployment
kubectl scale deployment my-app --replicas=5

# Update image
kubectl set image deployment/my-app app=nginx:1.26.0

# Rollback
kubectl rollout undo deployment/my-app

# View history
kubectl rollout history deployment/my-app

# Pause/Resume rollout
kubectl rollout pause deployment/my-app
kubectl rollout resume deployment/my-app
```

## 📝 Minimal Working Example

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: minimal-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: minimal-app
  template:
    metadata:
      labels:
        app: minimal-app        # MUST match selector!
    spec:
      containers:
      - name: app
        image: nginx:1.25.3     # Specific version!
        ports:
        - containerPort: 80
```

