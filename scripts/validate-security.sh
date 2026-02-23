#!/bin/bash

# Security validation script for Azure SaaS Infrastructure Foundation
# Usage: ./scripts/validate-security.sh <environment>

set -e

ENVIRONMENT=${1:-dev}
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_DIR="${BASE_DIR}/environments/${ENVIRONMENT}"
TFVARS_FILE="${ENV_DIR}/terraform.tfvars"

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo "🔒 Security Validation for Environment: ${ENVIRONMENT}"
echo "================================================="
echo ""

# Check if terraform.tfvars exists
if [[ ! -f "${TFVARS_FILE}" ]]; then
    echo -e "${RED}❌ terraform.tfvars not found in ${ENV_DIR}${NC}"
    echo "   Copy from terraform.tfvars.example and configure"
    exit 1
fi

echo "✅ Configuration file found: ${TFVARS_FILE}"
echo ""

# Initialize security score
SECURITY_SCORE=0
TOTAL_CHECKS=8

echo "🔍 Running security checks..."
echo ""

# 1. Check SSH CIDR restrictions
echo "1. SSH Access Restrictions:"
if grep -q 'allowed_ssh_cidrs.*=.*\[.*"0\.0\.0\.0/0"' "${TFVARS_FILE}"; then
    echo -e "   ${RED}❌ SSH allows access from anywhere (0.0.0.0/0)${NC}"
    echo "   ${YELLOW}⚠️  SECURITY RISK: Restrict SSH to specific IP ranges${NC}"
    echo "   Example: allowed_ssh_cidrs = [\"203.0.113.0/24\"]"
else
    echo -e "   ${GREEN}✅ SSH access restricted to specific CIDRs${NC}"
    SECURITY_SCORE=$((SECURITY_SCORE + 1))
fi
echo ""

# 2. Check password usage in production
echo "2. Authentication Method:"
if [[ "${ENVIRONMENT}" == "prod" ]]; then
    if grep -q '^admin_password.*=' "${TFVARS_FILE}"; then
        echo -e "   ${RED}❌ Password authentication configured in production${NC}"
        echo "   ${YELLOW}⚠️  PRODUCTION RISK: Use SSH keys only in production${NC}"
        echo "   Set: ssh_public_key = \"ssh-rsa AAAA...\" and remove admin_password"
    else
        echo -e "   ${GREEN}✅ No password authentication in production${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
    fi
else
    if grep -q '^admin_password.*=' "${TFVARS_FILE}"; then
        echo -e "   ${YELLOW}⚠️  Password authentication enabled (acceptable for ${ENVIRONMENT})${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
    else
        echo -e "   ${GREEN}✅ SSH key authentication configured${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
    fi
fi
echo ""

# 3. Check for weak passwords
echo "3. Password Strength:"
if grep -q '^admin_password.*=' "${TFVARS_FILE}"; then
    PASSWORD=$(grep '^admin_password.*=' "${TFVARS_FILE}" | cut -d'=' -f2 | tr -d ' "')
    if [[ ${#PASSWORD} -lt 12 ]]; then
        echo -e "   ${RED}❌ Password is too short (< 12 characters)${NC}"
    elif [[ ! "$PASSWORD" =~ [0-9] ]] || [[ ! "$PASSWORD" =~ [A-Z] ]] || [[ ! "$PASSWORD" =~ [a-z] ]] || [[ ! "$PASSWORD" =~ [^a-zA-Z0-9] ]]; then
        echo -e "   ${YELLOW}⚠️  Password should include uppercase, lowercase, numbers, and symbols${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
    else
        echo -e "   ${GREEN}✅ Password meets complexity requirements${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
    fi
else
    echo -e "   ${GREEN}✅ No password configured (SSH keys used)${NC}"
    SECURITY_SCORE=$((SECURITY_SCORE + 1))
fi
echo ""

# 4. Check VM size for environment
echo "4. Resource Sizing:"
VM_SIZE=$(grep '^vm_size.*=' "${TFVARS_FILE}" | cut -d'=' -f2 | tr -d ' "' || echo "")
case "$ENVIRONMENT" in
    "dev")
        if [[ "$VM_SIZE" == *"B1s"* ]] || [[ "$VM_SIZE" == *"B2s"* ]]; then
            echo -e "   ${GREEN}✅ Appropriate VM size for development: ${VM_SIZE}${NC}"
            SECURITY_SCORE=$((SECURITY_SCORE + 1))
        else
            echo -e "   ${YELLOW}⚠️  Consider smaller VM size for development: ${VM_SIZE}${NC}"
            SECURITY_SCORE=$((SECURITY_SCORE + 1))
        fi
        ;;
    "prod")
        if [[ "$VM_SIZE" == *"B1s"* ]]; then
            echo -e "   ${YELLOW}⚠️  Small VM size for production: ${VM_SIZE}${NC}"
        else
            echo -e "   ${GREEN}✅ Appropriate VM size for production: ${VM_SIZE}${NC}"
            SECURITY_SCORE=$((SECURITY_SCORE + 1))
        fi
        ;;
    *)
        echo -e "   ${GREEN}✅ VM size configured: ${VM_SIZE}${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
        ;;
