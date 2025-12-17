# Scenario 02: CrashLoopBackOff

## 🎯 Objective
Diagnose and fix a pod stuck in `CrashLoopBackOff` status.

## 📝 Background
An application pod keeps restarting. The container starts but crashes almost immediately, leading to CrashLoopBackOff.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl get pods -w
# NAME           READY   STATUS             RESTARTS     AGE
# crash-app      0/1     CrashLoopBackOff   3 (25s ago)  1m
```

## 💡 Hints (Try without these first!)

<details>
<summary>Hint 1</summary>
Check the container logs: `kubectl logs crash-app` or `kubectl logs crash-app --previous`
</details>

<details>
<summary>Hint 2</summary>
Look at the command/args being passed to the container. Is it valid?
</details>

<details>
<summary>Hint 3</summary>
Common causes:
- Invalid command or arguments
- Missing dependencies
- Application error on startup
- Wrong entrypoint
- Missing environment variables
- Permission issues
</details>

## ✅ Success Criteria
- Pod is in `Running` status
- Restart count stops increasing
- Container stays running

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

## 📚 Learning Points
- How to check container logs
- Understanding `--previous` flag for crashed containers
- Common reasons for CrashLoopBackOff

