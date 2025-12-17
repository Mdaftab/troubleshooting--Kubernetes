# 🔍 Kubernetes Troubleshooting Flowcharts

Visual decision trees for common problems.

---

## 1. Pod Not Running

```
┌─────────────────────────────────────────────────────────────────────┐
│                    POD NOT RUNNING                                   │
│                                                                      │
│                    kubectl get pods                                  │
│                          │                                           │
│                    What's the STATUS?                               │
│                          │                                           │
│    ┌─────────┬──────────┼──────────┬─────────┬──────────┐          │
│    │         │          │          │         │          │          │
│    ▼         ▼          ▼          ▼         ▼          ▼          │
│ Pending  ImagePull   CrashLoop  Running  Container   Error        │
│          BackOff     BackOff    but bad  Creating               │
│    │         │          │          │         │          │          │
│    ▼         ▼          ▼          ▼         ▼          ▼          │
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ PENDING                                                          ││
│ │ kubectl describe pod <name>                                      ││
│ │                                                                   ││
│ │ Check Events for:                                                ││
│ │ • "Insufficient cpu/memory" → Reduce requests or add nodes      ││
│ │ • "No matching node" → Check nodeSelector, taints, affinity     ││
│ │ • "PVC not bound" → Check PV/PVC/StorageClass                   ││
│ │ • "ResourceQuota exceeded" → Check quotas                       ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ IMAGEPULLBACKOFF                                                 ││
│ │ kubectl describe pod <name>                                      ││
│ │                                                                   ││
│ │ Check Events for:                                                ││
│ │ • "manifest unknown" → Wrong image name or tag                  ││
│ │ • "unauthorized" → Need imagePullSecret                         ││
│ │ • "timeout" → Network issue to registry                         ││
│ │                                                                   ││
│ │ Fix: Verify image exists: docker pull <image>                   ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ CRASHLOOPBACKOFF                                                 ││
│ │ kubectl logs <pod> [--previous]                                  ││
│ │                                                                   ││
│ │ Check for:                                                       ││
│ │ • Application errors → Fix app code                             ││
│ │ • Exit code 137 → OOMKilled, increase memory limit              ││
│ │ • Exit code 1 → App error, check config                         ││
│ │ • Missing env vars → Check ConfigMap/Secret                     ││
│ │ • Wrong command → Check command/args                            ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ CONTAINERCREATING (stuck)                                        ││
│ │ kubectl describe pod <name>                                      ││
│ │                                                                   ││
│ │ Check Events for:                                                ││
│ │ • "configmap not found" → Create ConfigMap                      ││
│ │ • "secret not found" → Create Secret                            ││
│ │ • "MountVolume failed" → Check PVC/PV                           ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 2. Service Not Working

```
┌─────────────────────────────────────────────────────────────────────┐
│                    SERVICE NOT WORKING                               │
│                                                                      │
│              kubectl get endpoints <service-name>                    │
│                          │                                           │
│                    Has endpoints?                                    │
│                          │                                           │
│              ┌───────────┴───────────┐                              │
│              │                       │                               │
│              ▼                       ▼                               │
│           NO                       YES                               │
│              │                       │                               │
│              ▼                       ▼                               │
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ NO ENDPOINTS                                                     ││
│ │                                                                   ││
│ │ 1. Check service selector:                                       ││
│ │    kubectl describe svc <name> | grep Selector                   ││
│ │                                                                   ││
│ │ 2. Check pod labels:                                             ││
│ │    kubectl get pods --show-labels                                ││
│ │                                                                   ││
│ │ 3. Do they match?                                                ││
│ │    kubectl get pods -l <selector>                                ││
│ │                                                                   ││
│ │ 4. Are pods Running and Ready?                                   ││
│ │    kubectl get pods                                              ││
│ │                                                                   ││
│ │ Common fixes:                                                    ││
│ │ • Fix selector/label mismatch (case-sensitive!)                 ││
│ │ • Fix readinessProbe (pods not ready)                           ││
│ │ • Ensure pods are running                                        ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ HAS ENDPOINTS but still not working                              ││
│ │                                                                   ││
│ │ 1. Check port configuration:                                     ││
│ │    kubectl describe svc <name> | grep -A5 Port                   ││
│ │                                                                   ││
│ │ 2. Check container port:                                         ││
│ │    kubectl describe pod <name> | grep -A5 Port                   ││
│ │                                                                   ││
│ │ 3. Does targetPort match containerPort?                         ││
│ │                                                                   ││
│ │ 4. Test directly:                                                ││
│ │    kubectl exec <pod> -- curl localhost:<containerPort>          ││
│ │                                                                   ││
│ │ Common fixes:                                                    ││
│ │ • Fix targetPort to match containerPort                         ││
│ │ • Fix app to listen on expected port                            ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 3. Deployment Not Updating

