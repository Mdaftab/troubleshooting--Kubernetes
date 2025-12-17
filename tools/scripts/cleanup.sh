#!/bin/bash
# ═══════════════════════════════════════════════════════════════════
# Cleanup Script for Kubernetes Troubleshooting Lab
# ═══════════════════════════════════════════════════════════════════

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "═══════════════════════════════════════════════════════════════════"
echo -e "${YELLOW}🧹 Kubernetes Troubleshooting Lab - Cleanup${NC}"
echo "═══════════════════════════════════════════════════════════════════"
echo ""

# Function to cleanup namespace
cleanup_namespace() {
    local ns=$1
    if kubectl get namespace "$ns" &> /dev/null; then
        echo -e "  Cleaning up namespace: ${YELLOW}$ns${NC}"
        kubectl delete all --all -n "$ns" --timeout=30s 2>/dev/null || true
        kubectl delete configmaps --all -n "$ns" --timeout=30s 2>/dev/null || true
        kubectl delete secrets --all -n "$ns" --ignore-not-found --timeout=30s 2>/dev/null || true
        kubectl delete pvc --all -n "$ns" --timeout=30s 2>/dev/null || true
        kubectl delete networkpolicies --all -n "$ns" --timeout=30s 2>/dev/null || true
    fi
}

# Confirm cleanup
echo -e "${RED}⚠️  This will delete all lab resources from the cluster!${NC}"
echo ""
read -p "Are you sure you want to continue? (y/N) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Cleaning up default namespace..."
echo "───────────────────────────────────────────────────────────────────"

# Clean up known pod patterns from exercises
echo "  Deleting exercise pods..."
kubectl delete pod -l app=web-app --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pod -l app=crash-app --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pod -l app=resource-hog --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pod -l app=init-app --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pod -l app=memory-hog --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pod -l app=probe-app --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pod -l app=debug --ignore-not-found --timeout=30s 2>/dev/null || true

# Delete common exercise resources
kubectl delete pod web-app crash-app resource-hog init-app memory-hog probe-app debug-pod debug-busybox --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete deployment web-deploy broken-app basic-app production-app --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete service my-service port-svc backend-service frontend-nodeport web-loadbalancer --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pvc my-pvc app-data-pvc --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete pv my-pv --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete configmap app-settings app-config --ignore-not-found --timeout=30s 2>/dev/null || true
kubectl delete secret db-credentials api-secrets app-secrets --ignore-not-found --timeout=30s 2>/dev/null || true

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Cleaning up lab namespaces..."
echo "───────────────────────────────────────────────────────────────────"

# Clean up lab namespaces
cleanup_namespace "troubleshooting-lab"
cleanup_namespace "prod-simulation"
cleanup_namespace "dev-simulation"
cleanup_namespace "netpol-test"
cleanup_namespace "rbac-test"

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Cleaning up any stuck resources..."
echo "───────────────────────────────────────────────────────────────────"

# Force delete any stuck pods
STUCK_PODS=$(kubectl get pods --all-namespaces -o jsonpath='{range .items[?(@.status.phase=="Terminating")]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}' 2>/dev/null || true)
if [ -n "$STUCK_PODS" ]; then
    echo "  Force deleting stuck pods..."
    echo "$STUCK_PODS" | while read pod; do
        if [ -n "$pod" ]; then
            ns=$(echo "$pod" | cut -d'/' -f1)
            name=$(echo "$pod" | cut -d'/' -f2)
            kubectl delete pod "$name" -n "$ns" --force --grace-period=0 2>/dev/null || true
        fi
    done
fi

echo ""
echo "═══════════════════════════════════════════════════════════════════"
echo -e "${GREEN}✅ Cleanup complete!${NC}"
echo "═══════════════════════════════════════════════════════════════════"
echo ""
echo "To recreate lab namespaces, run:"
echo "  ./setup/minikube-setup.sh"
echo ""
echo "Or manually:"
echo "  kubectl create namespace troubleshooting-lab"
echo "  kubectl create namespace prod-simulation"
echo "  kubectl create namespace dev-simulation"

