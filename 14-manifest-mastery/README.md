# 📚 Manifest Mastery

Learn Kubernetes manifest structures inside-out. This section provides complete anatomy guides and templates for every common resource type.

## 🎯 Purpose

- **Learn** the structure of Kubernetes manifests
- **Remember** key fields and their purposes
- **Reference** complete examples while writing manifests
- **Avoid** common mistakes before they happen

## 📁 Contents

```
14-manifest-mastery/
├── README.md (this file)
├── pod/
│   ├── ANATOMY.md              # Complete Pod anatomy
│   ├── basic-pod.yaml
│   ├── multi-container-pod.yaml
│   ├── pod-with-probes.yaml
│   └── pod-with-resources.yaml
├── deployment/
│   ├── ANATOMY.md              # Complete Deployment anatomy
│   ├── basic-deployment.yaml
│   ├── deployment-with-strategy.yaml
│   └── deployment-complete.yaml
├── service/
│   ├── ANATOMY.md              # Complete Service anatomy
│   ├── clusterip-service.yaml
│   ├── nodeport-service.yaml
│   └── loadbalancer-service.yaml
├── ingress/
│   ├── ANATOMY.md
│   └── basic-ingress.yaml
├── configmap-secret/
│   ├── configmap.yaml
│   └── secret.yaml
└── storage/
    ├── pv.yaml
    └── pvc.yaml
```

## 🚀 How to Use

1. **Learning Mode**: Read the ANATOMY.md files to understand each field
2. **Reference Mode**: Copy templates and modify for your needs
3. **Practice Mode**: Try writing manifests from memory, then compare

## 💡 Pro Tips

- Always use `kubectl apply -f <file> --dry-run=client` to validate before applying
- Use `kubectl explain <resource>.<field>` to get field documentation
- Bookmark the ANATOMY files for quick reference

## 📋 Quick Reference: Common Resources

| Resource | apiVersion | Kind |
|----------|------------|------|
| Pod | v1 | Pod |
| Deployment | apps/v1 | Deployment |
| Service | v1 | Service |
| ConfigMap | v1 | ConfigMap |
| Secret | v1 | Secret |
| PersistentVolumeClaim | v1 | PersistentVolumeClaim |
| Ingress | networking.k8s.io/v1 | Ingress |
| Role | rbac.authorization.k8s.io/v1 | Role |
| ClusterRole | rbac.authorization.k8s.io/v1 | ClusterRole |

