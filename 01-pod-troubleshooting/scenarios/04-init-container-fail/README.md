# Scenario 04: Init Container Failure

## 🎯 Objective
Diagnose and fix a pod stuck due to init container failure.

## 📝 Background
A pod with an init container won't start because the init container keeps failing.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl get pods
# NAME           READY   STATUS                  RESTARTS   AGE
# init-app       0/1     Init:CrashLoopBackOff   3          1m
```

## 💡 Hints (Try without these first!)

<details>
<summary>Hint 1</summary>
Check the init container logs: `kubectl logs init-app -c init-db`
</details>

<details>
<summary>Hint 2</summary>
Init containers run before the main container. All init containers must succeed before main containers start.
</details>

<details>
<summary>Hint 3</summary>
Common causes:
- Init container command fails
- Service/resource it waits for doesn't exist
- Wrong image or command
- Network issues
</details>

## ✅ Success Criteria
- Init container completes successfully
- Main container starts and runs

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

## 📚 Learning Points
- Init container lifecycle
- How to debug init containers
- Common init container patterns

