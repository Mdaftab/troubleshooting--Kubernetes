# ✅ Manifest Validation

Ensure your manifests are production-ready BEFORE deployment. This section covers validation tools, checklists, and best practices.

## 🎯 Why Validate?

- **Catch errors early** - Before they break production
- **Enforce best practices** - Consistent, reliable deployments
- **Reduce troubleshooting time** - Fix issues before they happen
- **Build good habits** - Validation becomes second nature

## 📁 Contents

```
15-manifest-validation/
├── README.md (this file)
├── checklists/
│   ├── deployment-checklist.md    # Pre-deployment checklist
│   ├── service-checklist.md       # Service validation checklist
│   ├── security-checklist.md      # Security best practices
│   └── production-readiness.md    # Full production checklist
├── tools/
│   ├── setup-validators.sh        # Install validation tools
│   └── validate.sh                # One-command validation
├── exercises/
│   ├── spot-the-error/            # Find mistakes practice
│   │   ├── 01-deployment-errors.yaml
│   │   ├── 02-service-errors.yaml
│   │   └── answers.md
│   └── fix-the-manifest/          # Fix broken manifests
│       ├── 01-broken-deployment.yaml
│       └── solutions/
└── bad-examples/
    └── common-mistakes.yaml       # What NOT to do
```

## 🛠️ Quick Validation Commands

```bash
# 1. Client-side dry-run (basic syntax)
kubectl apply -f manifest.yaml --dry-run=client

# 2. Server-side dry-run (more thorough)
kubectl apply -f manifest.yaml --dry-run=server

# 3. Show what would change
kubectl diff -f manifest.yaml

# 4. Validate against schema
kubectl apply -f manifest.yaml --validate=true --dry-run=client

# 5. Explain fields (built-in docs)
kubectl explain deployment.spec.strategy
kubectl explain pod.spec.containers.resources
```

## 🔧 Validation Tools

| Tool | Purpose | Install |
|------|---------|---------|
| kubectl --dry-run | Basic validation | Built-in |
| kubeval | Schema validation | `brew install kubeval` |
| kube-linter | Best practices | `brew install kube-linter` |
| kubeconform | Fast schema validation | `brew install kubeconform` |
| pluto | Deprecated API detection | `brew install pluto` |
| OPA/Gatekeeper | Policy enforcement | Advanced |

## 📋 Quick Validation Checklist

Before running `kubectl apply`:

```
□ YAML syntax valid (no tabs, proper indentation)
□ apiVersion correct for resource type
□ Kind spelled correctly
□ metadata.name follows DNS rules (lowercase, no underscores)
□ Selectors match template labels (Deployment/Service)
□ Image has specific tag (not :latest)
□ Resources (requests/limits) set
□ Probes configured
□ Ports correct and consistent
□ Dry-run passes
```

## 🚀 Usage

1. **Learn**: Read through checklists
2. **Practice**: Try spot-the-error exercises
3. **Automate**: Use validation scripts in CI/CD
4. **Habitualize**: Always validate before applying

