# Scenario 01: Failed Rollout

## 🎯 Objective
Diagnose and fix a deployment stuck in a failed rollout state.

## 📝 Background
A deployment update was triggered but it's stuck and not completing.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl rollout status deployment/web-deploy
# Waiting for deployment "web-deploy" rollout to finish: 1 old replicas 
# are pending termination...

kubectl get pods
# Some pods stuck in ImagePullBackOff or CrashLoopBackOff
```

## 💡 Hints

<details>
<summary>Hint 1</summary>
Check the rollout status and deployment events: `kubectl describe deployment web-deploy`
</details>

<details>
<summary>Hint 2</summary>
Look at the ReplicaSets: `kubectl get rs` - are both old and new RS present?
</details>

<details>
<summary>Hint 3</summary>
Check if the new pods are failing: `kubectl get pods` and `kubectl describe pod <new-pod>`
</details>

## ✅ Success Criteria
- Deployment rollout completes
- All pods are Running
- Only one ReplicaSet has active pods

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