```
┌─────────────────────────────────────────────────────────────────────┐
│                DEPLOYMENT NOT UPDATING                               │
│                                                                      │
│              kubectl rollout status deployment/<name>                │
│                          │                                           │
│                    What's happening?                                 │
│                          │                                           │
│         ┌────────────────┼────────────────┐                         │
│         │                │                │                         │
│         ▼                ▼                ▼                         │
│      Stuck          No change        Completed                      │
│      rollout        detected         (but wrong)                    │
│         │                │                │                         │
│         ▼                ▼                ▼                         │
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ STUCK ROLLOUT                                                    ││
│ │                                                                   ││
│ │ 1. Check ReplicaSets:                                            ││
│ │    kubectl get rs                                                ││
│ │    → Two RS? New one not scaling up?                            ││
│ │                                                                   ││
│ │ 2. Check new pods:                                               ││
│ │    kubectl get pods                                              ││
│ │    → New pods failing? (ImagePull, CrashLoop)                   ││
│ │                                                                   ││
│ │ 3. Check deployment strategy:                                    ││
│ │    kubectl describe deployment <name>                            ││
│ │    → maxUnavailable=0 + failing pods = stuck                    ││
│ │                                                                   ││
│ │ Fixes:                                                           ││
│ │ • Fix the new pod issue first                                   ││
│ │ • Or rollback: kubectl rollout undo deployment/<name>           ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
│ ┌──────────────────────────────────────────────────────────────────┐│
│ │ NO CHANGE DETECTED                                               ││
│ │                                                                   ││
│ │ Did you actually change the spec.template?                       ││
│ │ Only template changes trigger rollout.                           ││
│ │                                                                   ││
│ │ Force restart:                                                   ││
│ │ kubectl rollout restart deployment/<name>                        ││
│ └──────────────────────────────────────────────────────────────────┘│
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 4. Quick Reference Decision Tree

```
Problem Detected
      │
      ├─► Pod issue?
      │       │
      │       └─► kubectl get pods
      │           kubectl describe pod <name>
      │           kubectl logs <name> [--previous]
      │
      ├─► Service issue?
      │       │
      │       └─► kubectl get endpoints <svc>
      │           kubectl describe svc <name>
      │           Test: kubectl run test --rm -it --image=busybox -- wget http://<svc>
      │
      ├─► Deployment issue?
      │       │
      │       └─► kubectl rollout status deployment/<name>
      │           kubectl get rs
      │           kubectl describe deployment <name>
      │
      ├─► Storage issue?
      │       │
      │       └─► kubectl get pv,pvc
      │           kubectl describe pvc <name>
      │
      ├─► Permission issue?
      │       │
      │       └─► kubectl auth can-i <verb> <resource> --as=<user>
      │           kubectl get roles,rolebindings
      │
      └─► DNS issue?
              │
              └─► kubectl get pods -n kube-system -l k8s-app=kube-dns
                  kubectl run test --rm -it --image=busybox -- nslookup <svc>
```

