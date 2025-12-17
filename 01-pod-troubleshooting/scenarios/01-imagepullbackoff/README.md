# Scenario 01: ImagePullBackOff

## 🎯 Objective
Diagnose and fix a pod stuck in `ImagePullBackOff` or `ErrImagePull` status.

## 📝 Background
A team deployed a new application but the pod won't start. It's showing an image-related error.

## 🚀 Setup

```bash
kubectl apply -f broken.yaml
```

## 🔍 What You Should See

```bash
kubectl get pods
# NAME        READY   STATUS             RESTARTS   AGE
# web-app     0/1     ImagePullBackOff   0          30s
```

## 💡 Hints (Try without these first!)

<details>
<summary>Hint 1</summary>
Use `kubectl describe pod web-app` and look at the Events section at the bottom.
</details>

<details>
<summary>Hint 2</summary>
Check the image name carefully. Is it spelled correctly? Does the tag exist?
</details>

<details>
<summary>Hint 3</summary>
Common causes:
- Typo in image name
- Wrong tag
- Private registry without credentials
- Network issues
</details>

## ✅ Success Criteria
- Pod is in `Running` status
- Application is accessible

## 🧹 Cleanup

```bash
kubectl delete -f broken.yaml
```

## 📚 Learning Points
- How to read pod events
- Common image pull errors
- How to verify image names and tags

