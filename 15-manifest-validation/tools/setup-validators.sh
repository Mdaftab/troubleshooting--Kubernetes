#!/bin/bash
# ═══════════════════════════════════════════════════════════════════
# Setup Kubernetes Manifest Validation Tools
# ═══════════════════════════════════════════════════════════════════

set -e

echo "🔧 Setting up Kubernetes Manifest Validators"
echo "═══════════════════════════════════════════════════════════════════"

# Detect OS
OS=$(uname -s)
echo "Detected OS: $OS"
echo ""

# ─────────────────────────────────────────────────────────────────────
# 1. kubeval - Schema validation
# ─────────────────────────────────────────────────────────────────────
echo "📦 [1/4] Installing kubeval..."
if command -v kubeval &> /dev/null; then
    echo "  ✅ kubeval already installed"
    kubeval --version
else
    if [ "$OS" = "Darwin" ]; then
        brew install kubeval
    else
        # Linux
        wget https://github.com/instrumenta/kubeval/releases/latest/download/kubeval-linux-amd64.tar.gz
        tar xf kubeval-linux-amd64.tar.gz
        sudo mv kubeval /usr/local/bin/
        rm kubeval-linux-amd64.tar.gz
    fi
    echo "  ✅ kubeval installed"
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# 2. kube-linter - Best practices linter
# ─────────────────────────────────────────────────────────────────────
echo "📦 [2/4] Installing kube-linter..."
if command -v kube-linter &> /dev/null; then
    echo "  ✅ kube-linter already installed"
    kube-linter version
else
    if [ "$OS" = "Darwin" ]; then
        brew install kube-linter
    else
        # Linux
        curl -LO https://github.com/stackrox/kube-linter/releases/latest/download/kube-linter-linux.tar.gz
        tar xf kube-linter-linux.tar.gz
        sudo mv kube-linter /usr/local/bin/
        rm kube-linter-linux.tar.gz
    fi
    echo "  ✅ kube-linter installed"
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# 3. kubeconform - Fast schema validation (kubeval alternative)
# ─────────────────────────────────────────────────────────────────────
echo "📦 [3/4] Installing kubeconform..."
if command -v kubeconform &> /dev/null; then
    echo "  ✅ kubeconform already installed"
    kubeconform -v
else
    if [ "$OS" = "Darwin" ]; then
        brew install kubeconform
    else
        # Linux
        curl -LO https://github.com/yannh/kubeconform/releases/latest/download/kubeconform-linux-amd64.tar.gz
        tar xf kubeconform-linux-amd64.tar.gz
        sudo mv kubeconform /usr/local/bin/
        rm kubeconform-linux-amd64.tar.gz
    fi
    echo "  ✅ kubeconform installed"
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# 4. pluto - Deprecated API detection
# ─────────────────────────────────────────────────────────────────────
echo "📦 [4/4] Installing pluto..."
if command -v pluto &> /dev/null; then
    echo "  ✅ pluto already installed"
    pluto version
else
    if [ "$OS" = "Darwin" ]; then
        brew install FairwindsOps/tap/pluto
    else
        # Linux
        curl -LO https://github.com/FairwindsOps/pluto/releases/latest/download/pluto_linux_amd64.tar.gz
        tar xf pluto_linux_amd64.tar.gz
        sudo mv pluto /usr/local/bin/
        rm pluto_linux_amd64.tar.gz
    fi
    echo "  ✅ pluto installed"
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────────────
echo "═══════════════════════════════════════════════════════════════════"
echo "✅ All validation tools installed!"
echo ""
echo "Available tools:"
echo "  kubeval     - Validate against Kubernetes schemas"
echo "  kube-linter - Check best practices"
echo "  kubeconform - Fast schema validation"
echo "  pluto       - Detect deprecated APIs"
echo ""
echo "Usage examples:"
echo "  kubeval deployment.yaml"
echo "  kube-linter lint deployment.yaml"
echo "  kubeconform deployment.yaml"
echo "  pluto detect-files -d deployment.yaml"
echo ""
echo "Or use the validate.sh script for all-in-one validation:"
echo "  ./validate.sh deployment.yaml"

