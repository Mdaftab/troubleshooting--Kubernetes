# 🔧 Kubernetes Troubleshooting Commands Cheatsheet

Quick reference for debugging Kubernetes issues.

---

## 🎯 The Big 4 (Always Start Here)

```bash
# 1. What's running?
kubectl get pods -o wide

# 2. What's happening?
kubectl describe pod <pod-name>

# 3. What's the app saying?
kubectl logs <pod-name>

# 4. What can I run inside?
kubectl exec -it <pod-name> -- /bin/sh
```

---

## 📊 Cluster Overview

```bash
# Cluster info
kubectl cluster-info
kubectl get nodes -o wide
kubectl top nodes                    # Requires metrics-server

# All resources in namespace
kubectl get all
kubectl get all -n <namespace>
kubectl get all -A                   # All namespaces

# Events (goldmine for troubleshooting!)
kubectl get events --sort-by='.lastTimestamp'
kubectl get events -A --sort-by='.lastTimestamp' | tail -20
kubectl get events --field-selector type=Warning
```

---

## 🔴 Pod Troubleshooting

### Check Status
```bash
kubectl get pods
kubectl get pods -o wide                    # More columns
kubectl get pods -w                         # Watch for changes
kubectl get pods --show-labels
```

### Investigate Pod
```bash
kubectl describe pod <pod-name>
kubectl get pod <pod-name> -o yaml

# Check specific fields
kubectl get pod <pod-name> -o jsonpath='{.status.phase}'
kubectl get pod <pod-name> -o jsonpath='{.status.containerStatuses[*].ready}'
```

### Logs
```bash
kubectl logs <pod-name>
kubectl logs <pod-name> -f                  # Follow/stream
kubectl logs <pod-name> --previous          # Previous crashed container
kubectl logs <pod-name> -c <container>      # Specific container
kubectl logs <pod-name> --all-containers    # All containers
kubectl logs <pod-name> --since=1h          # Last hour
kubectl logs <pod-name> --tail=100          # Last 100 lines
```

### Execute Commands
```bash
kubectl exec <pod-name> -- <command>
kubectl exec -it <pod-name> -- /bin/sh
kubectl exec -it <pod-name> -c <container> -- /bin/sh

# Useful debug commands inside pod
cat /etc/resolv.conf                        # DNS config
env                                         # Environment variables
ls -la /path/to/mount                       # Check mounts
curl localhost:<port>                       # Test local app
wget -qO- http://service-name               # Test service
```

---

## 🚀 Deployment Troubleshooting

```bash
# Status
kubectl get deployments
kubectl describe deployment <name>
kubectl get rs                              # ReplicaSets

# Rollout
kubectl rollout status deployment/<name>
kubectl rollout history deployment/<name>
kubectl rollout undo deployment/<name>
kubectl rollout undo deployment/<name> --to-revision=2
kubectl rollout pause deployment/<name>
kubectl rollout resume deployment/<name>

# Scaling
kubectl scale deployment <name> --replicas=5

# Update image
kubectl set image deployment/<name> <container>=<image>

# Check why pods aren't creating
kubectl get rs
kubectl describe rs <replicaset-name>
```

---

## 🌐 Service & Network Troubleshooting

### Services
```bash
kubectl get svc
kubectl describe svc <name>

# Critical: Check endpoints!
kubectl get endpoints <service-name>
# If empty, selector doesn't match any pods!

# Port forward for testing
kubectl port-forward svc/<name> 8080:80
kubectl port-forward pod/<name> 8080:80
```

### DNS Testing
```bash
# Run a debug pod
kubectl run dns-test --rm -it --image=busybox -- /bin/sh

# Inside the pod:
nslookup kubernetes
nslookup <service-name>
nslookup <service-name>.<namespace>
nslookup <service-name>.<namespace>.svc.cluster.local
cat /etc/resolv.conf
```

### Network Debugging
```bash
# Full network debugging toolkit
kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash

# Inside netshoot:
ping <pod-ip>
curl http://<service-name>
dig <service-name>
traceroute <pod-ip>
netstat -tlnp
ss -tlnp
tcpdump -i eth0
```

