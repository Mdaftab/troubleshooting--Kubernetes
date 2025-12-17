# 🔗 Networking Troubleshooting

This section covers DNS, Network Policies, and pod-to-pod communication issues.

## 📋 Scenarios

| # | Scenario | Issue | Difficulty |
|---|----------|-------|------------|
| 01 | DNS Resolution | Pods can't resolve service names | ⭐⭐ Medium |
| 02 | Network Policies | Traffic blocked by policies | ⭐⭐⭐ Hard |
| 03 | Pod-to-Pod Communication | Pods can't communicate | ⭐⭐ Medium |

## 🔍 Kubernetes Networking Model

```
┌─────────────────────────────────────────────────────────────────┐
│                      CLUSTER NETWORKING                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Every Pod gets its own IP address                              │
│  All pods can communicate with all other pods (by default)      │
│  All nodes can communicate with all pods (by default)           │
│                                                                  │
│  ┌─────────────┐         ┌─────────────┐                        │
│  │   Pod A     │◄───────►│   Pod B     │                        │
│  │ 10.244.1.5  │         │ 10.244.2.3  │                        │
│  └─────────────┘         └─────────────┘                        │
│         │                       │                                │
│         ▼                       ▼                                │
│  ┌─────────────────────────────────────────┐                    │
│  │            CoreDNS                       │                    │
│  │   (Service discovery via DNS)           │                    │
│  │                                          │                    │
│  │   my-svc.my-namespace.svc.cluster.local │                    │
│  └─────────────────────────────────────────┘                    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## 🛠️ Key Commands

```bash
# DNS debugging
kubectl run dns-test --rm -it --image=busybox -- nslookup kubernetes
kubectl run dns-test --rm -it --image=busybox -- nslookup <service-name>
kubectl run dns-test --rm -it --image=busybox -- cat /etc/resolv.conf

# Check CoreDNS
kubectl get pods -n kube-system -l k8s-app=kube-dns
kubectl logs -n kube-system -l k8s-app=kube-dns

# Network connectivity testing
kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash
# Inside: ping, curl, dig, nslookup, traceroute, etc.

# Network policies
kubectl get networkpolicies
kubectl describe networkpolicy <name>
```

## 🎯 DNS Resolution

```
Full DNS name format:
<service-name>.<namespace>.svc.cluster.local

Examples:
- kubernetes.default.svc.cluster.local
- my-service.production.svc.cluster.local

Short names (within same namespace):
- my-service
- my-service.production
```

## 🔒 Network Policies

```yaml
# Default: All traffic allowed
# With NetworkPolicy: Default deny, explicit allow

# Example: Allow only from specific pods
spec:
  podSelector:
    matchLabels:
      app: backend        # Apply to pods with this label
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: frontend   # Only allow from frontend pods
```

