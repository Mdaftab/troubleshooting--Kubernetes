# 🔐 RBAC Troubleshooting

This section covers Role-Based Access Control (RBAC) and permission issues.

## 📋 Scenarios

| # | Scenario | Issue | Difficulty |
|---|----------|-------|------------|
| 01 | Forbidden Error | User/SA lacks permissions | ⭐⭐ Medium |
| 02 | ServiceAccount Issues | Pod can't access API | ⭐⭐ Medium |

## 🔍 RBAC Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        RBAC MODEL                                │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  WHO                    WHAT                    WHERE            │
│  ────                   ────                    ─────            │
│  Subject          ────► Rules            ────►  Resources        │
│  (User/Group/SA)        (verbs)                 (pods/svc/etc)  │
│                                                                  │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ ServiceAccount│───►│    Role      │───►│   RoleBinding │      │
│  │ User         │    │ ClusterRole  │    │ClusterRoleBinding│   │
│  │ Group        │    └──────────────┘    └──────────────┘       │
│  └──────────────┘                                                │
│                                                                  │
│  Role/RoleBinding = Namespace-scoped                            │
│  ClusterRole/ClusterRoleBinding = Cluster-wide                  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## 🛠️ Key Commands

```bash
# Check what you can do
kubectl auth can-i create pods
kubectl auth can-i create pods --as=system:serviceaccount:default:my-sa
kubectl auth can-i --list

# List RBAC resources
kubectl get roles,rolebindings
kubectl get clusterroles,clusterrolebindings

# Describe RBAC resources
kubectl describe role <name>
kubectl describe rolebinding <name>
kubectl describe clusterrole <name>

# ServiceAccounts
kubectl get serviceaccounts
kubectl describe serviceaccount <name>
```

## 📊 Common Verbs

| Verb | Description |
|------|-------------|
| get | Read single resource |
| list | List resources |
| watch | Watch for changes |
| create | Create resources |
| update | Update resources |
| patch | Partial update |
| delete | Delete resources |
| * | All verbs |

## 🎯 Troubleshooting Steps

```
"Forbidden" Error
        │
        ▼
┌───────────────────────────┐
│ kubectl auth can-i <verb> │
│ <resource> --as=<subject> │
└───────────────────────────┘
        │
   Can they do it?
        │
   ┌────┴────┐
   │         │
   ▼         ▼
  Yes        No
   │         │
   │         ▼
   │    Check:
   │    1. Role exists?
   │    2. RoleBinding exists?
   │    3. Binding references correct subject?
   │    4. Role has required verbs?
   │    5. Correct namespace?
   │
   ▼
Different issue
(check namespace, 
resource name, etc.)
```

