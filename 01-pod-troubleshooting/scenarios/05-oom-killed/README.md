# Scenario 05: OOMKilled

## 🎯 Objective
Diagnose and fix a pod that keeps getting killed due to Out of Memory (OOM).

## 📝 Background
A pod keeps restarting with OOMKilled reason. The container exceeds its memory limit.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

Wait about 30 seconds for the memory to fill up.

## 🔍 What You Should See

```bash
kubectl get pods
# NAME          READY   STATUS      RESTARTS      AGE
# memory-hog    0/1     OOMKilled   3 (30s ago)   2m

kubectl describe pod memory-hog
# Last State: Terminated
#   Reason: OOMKilled
```

## 💡 Hints (Try without these first!)

<details>
<summary>Hint 1</summary>
Use `kubectl describe pod memory-hog` and look for "OOMKilled" in the state.
</details>

<details>
<summary>Hint 2</summary>
Check the memory limits set for the container.
</details>

<details>
<summary>Hint 3</summary>
Solutions:
- Increase memory limits
- Fix the application memory leak
- Optimize application memory usage
</details>

## ✅ Success Criteria
- Pod runs without getting OOMKilled
- Container stays running

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

## 📚 Learning Points
- Understanding memory limits
- How Kubernetes handles OOM situations
- Setting appropriate resource limits

