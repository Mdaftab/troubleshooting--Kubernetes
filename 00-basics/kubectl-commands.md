# Essential kubectl Commands for Troubleshooting

## 🔍 The Big 4 - Your Go-To Commands

```bash
# 1. GET - See what's running
kubectl get pods -o wide
kubectl get pods -A                    # All namespaces
kubectl get pods -w                    # Watch for changes

# 2. DESCRIBE - Detailed info & events
kubectl describe pod <pod-name>
kubectl describe node <node-name>

# 3. LOGS - Application output
kubectl logs <pod-name>
kubectl logs <pod-name> -c <container> # Specific container
kubectl logs <pod-name> --previous     # Previous crashed container
kubectl logs <pod-name> -f             # Follow/stream logs

# 4. EXEC - Run commands in container
kubectl exec -it <pod-name> -- /bin/sh
kubectl exec <pod-name> -- <command>
```

## 📊 Cluster Status Commands

```bash
# Cluster info
kubectl cluster-info
kubectl version
kubectl api-resources

# Node status
kubectl get nodes -o wide
kubectl describe node <node-name>
kubectl top nodes                      # Resource usage (needs metrics-server)

# Events - goldmine for troubleshooting
kubectl get events --sort-by='.lastTimestamp'
kubectl get events -A --sort-by='.lastTimestamp'
kubectl get events --field-selector type=Warning
```

## 🚀 Workload Commands

```bash
# Deployments
kubectl get deployments
kubectl describe deployment <name>
kubectl rollout status deployment/<name>
kubectl rollout history deployment/<name>
kubectl rollout undo deployment/<name>

# ReplicaSets
kubectl get rs
kubectl describe rs <name>

# Services
kubectl get svc
kubectl describe svc <name>
kubectl get endpoints

# ConfigMaps & Secrets
kubectl get configmaps
kubectl get secrets
kubectl describe configmap <name>
kubectl get secret <name> -o jsonpath='{.data}'
```

## 🔧 Debugging Commands

```bash
# Run a debug pod
kubectl run debug --rm -it --image=busybox -- /bin/sh
kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash

# Check DNS
kubectl run dns-test --rm -it --image=busybox -- nslookup kubernetes

# Port forwarding
kubectl port-forward pod/<pod-name> 8080:80
kubectl port-forward svc/<svc-name> 8080:80

# Copy files
kubectl cp <pod-name>:/path/to/file ./local-file
kubectl cp ./local-file <pod-name>:/path/to/file
```

## 🔐 RBAC Commands

```bash
# Check permissions
kubectl auth can-i create pods
kubectl auth can-i create pods --as=<user>
kubectl auth can-i --list

# ServiceAccounts
kubectl get serviceaccounts
kubectl describe serviceaccount <name>

# Roles & Bindings
kubectl get roles,rolebindings
kubectl get clusterroles,clusterrolebindings
```

## 📋 Output Formatting

```bash
# Different output formats
kubectl get pods -o wide              # Extra columns
kubectl get pods -o yaml              # YAML format
kubectl get pods -o json              # JSON format
kubectl get pods -o name              # Just names

# JSONPath queries
kubectl get pods -o jsonpath='{.items[*].metadata.name}'
kubectl get pods -o jsonpath='{.items[*].status.phase}'

# Custom columns
kubectl get pods -o custom-columns=NAME:.metadata.name,STATUS:.status.phase
```

## 🏷️ Labels & Selectors

```bash
# Show labels
kubectl get pods --show-labels

# Filter by label
kubectl get pods -l app=nginx
kubectl get pods -l 'app in (nginx, apache)'
kubectl get pods -l app!=nginx

# Add/remove labels
kubectl label pod <pod-name> env=prod
kubectl label pod <pod-name> env-           # Remove label
```

## 🗑️ Cleanup Commands

```bash
# Delete resources
kubectl delete pod <pod-name>
kubectl delete pod <pod-name> --force --grace-period=0  # Force delete
kubectl delete -f manifest.yaml

# Delete all in namespace
kubectl delete all --all -n <namespace>

# Delete namespace (deletes everything in it)
kubectl delete namespace <namespace>
```

## ⚡ Useful Shortcuts

```bash
# Common aliases (add to .bashrc/.zshrc)
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgpa='kubectl get pods -A'
alias kgpw='kubectl get pods -o wide'
alias kdp='kubectl describe pod'
alias kl='kubectl logs'
alias kx='kubectl exec -it'
alias kd='kubectl delete'

# Enable kubectl autocompletion
source <(kubectl completion bash)  # bash
source <(kubectl completion zsh)   # zsh
```

## 🎯 Troubleshooting Workflow

```
1. kubectl get pods -o wide          → See status & node
         ↓
2. kubectl describe pod <name>       → Check events & state
         ↓
3. kubectl logs <pod> [--previous]   → Check application logs
         ↓
4. kubectl exec -it <pod> -- sh      → Debug inside container
         ↓
5. kubectl get events                → Cluster-wide events
```

