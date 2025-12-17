# 💾 Storage Troubleshooting

This section covers PersistentVolume, PersistentVolumeClaim, and storage issues.

## 📋 Scenarios

| # | Scenario | Issue | Difficulty |
|---|----------|-------|------------|
| 01 | PVC Pending | PVC can't bind to PV | ⭐⭐ Medium |
| 02 | Mount Failures | Volume mount errors | ⭐⭐ Medium |
| 03 | Access Mode Issues | Wrong access mode | ⭐⭐ Medium |

## 🔍 Storage Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    KUBERNETES STORAGE                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  StorageClass                                                    │
│  (Defines HOW to provision storage)                             │
│         │                                                        │
│         ▼                                                        │
│  PersistentVolume (PV)          PersistentVolumeClaim (PVC)     │
│  (Actual storage)       ◄────►  (Request for storage)           │
│                          BIND                                    │
│         │                                                        │
│         ▼                                                        │
│  Pod (mounts the PVC)                                           │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘

Binding Requirements:
- Capacity: PV >= PVC request
- Access Modes: Must match
- StorageClass: Must match (or empty)
- VolumeMode: Must match (Filesystem/Block)
```

## 🛠️ Key Commands

```bash
# Check PV/PVC status
kubectl get pv
kubectl get pvc
kubectl describe pv <name>
kubectl describe pvc <name>

# Storage classes
kubectl get storageclass
kubectl describe storageclass <name>

# Check events for binding issues
kubectl get events --field-selector reason=ProvisioningFailed
kubectl get events --field-selector reason=FailedMount
```

## 📊 Access Modes

| Mode | Abbreviation | Description |
|------|--------------|-------------|
| ReadWriteOnce | RWO | Single node read-write |
| ReadOnlyMany | ROX | Multiple nodes read-only |
| ReadWriteMany | RWX | Multiple nodes read-write |
| ReadWriteOncePod | RWOP | Single pod read-write (K8s 1.22+) |

## 🎯 PVC States

| State | Meaning |
|-------|---------|
| Pending | Waiting for PV to bind |
| Bound | Successfully bound to PV |
| Lost | PV was deleted |

