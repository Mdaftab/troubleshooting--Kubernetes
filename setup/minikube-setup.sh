#!/bin/bash
# Minikube Setup Script for Kubernetes Troubleshooting Lab

set -e

echo "🚀 Kubernetes Troubleshooting Lab - Minikube Setup"
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Minikube is installed
if ! command -v minikube &> /dev/null; then
    echo -e "${RED}❌ Minikube is not installed!${NC}"
    echo "Please install Minikube first: https://minikube.sigs.k8s.io/docs/start/"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl is not installed!${NC}"
    echo "Please install kubectl first: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Check if Docker is running (for docker driver)
if ! docker info &> /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Docker doesn't seem to be running.${NC}"
    echo "Starting Docker or using alternative driver..."
fi

echo -e "\n${GREEN}✅ Prerequisites check passed${NC}"

# Stop existing Minikube if running
echo -e "\n📦 Checking existing Minikube cluster..."
if minikube status &> /dev/null 2>&1; then
    echo "Existing cluster found. Deleting..."
    minikube delete
fi

# Start Minikube with recommended settings
echo -e "\n🔧 Starting Minikube cluster..."
minikube start \
    --cpus=4 \
    --memory=8192 \
    --disk-size=40g \
    --driver=docker \
    --kubernetes-version=stable \
    --extra-config=kubelet.housekeeping-interval=10s

echo -e "\n${GREEN}✅ Minikube started successfully${NC}"

# Enable essential addons
echo -e "\n📦 Enabling essential addons..."

echo "  → Enabling metrics-server..."
minikube addons enable metrics-server

echo "  → Enabling ingress..."
minikube addons enable ingress

echo "  → Enabling dashboard..."
minikube addons enable dashboard

echo "  → Enabling storage-provisioner..."
minikube addons enable storage-provisioner

echo "  → Enabling default-storageclass..."
minikube addons enable default-storageclass

echo -e "\n${GREEN}✅ All addons enabled${NC}"

# Create practice namespaces
echo -e "\n📁 Creating practice namespaces..."
kubectl create namespace troubleshooting-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace prod-simulation --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dev-simulation --dry-run=client -o yaml | kubectl apply -f -

echo -e "\n${GREEN}✅ Namespaces created${NC}"

# Wait for system pods to be ready
echo -e "\n⏳ Waiting for system pods to be ready..."
kubectl wait --for=condition=Ready pods --all -n kube-system --timeout=300s

# Verify setup
echo -e "\n🔍 Verifying setup..."
echo ""
echo "Cluster Info:"
kubectl cluster-info

echo ""
echo "Nodes:"
kubectl get nodes -o wide

echo ""
echo "Namespaces:"
kubectl get namespaces

echo ""
echo "Addons:"
minikube addons list | grep -E "enabled|STATUS"

echo -e "\n=================================================="
echo -e "${GREEN}🎉 Minikube setup complete!${NC}"
echo ""
echo "Quick Commands:"
echo "  minikube dashboard    - Open Kubernetes dashboard"
echo "  minikube ssh          - SSH into the Minikube node"
echo "  minikube tunnel       - Create tunnel for LoadBalancer services"
echo "  minikube stop         - Stop the cluster"
echo "  minikube delete       - Delete the cluster"
echo ""
echo "Happy Troubleshooting! 🔧"

