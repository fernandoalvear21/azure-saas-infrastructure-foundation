#!/bin/bash

# Script to create Azure Storage Account for Terraform backend
# Usage: ./scripts/setup-backend.sh <environment> <location> <subscription_id>

set -e

ENVIRONMENT=${1:-dev}
LOCATION=${2:-"East US"}
SUBSCRIPTION_ID=${3}

if [ -z "$SUBSCRIPTION_ID" ]; then
    echo "Error: Subscription ID is required"
    echo "Usage: $0 <environment> <location> <subscription_id>"
    exit 1
fi

# Generate unique suffix for storage account
RANDOM_SUFFIX=$(openssl rand -hex 4)
RESOURCE_GROUP="rg-tfstate-${ENVIRONMENT}"
STORAGE_ACCOUNT="tfstate${ENVIRONMENT}${RANDOM_SUFFIX}"
CONTAINER_NAME="tfstate"

echo "Setting up Terraform backend for environment: ${ENVIRONMENT}"
echo "Location: ${LOCATION}"
echo "Subscription: ${SUBSCRIPTION_ID}"
echo "Resource Group: ${RESOURCE_GROUP}"
echo "Storage Account: ${STORAGE_ACCOUNT}"

# Set subscription
az account set --subscription="${SUBSCRIPTION_ID}"

# Create resource group
echo "Creating resource group..."
az group create \
  --name "${RESOURCE_GROUP}" \
  --location "${LOCATION}" \
  --tags Environment="${ENVIRONMENT}" Purpose="TerraformState"

# Create storage account
echo "Creating storage account..."
az storage account create \
  --resource-group "${RESOURCE_GROUP}" \
  --name "${STORAGE_ACCOUNT}" \
  --sku Standard_LRS \
  --encryption-services blob \
  --https-only true \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false

# Create container
echo "Creating storage container..."
az storage container create \
  --name "${CONTAINER_NAME}" \
  --account-name "${STORAGE_ACCOUNT}" \
  --auth-mode login

# Generate backend configuration file
BACKEND_CONFIG_FILE="environments/${ENVIRONMENT}/backend.conf"
echo "Generating backend configuration: ${BACKEND_CONFIG_FILE}"

cat > "${BACKEND_CONFIG_FILE}" <<EOF
resource_group_name  = "${RESOURCE_GROUP}"
storage_account_name = "${STORAGE_ACCOUNT}"
container_name      = "${CONTAINER_NAME}"
key                 = "${ENVIRONMENT}.terraform.tfstate"
EOF

echo ""
echo "✅ Backend setup complete!"
echo ""
echo "Next steps:"
echo "1. Review the backend configuration in: ${BACKEND_CONFIG_FILE}"
echo "2. Initialize Terraform with backend:"
echo "   cd environments/${ENVIRONMENT}"
echo "   terraform init -backend-config=backend.conf"
echo ""
echo "Backend configuration:"
cat "${BACKEND_CONFIG_FILE}"