---

## 💾 Storage Troubleshooting

```bash
# PV and PVC
kubectl get pv
kubectl get pvc
kubectl describe pv <name>
kubectl describe pvc <name>

# Storage classes
kubectl get storageclass
kubectl describe storageclass <name>

# Check mount issues
kubectl describe pod <name> | grep -A 10 Volumes
kubectl describe pod <name> | grep -A 10 Mounts
```

---

## 🔐 RBAC Troubleshooting

```bash
# Can I do this?
kubectl auth can-i create pods
kubectl auth can-i create pods --as=<user>
kubectl auth can-i create pods --as=system:serviceaccount:<ns>:<sa>
kubectl auth can-i --list

# List RBAC resources
kubectl get roles,rolebindings
kubectl get clusterroles,clusterrolebindings

# ServiceAccounts
kubectl get serviceaccounts
kubectl describe serviceaccount <name>

# Describe roles
kubectl describe role <name>
kubectl describe clusterrole <name>
```

---

## ⚙️ ConfigMap & Secret Troubleshooting

```bash
# ConfigMaps
kubectl get configmaps
kubectl describe configmap <name>
kubectl get configmap <name> -o yaml

# Secrets
kubectl get secrets
kubectl describe secret <name>

# Decode secret value
kubectl get secret <name> -o jsonpath='{.data.<key>}' | base64 -d

# Check if ConfigMap/Secret exists
kubectl get configmap <name> 2>/dev/null || echo "ConfigMap not found"
kubectl get secret <name> 2>/dev/null || echo "Secret not found"
```

---

## 🔍 Advanced Debugging

### Debug with Ephemeral Container (K8s 1.23+)
```bash
kubectl debug <pod-name> -it --image=busybox --target=<container>
```

### Run Debug Pod
```bash
# BusyBox for basic commands
kubectl run debug --rm -it --image=busybox -- /bin/sh

# Full network toolkit
kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash

# With specific service account
kubectl run debug --rm -it --image=busybox --serviceaccount=<sa-name> -- /bin/sh

# In specific namespace
kubectl run debug -n <namespace> --rm -it --image=busybox -- /bin/sh
```

### Copy Files
```bash
# From pod to local
kubectl cp <pod-name>:/path/file ./local-file
kubectl cp <pod-name>:/path/file ./local-file -c <container>

# From local to pod
kubectl cp ./local-file <pod-name>:/path/file
```

---

## 🎨 Output Formatting

```bash
# Different formats
kubectl get pods -o wide
kubectl get pods -o yaml
kubectl get pods -o json
kubectl get pods -o name

# Custom columns
kubectl get pods -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,IP:.status.podIP

# JSONPath
kubectl get pods -o jsonpath='{.items[*].metadata.name}'
kubectl get pods -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\n"}{end}'

# Sort by
kubectl get pods --sort-by='.metadata.creationTimestamp'
kubectl get pods --sort-by='.status.containerStatuses[0].restartCount'
```

---

## ⚡ Quick Aliases

Add to `~/.bashrc` or `~/.zshrc`:

```bash
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgpa='kubectl get pods -A'
alias kgpw='kubectl get pods -o wide'
alias kdp='kubectl describe pod'
alias kl='kubectl logs'
alias klf='kubectl logs -f'
alias kx='kubectl exec -it'
alias kd='kubectl delete'
alias kaf='kubectl apply -f'
alias kdf='kubectl delete -f'

# Namespace shortcuts
alias kn='kubectl config set-context --current --namespace'
alias kgn='kubectl config view --minify | grep namespace'

# Watch
alias kw='watch kubectl get pods'
```

---

## 🧹 Cleanup Commands

```bash
# Delete stuck pod
kubectl delete pod <name> --force --grace-period=0

# Delete all pods in namespace
kubectl delete pods --all -n <namespace>

# Delete all resources in namespace
kubectl delete all --all -n <namespace>

# Delete namespace (deletes everything in it)
kubectl delete namespace <namespace>

# Remove finalizers from stuck resource
kubectl patch <resource>/<name> -p '{"metadata":{"finalizers":[]}}' --type=merge
```

