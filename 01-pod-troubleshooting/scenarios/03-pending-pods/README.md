# Scenario 03: Pending Pods

## 🎯 Objective
Diagnose and fix a pod stuck in `Pending` status.

## 📝 Background
A deployment was created but the pod remains in Pending state and never gets scheduled.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl get pods
# NAME           READY   STATUS    RESTARTS   AGE
# resource-hog   0/1     Pending   0          1m
```

## 💡 Hints (Try without these first!)

<details>
<summary>Hint 1</summary>
Use `kubectl describe pod resource-hog` and look at the Events section.
</details>

<details>
<summary>Hint 2</summary>
Check the resource requests. Are they reasonable for your cluster?
</details>

<details>
<summary>Hint 3</summary>
Common causes for Pending:
- Insufficient CPU/memory on nodes
- Node selectors with no matching nodes
- Taints without tolerations
- PVC not bound
- Too many pods (resource quotas)
</details>

<details>
<summary>Hint 4</summary>
Check node capacity: `kubectl describe nodes | grep -A 5 "Allocated resources"`
</details>

## ✅ Success Criteria
- Pod is in `Running` status
- Pod is scheduled to a node

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

## 📚 Learning Points
- Understanding Kubernetes scheduling
- Node capacity and resource requests
- How to check available resources on nodes

