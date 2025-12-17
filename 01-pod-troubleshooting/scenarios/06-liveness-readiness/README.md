# Scenario 06: Liveness/Readiness Probe Failures

## 🎯 Objective
Diagnose and fix pods failing due to misconfigured probes.

## 📝 Background
A pod keeps restarting because its liveness probe is failing. Another pod never receives traffic because its readiness probe fails.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl get pods
# NAME              READY   STATUS    RESTARTS      AGE
# probe-app         0/1     Running   5 (30s ago)   3m

kubectl describe pod probe-app
# Events:
#   Warning  Unhealthy  Liveness probe failed...
#   Normal   Killing    Container failed liveness probe, will be restarted
```

## 💡 Hints (Try without these first!)

<details>
<summary>Hint 1</summary>
Check what endpoint the probes are checking. Does that endpoint exist?
</details>

<details>
<summary>Hint 2</summary>
Look at the probe configuration: path, port, timing settings.
</details>

<details>
<summary>Hint 3</summary>
Common probe issues:
- Wrong path (endpoint doesn't exist)
- Wrong port
- initialDelaySeconds too short (app not ready yet)
- timeoutSeconds too short
- App returns non-200 status code
</details>

## ✅ Success Criteria
- Pod is in `Running` status with READY 1/1
- No more restarts from probe failures
- Pod receives traffic (if service is configured)

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

## 📚 Learning Points
- Difference between liveness and readiness probes
- Probe configuration best practices
- How probe failures affect pods

