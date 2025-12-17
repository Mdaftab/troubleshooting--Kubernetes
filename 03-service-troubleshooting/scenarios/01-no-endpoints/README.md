# Scenario 01: No Endpoints

## 🎯 Objective
Fix a service that has no endpoints and can't route traffic.

## 📝 Background
A service was created but `kubectl get endpoints` shows no endpoints. Traffic isn't reaching the pods.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl get endpoints my-service
# NAME         ENDPOINTS   AGE
# my-service   <none>      1m

kubectl get svc my-service
# NAME         TYPE        CLUSTER-IP     PORT(S)   AGE
# my-service   ClusterIP   10.96.xxx.xx   80/TCP    1m
```

## 💡 Hints

<details>
<summary>Hint 1</summary>
Check the service selector: `kubectl describe svc my-service`
</details>

<details>
<summary>Hint 2</summary>
Check the pod labels: `kubectl get pods --show-labels`
</details>

<details>
<summary>Hint 3</summary>
Do the service selector labels match any pod labels?
</details>

## ✅ Success Criteria
- Service has endpoints: `kubectl get ep my-service` shows pod IPs
- Traffic flows to pods

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

