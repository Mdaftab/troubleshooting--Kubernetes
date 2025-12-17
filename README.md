# 🔧 Kubernetes Troubleshooting Lab

A comprehensive hands-on practice environment for mastering Kubernetes troubleshooting using Minikube.

## 🎯 Project Goals

- Master Kubernetes troubleshooting techniques through practical scenarios
- Learn to quickly identify and fix common Kubernetes issues
- Understand manifest structures and best practices
- Build muscle memory for debugging commands

## 📁 Project Structure

```
├── 00-basics/                    # Kubernetes basics refresher
├── 01-pod-troubleshooting/       # Pod-level issues (ImagePullBackOff, CrashLoopBackOff, etc.)
├── 02-deployment-troubleshooting/# Deployment & ReplicaSet issues
├── 03-service-troubleshooting/   # Service & endpoints issues
├── 04-networking-troubleshooting/# Network connectivity & DNS issues
├── 05-storage-troubleshooting/   # PV/PVC & storage issues
├── 06-configmap-secret-issues/   # Configuration problems
├── 07-rbac-troubleshooting/      # RBAC & permissions issues
├── 08-resource-troubleshooting/  # Resource limits & quotas
├── 09-ingress-troubleshooting/   # Ingress & external access
├── 10-node-troubleshooting/      # Node-level issues
├── 11-logging-monitoring/        # Observability & debugging
├── 12-jobs-cronjobs/             # Batch workload issues
├── 13-statefulset-issues/        # StatefulSet troubleshooting
├── 14-manifest-mastery/          # Learn manifest structures
├── 15-manifest-validation/       # Pre-deployment validation
├── tools/                        # Debugging tools & utilities
└── cheatsheets/                  # Quick reference guides
```

## 🚀 Getting Started

### Prerequisites

- Docker Desktop installed
- kubectl installed
- Minikube installed

### Setup Minikube

```bash
# Run the setup script
chmod +x setup/minikube-setup.sh
./setup/minikube-setup.sh

# Or manually:
minikube start --cpus=4 --memory=8192 --driver=docker
minikube addons enable metrics-server
minikube addons enable ingress
minikube addons enable dashboard
```

### Verify Setup

```bash
kubectl cluster-info
kubectl get nodes
minikube status
```

## 📚 How to Use This Lab

### Learning Flow

1. **Navigate to a scenario folder** (e.g., `01-pod-troubleshooting/scenarios/01-imagepullbackoff/`)
2. **Read the README.md** to understand the problem
3. **Apply the broken manifest**: `kubectl apply -f broken.yaml`
4. **Troubleshoot** using kubectl commands
5. **Fix the issue** without looking at the solution
6. **Compare** with `solution.yaml`
7. **Clean up**: `kubectl delete -f broken.yaml`

### Recommended Order

1. Start with `00-basics/` if you need a refresher
2. Work through numbered sections in order
3. Use `14-manifest-mastery/` as a reference
4. Practice validation with `15-manifest-validation/`

## 🛠️ Essential Troubleshooting Commands

```bash
# The Big 4
kubectl get pods -o wide
kubectl describe pod <pod-name>
kubectl logs <pod-name> [-c container] [--previous]
kubectl exec -it <pod-name> -- /bin/sh

# Events & Cluster State
kubectl get events --sort-by='.lastTimestamp'
kubectl get nodes -o wide
kubectl top pods / kubectl top nodes

# Network Debugging
kubectl run debug --rm -it --image=nicolaka/netshoot -- /bin/bash
```

## 📋 Scenario Categories

| Category | Scenarios | Key Skills |
|----------|-----------|------------|
| Pod Issues | ImagePullBackOff, CrashLoopBackOff, Pending, OOMKilled | Logs, describe, events |
| Deployments | Failed rollouts, stuck updates, selector issues | Rollout commands |
| Services | No endpoints, selector mismatch, wrong ports | Endpoints, DNS |
| Networking | DNS resolution, Network Policies, connectivity | exec, netshoot |
| Storage | PVC pending, mount failures, access modes | PV/PVC debugging |
| Config | Missing ConfigMaps/Secrets, env injection | Reference debugging |
| RBAC | Forbidden errors, ServiceAccount issues | auth can-i |
| Resources | Quotas, LimitRanges, scheduling | Resource analysis |

## 🧹 Cleanup

```bash
# Clean up a specific namespace
kubectl delete all --all -n <namespace>

# Reset everything
./tools/scripts/cleanup.sh

# Delete and recreate Minikube
minikube delete
./setup/minikube-setup.sh
```

## 📖 Additional Resources

- [Kubernetes Official Documentation](https://kubernetes.io/docs/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Kubernetes Troubleshooting Guide](https://kubernetes.io/docs/tasks/debug/)

---

**Happy Troubleshooting! 🎉**

