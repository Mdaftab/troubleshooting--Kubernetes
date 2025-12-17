# 🚀 Deployment Troubleshooting

This section covers common Deployment and ReplicaSet issues in Kubernetes.

## 📋 Scenarios

| # | Scenario | Issue | Difficulty |
|---|----------|-------|------------|
| 01 | Failed Rollout | Deployment stuck in rollout | ⭐⭐ Medium |
| 02 | Selector Mismatch | Deployment can't find pods | ⭐ Easy |
| 03 | Stuck Deployment | Pods not updating | ⭐⭐ Medium |
| 04 | Rollback Scenario | Practice rollback | ⭐⭐ Medium |

## 🔍 Deployment States

```
Deployment Created
        │
        ▼
   ┌─────────────────────────────────────────┐
   │         ReplicaSet Created              │
   │    (manages desired # of pods)          │
   └─────────────────────────────────────────┘
        │
        ▼
   Pods Created
        │
   ┌────┴────────────────────────────────────┐
   │                                          │
   ▼                                          ▼
Rolling Update                            Recreate
(new RS scales up,                    (old RS scales to 0,
 old RS scales down)                   new RS scales up)
```

## 🛠️ Key Commands

```bash
# Deployment status
kubectl get deployments
kubectl describe deployment <name>
kubectl rollout status deployment/<name>

# Rollout history & management
kubectl rollout history deployment/<name>
kubectl rollout undo deployment/<name>
kubectl rollout undo deployment/<name> --to-revision=2
kubectl rollout pause deployment/<name>
kubectl rollout resume deployment/<name>

# ReplicaSets
kubectl get rs
kubectl describe rs <name>

# Scaling
kubectl scale deployment <name> --replicas=5

# Update image
kubectl set image deployment/<name> <container>=<image>
```

## 🎯 Troubleshooting Flowchart

```
Deployment Issue
        │
        ▼
┌───────────────────────────┐
│ kubectl rollout status    │
│ deployment/<name>         │
└───────────────────────────┘
        │
   What's the result?
        │
   ┌────┴────┬──────────────┬────────────────┐
   │         │              │                │
   ▼         ▼              ▼                ▼
Stuck     No Pods       Pods Failing     Success!
Rollout   Created        to Start           │
   │         │              │                │
   ▼         ▼              ▼                │
Check:    Check:        Go to Pod        Done ✓
-Strategy -Selectors    Troubleshooting
-Resources-Labels
-Probes   -RS
```