esac
echo ""

# 5. Check storage type for production
echo "5. Storage Security:"
STORAGE_TYPE=$(grep '^storage_type.*=' "${TFVARS_FILE}" | cut -d'=' -f2 | tr -d ' "' || echo "Standard_LRS")
if [[ "${ENVIRONMENT}" == "prod" ]]; then
    if [[ "$STORAGE_TYPE" == *"Premium"* ]]; then
        echo -e "   ${GREEN}✅ Premium storage for production: ${STORAGE_TYPE}${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
    else
        echo -e "   ${YELLOW}⚠️  Consider Premium storage for production performance${NC}"
        SECURITY_SCORE=$((SECURITY_SCORE + 1))
    fi
else
    echo -e "   ${GREEN}✅ Storage type: ${STORAGE_TYPE}${NC}"
    SECURITY_SCORE=$((SECURITY_SCORE + 1))
fi
echo ""

# 6. Check tags for governance
echo "6. Resource Governance:"
if grep -q 'common_tags.*=' "${TFVARS_FILE}"; then
    echo -e "   ${GREEN}✅ Resource tags configured for governance${NC}"
    SECURITY_SCORE=$((SECURITY_SCORE + 1))
else
    echo -e "   ${YELLOW}⚠️  No resource tags found - consider adding for governance${NC}"
fi
echo ""

# 7. Check subscription ID format
echo "7. Configuration Validation:"
SUBSCRIPTION_ID=$(grep '^subscription_id.*=' "${TFVARS_FILE}" | cut -d'=' -f2 | tr -d ' "')
if [[ "$SUBSCRIPTION_ID" =~ ^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$ ]]; then
    echo -e "   ${GREEN}✅ Valid Azure subscription ID format${NC}"
    SECURITY_SCORE=$((SECURITY_SCORE + 1))
else
    echo -e "   ${RED}❌ Invalid Azure subscription ID format${NC}"
fi
echo ""

# 8. Check for example values
echo "8. Configuration Completeness:"
if grep -q 'your-.*-id\\|your-company\\|example\\|changeme' "${TFVARS_FILE}"; then
    echo -e "   ${RED}❌ Example/placeholder values found in configuration${NC}"
    echo -e "   ${YELLOW}⚠️  Replace all placeholder values with actual configuration${NC}"
else
    echo -e "   ${GREEN}✅ No placeholder values detected${NC}"
    SECURITY_SCORE=$((SECURITY_SCORE + 1))
fi
echo ""

# Security recommendations based on environment
echo "📋 Environment-Specific Recommendations:"
echo "======================================="
case "$ENVIRONMENT" in
    "dev")
        echo "• Password authentication is acceptable for development"
        echo "• SSH can be restricted to office IP ranges" 
        echo "• Standard storage is cost-effective for dev work"
        echo "• Consider implementing SSH keys before staging"
        ;;
    "staging")
        echo "• Start implementing SSH key authentication"
        echo "• Restrict SSH to VPN/office ranges only"
        echo "• Test production security configurations here"
        echo "• Validate SSL/TLS certificate setup"
        ;;
    "prod")
        echo "• SSH keys ONLY - no password authentication"
        echo "• Minimum CIDR ranges for SSH (bastion/admin IPs only)"
        echo "• Premium storage for performance and availability"
        echo "• All secrets in Key Vault, not configuration files"
        echo "• Monitor and alert on all security events"
        ;;
esac
echo ""

# Calculate percentage and provide final assessment
PERCENTAGE=$(( (SECURITY_SCORE * 100) / TOTAL_CHECKS ))
echo "🏆 Security Score: ${SECURITY_SCORE}/${TOTAL_CHECKS} (${PERCENTAGE}%)"

if [[ $PERCENTAGE -ge 90 ]]; then
    echo -e "   ${GREEN}🛡️  Excellent security configuration!${NC}"
    EXIT_CODE=0
elif [[ $PERCENTAGE -ge 75 ]]; then
    echo -e "   ${GREEN}✅ Good security configuration${NC}"
    echo -e "   ${YELLOW}💡 Review warnings above for improvement${NC}"
    EXIT_CODE=0
elif [[ $PERCENTAGE -ge 60 ]]; then
    echo -e "   ${YELLOW}⚠️  Adequate security - improvements recommended${NC}"
    EXIT_CODE=1
else
    echo -e "   ${RED}🚨 Security configuration needs significant improvement${NC}"
    EXIT_CODE=2
fi

echo ""
echo "Next steps:"
echo "1. Address any ❌ failures above"
echo "2. Consider ⚠️  warnings for your environment"
echo "3. Run: terraform plan (review changes)"
echo "4. Run: terraform apply (deploy with security updates)"
echo ""

exit $EXIT_CODE