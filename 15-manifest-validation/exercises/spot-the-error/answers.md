# 📝 Spot the Error - Answers

## 01-deployment-errors.yaml

### Error 1: `kind: deployment` (line 14)
- **Problem**: `kind` should be `Deployment` with capital D
- **Fix**: `kind: Deployment`

### Error 2: `name: Web_Application` (line 16)
- **Problem**: Names must be DNS-compatible (lowercase, no underscores)
- **Fix**: `name: web-application`

### Error 3: Selector doesn't match template labels (line 23 vs 27)
- **Problem**: `selector.matchLabels.app: web-application` doesn't match `template.metadata.labels.app: webapp`
- **Fix**: Make them match, e.g., both should be `app: webapp`

### Error 4: `image: nginx:latest` (line 33)
- **Problem**: Using `:latest` tag is bad practice for production
- **Fix**: `image: nginx:1.25.3` (use specific version)

### Error 5: `containerPort: "80"` (line 36)
- **Problem**: Port should be an integer, not a string
- **Fix**: `containerPort: 80`

### Error 6: Limits less than requests (line 42)
- **Problem**: `limits.memory: "128Mi"` is less than `requests.memory: "256Mi"`
- **Fix**: Limits must be >= requests. Change to `limits.memory: "512Mi"`

### Error 7: `path: /healthcheck` and `port: 8080` (line 46-47)
- **Problem**: 
  - Path `/healthcheck` doesn't exist in default nginx
  - Port 8080 doesn't match containerPort 80
- **Fix**: 
  - Use `path: /` (nginx default)
  - Use `port: 80` (matches containerPort)

---

## 02-service-errors.yaml

### Error 1: `kind: service` (line 17)
- **Problem**: `kind` should be `Service` with capital S
- **Fix**: `kind: Service`

### Error 2: `name: Backend_Service` (line 19)
- **Problem**: Names must be DNS-compatible (lowercase, no underscores)
- **Fix**: `name: backend-service`

### Error 3: Selector doesn't match Pod labels (line 23)
- **Problem**: `selector.app: backend` doesn't match Pod's `labels.app: backend-api`
- **Fix**: `selector.app: backend-api`

### Error 4: `targetPort: 80` (line 27)
- **Problem**: Pod container listens on port 8080, not 80
- **Fix**: `targetPort: 8080`

### Error 5: `nodePort: 8080` (line 28)
- **Problem**: NodePort must be in range 30000-32767
- **Fix**: `nodePort: 30080`

---

## Corrected Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-application
  labels:
    app: webapp
spec:
  replicas: 3
  selector:
    matchLabels:
      app: webapp
  template:
    metadata:
      labels:
        app: webapp
    spec:
      containers:
      - name: nginx
        image: nginx:1.25.3
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "256Mi"
            cpu: "500m"
          limits:
            memory: "512Mi"
            cpu: "1000m"
        livenessProbe:
          httpGet:
            path: /
            port: 80
          initialDelaySeconds: 5
```

## Corrected Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: backend-service
spec:
  type: NodePort
  selector:
    app: backend-api
  ports:
  - port: 80
    targetPort: 8080
    nodePort: 30080
```

