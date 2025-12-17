# 🔴 Pod Troubleshooting

This section covers common pod-level issues you'll encounter in Kubernetes.

## 📋 Scenarios

| # | Scenario | Error/Status | Difficulty |
|---|----------|--------------|------------|
| 01 | ImagePullBackOff | `ImagePullBackOff`, `ErrImagePull` | ⭐ Easy |
| 02 | CrashLoopBackOff | `CrashLoopBackOff` | ⭐⭐ Medium |
| 03 | Pending Pods | `Pending` | ⭐⭐ Medium |
| 04 | Init Container Failures | `Init:Error`, `Init:CrashLoopBackOff` | ⭐⭐ Medium |
| 05 | OOMKilled | `OOMKilled` | ⭐⭐ Medium |
| 06 | Liveness/Readiness Probe Failures | `Unhealthy`, restarts | ⭐⭐⭐ Hard |

## 🔍 Common Pod States

```
┌─────────────────────────────────────────────────────────────────┐
│                      POD LIFECYCLE                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Pending ──► Running ──► Succeeded                              │
│     │           │                                                │
│     │           ▼                                                │
│     │       Failed                                               │
│     │                                                            │
│     ▼                                                            │
│  (Stuck Pending = Scheduling Issues)                            │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## 🛠️ Key Troubleshooting Commands

```bash
# Check pod status
kubectl get pods -o wide

# Get detailed info and events
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
kubectl logs <pod-name> --previous    # Previous container logs
kubectl logs <pod-name> -c <container> # Specific container

# Check events
kubectl get events --sort-by='.lastTimestamp'

# Execute into pod
kubectl exec -it <pod-name> -- /bin/sh
```

## 🎯 Troubleshooting Flowchart

```
Pod Issue Detected
        │
        ▼
┌───────────────────┐
│ kubectl get pods  │
└───────────────────┘
        │
        ▼
   What's the Status?
        │
   ┌────┴────┬────────────┬──────────────┬───────────────┐
   │         │            │              │               │
   ▼         ▼            ▼              ▼               ▼
Pending  ImagePull   CrashLoop      Running         Completed
   │      BackOff     BackOff      (but issues)         │
   │         │            │              │               │
   ▼         ▼            ▼              ▼               ▼
Check:    Check:      Check:        Check:          Check:
-Resources -Image name -App logs    -Probes         -Exit code
-Node      -Registry   -Start cmd   -Resources      -Logs
-Selector  -Secrets    -Resources   -Network
-Taints    -Network    -Permissions
```

## 📁 Folder Structure

```
01-pod-troubleshooting/
├── README.md (this file)
├── scenarios/
│   ├── 01-imagepullbackoff/
│   │   ├── README.md
│   │   ├── broken.yaml
│   │   └── solution.yaml
│   ├── 02-crashloopbackoff/
│   ├── 03-pending-pods/
│   ├── 04-init-container-fail/
│   ├── 05-oom-killed/
│   └── 06-liveness-readiness/
└── solutions/
```

## 🚀 How to Practice

1. Navigate to a scenario folder
2. Read the README.md for context
3. Apply the broken manifest: `kubectl apply -f broken.yaml`
4. Use troubleshooting commands to identify the issue
5. Fix the manifest or cluster configuration
6. Verify the fix worked
7. Compare with solution.yaml
8. Clean up: `kubectl delete -f broken.yaml`

