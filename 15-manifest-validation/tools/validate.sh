#!/bin/bash
# ═══════════════════════════════════════════════════════════════════
# Kubernetes Manifest Validator
# All-in-one validation script
# ═══════════════════════════════════════════════════════════════════

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check argument
if [ -z "$1" ]; then
    echo "Usage: ./validate.sh <manifest.yaml> [--strict]"
    echo ""
    echo "Options:"
    echo "  --strict   Fail on warnings (for CI/CD)"
    echo ""
    echo "Examples:"
    echo "  ./validate.sh deployment.yaml"
    echo "  ./validate.sh ./manifests/         # Validate all in directory"
    echo "  ./validate.sh deployment.yaml --strict"
    exit 1
fi

FILE=$1
STRICT=false
if [ "$2" == "--strict" ]; then
    STRICT=true
fi

echo ""
echo "═══════════════════════════════════════════════════════════════════"
echo -e "${BLUE}🔍 Validating: $FILE${NC}"
echo "═══════════════════════════════════════════════════════════════════"
echo ""

ERRORS=0
WARNINGS=0

# ─────────────────────────────────────────────────────────────────────
# Step 1: YAML Syntax Check
# ─────────────────────────────────────────────────────────────────────
echo -e "${BLUE}1️⃣  YAML Syntax Check${NC}"
echo "───────────────────────────────────────────────────────────────────"

if kubectl apply -f "$FILE" --dry-run=client -o yaml > /dev/null 2>&1; then
    echo -e "${GREEN}   ✅ YAML syntax valid${NC}"
else
    echo -e "${RED}   ❌ YAML syntax error!${NC}"
    kubectl apply -f "$FILE" --dry-run=client 2>&1 | head -20
    ERRORS=$((ERRORS + 1))
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# Step 2: Server-side Validation
# ─────────────────────────────────────────────────────────────────────
echo -e "${BLUE}2️⃣  Server-side Validation (kubectl --dry-run=server)${NC}"
echo "───────────────────────────────────────────────────────────────────"

if kubectl apply -f "$FILE" --dry-run=server > /dev/null 2>&1; then
    echo -e "${GREEN}   ✅ Server-side validation passed${NC}"
else
    echo -e "${RED}   ❌ Server-side validation failed!${NC}"
    kubectl apply -f "$FILE" --dry-run=server 2>&1 | head -20
    ERRORS=$((ERRORS + 1))
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# Step 3: Schema Validation (kubeval or kubeconform)
# ─────────────────────────────────────────────────────────────────────
echo -e "${BLUE}3️⃣  Schema Validation${NC}"
echo "───────────────────────────────────────────────────────────────────"

if command -v kubeconform &> /dev/null; then
    if kubeconform -summary "$FILE" 2>&1; then
        echo -e "${GREEN}   ✅ Schema validation passed (kubeconform)${NC}"
    else
        echo -e "${RED}   ❌ Schema validation failed!${NC}"
        ERRORS=$((ERRORS + 1))
    fi
elif command -v kubeval &> /dev/null; then
    if kubeval "$FILE" 2>&1; then
        echo -e "${GREEN}   ✅ Schema validation passed (kubeval)${NC}"
    else
        echo -e "${RED}   ❌ Schema validation failed!${NC}"
        ERRORS=$((ERRORS + 1))
    fi
else
    echo -e "${YELLOW}   ⚠️  No schema validator installed (kubeval/kubeconform)${NC}"
    echo "      Run: ./setup-validators.sh"
    WARNINGS=$((WARNINGS + 1))
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# Step 4: Best Practices (kube-linter)
# ─────────────────────────────────────────────────────────────────────
echo -e "${BLUE}4️⃣  Best Practices Check (kube-linter)${NC}"
echo "───────────────────────────────────────────────────────────────────"

if command -v kube-linter &> /dev/null; then
    LINT_OUTPUT=$(kube-linter lint "$FILE" 2>&1) || true
    LINT_ERRORS=$(echo "$LINT_OUTPUT" | grep -c "Error:" || true)
    LINT_WARNINGS=$(echo "$LINT_OUTPUT" | grep -c "Warning:" || true)
    
    if [ "$LINT_ERRORS" -gt 0 ]; then
        echo -e "${RED}   ❌ Found $LINT_ERRORS error(s)${NC}"
        echo "$LINT_OUTPUT" | grep "Error:" | head -10
        ERRORS=$((ERRORS + LINT_ERRORS))
    fi
    
    if [ "$LINT_WARNINGS" -gt 0 ]; then
        echo -e "${YELLOW}   ⚠️  Found $LINT_WARNINGS warning(s)${NC}"
        echo "$LINT_OUTPUT" | grep "Warning:" | head -10
        WARNINGS=$((WARNINGS + LINT_WARNINGS))
    fi
    
    if [ "$LINT_ERRORS" -eq 0 ] && [ "$LINT_WARNINGS" -eq 0 ]; then
        echo -e "${GREEN}   ✅ No issues found${NC}"
    fi
else
    echo -e "${YELLOW}   ⚠️  kube-linter not installed${NC}"
    echo "      Run: ./setup-validators.sh"
    WARNINGS=$((WARNINGS + 1))
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# Step 5: Deprecated API Check (pluto)
# ─────────────────────────────────────────────────────────────────────
echo -e "${BLUE}5️⃣  Deprecated API Check (pluto)${NC}"
echo "───────────────────────────────────────────────────────────────────"

if command -v pluto &> /dev/null; then
    PLUTO_OUTPUT=$(pluto detect-files -d "$FILE" 2>&1) || true
    
    if echo "$PLUTO_OUTPUT" | grep -q "DEPRECATED\|REMOVED"; then
        echo -e "${YELLOW}   ⚠️  Deprecated APIs found!${NC}"
        echo "$PLUTO_OUTPUT"
        WARNINGS=$((WARNINGS + 1))
    else
        echo -e "${GREEN}   ✅ No deprecated APIs found${NC}"
    fi
else
    echo -e "${YELLOW}   ⚠️  pluto not installed${NC}"
    echo "      Run: ./setup-validators.sh"
fi
echo ""

# ─────────────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────────────
echo "═══════════════════════════════════════════════════════════════════"
echo -e "${BLUE}📊 Validation Summary${NC}"
echo "═══════════════════════════════════════════════════════════════════"

if [ $ERRORS -gt 0 ]; then
    echo -e "${RED}   ❌ ERRORS: $ERRORS${NC}"
fi

if [ $WARNINGS -gt 0 ]; then
    echo -e "${YELLOW}   ⚠️  WARNINGS: $WARNINGS${NC}"
fi

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}   ✅ All checks passed!${NC}"
fi

echo ""

# Exit code
if [ $ERRORS -gt 0 ]; then
    echo -e "${RED}❌ Validation FAILED${NC}"
    exit 1
elif [ "$STRICT" = true ] && [ $WARNINGS -gt 0 ]; then
    echo -e "${YELLOW}❌ Validation FAILED (strict mode - warnings treated as errors)${NC}"
    exit 1
else
    echo -e "${GREEN}✅ Validation PASSED${NC}"
    exit 0
fi

