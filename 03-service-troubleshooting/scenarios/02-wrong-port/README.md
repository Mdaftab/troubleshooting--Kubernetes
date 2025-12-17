# Scenario 02: Wrong Port Configuration

## 🎯 Objective
Fix a service with incorrect port configuration.

## 📝 Background
A service exists and has endpoints, but traffic isn't reaching the application.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
# Service has endpoints but traffic fails
kubectl run test --rm -it --image=busybox -- wget -qO- http://port-svc --timeout=5
# wget: download timed out
```

## 💡 Hints

<details>
<summary>Hint 1</summary>
Check the service port configuration: `kubectl describe svc port-svc`
</details>

<details>
<summary>Hint 2</summary>
Check what port the container actually listens on: `kubectl describe pod`
</details>

<details>
<summary>Hint 3</summary>
Port flow: Client → Service port → targetPort → Container port → App listens on
</details>

## ✅ Success Criteria
- Traffic reaches the application
- `wget http://port-svc` returns response

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

