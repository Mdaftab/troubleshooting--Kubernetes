# Scenario 02: Selector Mismatch

## 🎯 Objective
Fix a deployment that can't manage its pods due to selector mismatch.

## 📝 Background
A deployment was created but it reports 0 pods available even though pods exist.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl get deployments
# NAME          READY   UP-TO-DATE   AVAILABLE   AGE
# broken-app    0/3     0            0           1m
```

## 💡 Hints

<details>
<summary>Hint 1</summary>
Check the deployment's selector: `kubectl describe deployment broken-app`
</details>

<details>
<summary>Hint 2</summary>
Check the pod template's labels: Do they match the selector?
</details>

<details>
<summary>Hint 3</summary>
The selector.matchLabels MUST match the template.metadata.labels exactly.
</details>

## ✅ Success Criteria
- Deployment shows READY 3/3
- Pods are managed by the deployment

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

