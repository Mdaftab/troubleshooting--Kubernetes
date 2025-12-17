#!/bin/bash
# ═══════════════════════════════════════════════════════════════════
# Reset Minikube Cluster
# Completely resets the cluster for a fresh start
# ═══════════════════════════════════════════════════════════════════

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "═══════════════════════════════════════════════════════════════════"
echo -e "${RED}⚠️  CLUSTER RESET${NC}"
echo "═══════════════════════════════════════════════════════════════════"
echo ""
echo "This will:"
echo "  1. Delete the current Minikube cluster"
echo "  2. Create a fresh cluster"
echo "  3. Enable required addons"
echo "  4. Create lab namespaces"
echo ""
echo -e "${RED}All existing data will be LOST!${NC}"
echo ""
read -p "Are you sure you want to continue? (y/N) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Reset cancelled."
    exit 0
fi

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Deleting existing cluster..."
echo "───────────────────────────────────────────────────────────────────"
minikube delete || true

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Creating new cluster..."
echo "───────────────────────────────────────────────────────────────────"
minikube start \
    --cpus=4 \
    --memory=8192 \
    --disk-size=40g \
    --driver=docker \
    --kubernetes-version=stable

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Enabling addons..."
echo "───────────────────────────────────────────────────────────────────"
minikube addons enable metrics-server
minikube addons enable ingress
minikube addons enable dashboard
minikube addons enable storage-provisioner
minikube addons enable default-storageclass

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Creating lab namespaces..."
echo "───────────────────────────────────────────────────────────────────"
kubectl create namespace troubleshooting-lab
kubectl create namespace prod-simulation
kubectl create namespace dev-simulation

echo ""
echo "───────────────────────────────────────────────────────────────────"
echo "Waiting for system pods..."
echo "───────────────────────────────────────────────────────────────────"
kubectl wait --for=condition=Ready pods --all -n kube-system --timeout=300s

echo ""
echo "═══════════════════════════════════════════════════════════════════"
echo -e "${GREEN}✅ Cluster reset complete!${NC}"
echo "═══════════════════════════════════════════════════════════════════"
echo ""
echo "Cluster info:"
kubectl cluster-info
echo ""
echo "Nodes:"
kubectl get nodes
echo ""
echo "Ready to practice troubleshooting! 🎉"

