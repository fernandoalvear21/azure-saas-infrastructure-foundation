# Multi-Environment Setup Instructions

This project now supports multiple environments (dev/staging/prod) with separate Terraform state management.

## Quick Setup

### 1. Setup Backend Storage (One-time per environment)

```bash
# For development environment
./scripts/setup-backend.sh dev "East US" "your-subscription-id"

# For staging environment  
./scripts/setup-backend.sh staging "East US" "your-subscription-id"

# For production environment
./scripts/setup-backend.sh prod "East US" "your-subscription-id"
```

### 2. Configure Environment Variables

```bash
# Navigate to desired environment
cd environments/dev

# Copy example configuration
cp terraform.tfvars.example terraform.tfvars
cp backend.conf.example backend.conf

# Edit terraform.tfvars with your values
vim terraform.tfvars
```

### 3. Initialize and Deploy

```bash
# Initialize with backend configuration
terraform init -backend-config=backend.conf

# Plan deployment
terraform plan

# Apply changes
terraform apply
```

## Environment Structure

```
environments/
├── dev/                    # Development environment
│   ├── terraform.tfvars   # Dev-specific variables
│   ├── backend.conf       # Dev state backend config
│   └── ...                # Symlinks to main tf files
├── staging/               # Staging environment
│   ├── terraform.tfvars   # Staging-specific variables
│   ├── backend.conf       # Staging state backend config
│   └── ...                # Symlinks to main tf files
└── prod/                  # Production environment
    ├── terraform.tfvars   # Production-specific variables
    ├── backend.conf       # Production state backend config
    └── ...                # Symlinks to main tf files
```

## Backend State Management

Each environment has its own:
- **Azure Storage Account** for Terraform state
- **Resource Group** for state resources
- **State file** (`env.terraform.tfstate`)

This ensures complete isolation between environments.

## Security Notes

- **Never commit `terraform.tfvars`** or `backend.conf` - they contain sensitive data
- Use **Azure Key Vault** for production secrets
- The setup script creates secure storage accounts with encryption

## Switching Between Environments

```bash
# Work on development
cd environments/dev
terraform plan

# Work on production  
cd environments/prod
terraform plan
```

Each environment maintains its own state and can be managed independently.