# 🌐 Service Troubleshooting

This section covers common Service and networking issues in Kubernetes.

## 📋 Scenarios

| # | Scenario | Issue | Difficulty |
|---|----------|-------|------------|
| 01 | No Endpoints | Service can't find pods | ⭐ Easy |
| 02 | Selector Mismatch | Service not routing traffic | ⭐ Easy |
| 03 | Wrong Port | Port configuration issues | ⭐⭐ Medium |
| 04 | Service Types | Understanding ClusterIP vs NodePort | ⭐⭐ Medium |

## 🔍 Service Architecture

```
                    ┌─────────────────────────────────────┐
                    │           SERVICE                    │
                    │  (Virtual IP + Load Balancing)       │
                    │                                      │
                    │  selector:                           │
                    │    app: myapp  ──────────────────────┼──┐
                    │                                      │  │
                    │  port: 80                            │  │ Label
                    │  targetPort: 8080                    │  │ Matching
                    └─────────────────────────────────────┘  │
                              │                              │
                              ▼                              │
                    ┌─────────────────────────────────────┐  │
                    │         ENDPOINTS                    │  │
                    │  (List of Pod IPs + Ports)          │  │
                    └─────────────────────────────────────┘  │
                              │                              │
            ┌─────────────────┼─────────────────┐           │
            ▼                 ▼                 ▼           │
       ┌────────┐        ┌────────┐        ┌────────┐      │
       │  POD   │        │  POD   │        │  POD   │      │
       │labels: │        │labels: │        │labels: │      │
       │app:myapp│◄──────│app:myapp│◄──────│app:myapp│◄────┘
       │:8080   │        │:8080   │        │:8080   │
       └────────┘        └────────┘        └────────┘
```

## 🛠️ Key Commands

```bash
# Service status
kubectl get svc
kubectl describe svc <name>

# Endpoints (critical for debugging!)
kubectl get endpoints
kubectl get ep <service-name>

# Test connectivity
kubectl run test --rm -it --image=busybox -- /bin/sh
# Inside pod:
wget -qO- http://service-name
nslookup service-name

# Port forwarding for testing
kubectl port-forward svc/<name> 8080:80
```

## 🎯 Troubleshooting Flowchart

```
Service Not Working
        │
        ▼
┌───────────────────────┐
│ kubectl get endpoints │
│ <service-name>        │
└───────────────────────┘
        │
   Endpoints exist?
        │
   ┌────┴────┐
   │         │
   ▼         ▼
  Yes        No
   │         │
   │         ▼
   │    Check:
   │    1. Service selector
   │    2. Pod labels  
   │    3. Pod is Running?
   │
   ▼
Check ports:
1. Service port
2. targetPort
3. Container port
4. App listening port
```

## ⚡ Service Types Quick Reference

| Type | Access | Use Case |
|------|--------|----------|
| ClusterIP | Internal only | Default, internal communication |
| NodePort | Node IP + Port | Development, testing |
| LoadBalancer | External LB | Production, cloud providers |
| ExternalName | DNS CNAME | Alias to external services |

