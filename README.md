# Azure SaaS Infrastructure Foundation

> Terraform modules for rapid Azure deployment of secure, scalable SaaS applications

[![Terraform](https://img.shields.io/badge/terraform-1.5+-blue.svg)](https://terraform.io)
[![Azure](https://img.shields.io/badge/azure-supported-blue.svg)](https://azure.microsoft.com)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

## Value Proposition

This repository provides a **minimal, production-ready Azure infrastructure pattern** specifically designed for SaaS companies that need:

- **Rapid deployment** without infrastructure complexity
- **Security-first approach** with minimal attack surface  
- **Cost-optimized** resource allocation for small-medium workloads
- **Reproducible environments** across development lifecycle
- **Clear separation** of network, security, and compute concerns


## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                  Internet                           │
└─────────────────────┬───────────────────────────────┘
                      │
                ┌─────▼─────┐
                │    NSG    │
                └─────┬─────┘
                      │
                ┌─────▼─────┐
                │ Public IP │
                └─────┬─────┘
                      │
    ┌─────────────────▼─────────────────┐
    │          Virtual Network          │
    │    ┌─────────────────────────┐   │
    │    │    Application Subnet   │   │
    │    │  ┌─────────────────┐   │   │
    │    │  │   Linux VM      │   │   │
    │    │  │   (Web App +    │   │   │
    │    │  │    Nginx)       │   │   │
    │    │  └─────────────────┘   │   │
    │    └─────────────────────────┘   │
    └─────────────────────────────────────┘
                      │
                ┌─────▼─────┐
                │ Key Vault │
                └───────────┘
```

## Infrastructure Components

| Component | Purpose | Configuration |
|-----------|---------|---------------|
| **Virtual Network** | Network isolation | `/24` CIDR with `/26` app subnet |
| **Network Security Group** | Traffic filtering | HTTPS (443), SSH (22) restricted |
| **Linux Virtual Machine** | Application runtime | Standard_B2s, Ubuntu 22.04 LTS |
| **Public IP** | Internet access | Static allocation, Standard SKU |
| **Key Vault** | Secret management | Certificates, connection strings |
| **Managed Identity** | Secure service access | VM authentication to Azure services |

## Security Considerations

### Network Security
- **Zero Trust approach**: Default deny, explicit allow rules
- **SSH access**: Restricted to specific IP ranges (configure in `terraform.tfvars`)
- **HTTPS enforcement**: HTTP automatically redirects to HTTPS
- **Subnet isolation**: Application tier separated from potential future data tier

### Secret Management
- **Azure Key Vault**: All sensitive configuration stored securely
- **Managed Identity**: VM accesses Key Vault without stored credentials
- **Certificate automation**: Let's Encrypt integration for SSL/TLS

### Compliance Readiness
- **Tagging strategy**: Resource governance and cost allocation
- **Activity logging**: All infrastructure changes tracked
- **Backup configuration**: VM disk snapshots automated

## Quick Start

### Prerequisites
```bash
# Required tools
terraform >= 1.5.0
azure-cli >= 2.45.0

# Azure authentication
az login
az account set --subscription="your-subscription-id"
```

### Environment Setup
```bash
# Clone and configure
git clone https://github.com/fernandoalvear21/azure-saas-infrastructure-foundation
cd azure-saas-infrastructure-foundation

# Copy and configure environment
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
# Edit terraform.tfvars with your values

# Initialize and deploy
cd environments/dev
terraform init -backend-config=backend.conf
terraform plan
terraform apply
```

### Environment Configuration

#### Required Variables
```hcl
# environments/dev/terraform.tfvars
subscription_id     = "your-azure-subscription-id"
location           = "East US"
environment        = "dev"
project_name       = "your-saas-app"
admin_username     = "azureuser"
admin_password     = "SecurePassword123!"  # Dev/staging only
allowed_ssh_cidrs  = ["203.0.113.0/24"]    # Your office IP range
```

#### Optional Customization
```hcl
vm_size            = "Standard_B2s"      # Scale up for production
storage_type       = "Premium_LRS"      # SSD performance
application_port   = 3000               # Custom app port
ssh_public_key     = "ssh-rsa AAAA..."  # Production SSH access
```

## Project Structure

```
├── environments/           # Environment-specific configurations
│   ├── dev/
│   ├── staging/
│   └── prod/
├── modules/               # Reusable Terraform modules
│   ├── network/          # VNet, subnets, NSG rules
│   ├── security/         # Key Vault, certificates, NSG
│   │   └── keyvault/    # Key Vault submodule
│   └── vm/              # Virtual machines, managed identity
├── scripts/              # Automation and maintenance
│   ├── setup-backend.sh        # Backend storage setup
│   ├── validate-setup.sh       # Environment validation
│   └── validate-security.sh    # Security audit
└── docs/                 # Architecture decisions and runbooks
    ├── SECURITY.md       # Security implementation guide
    └── MULTI-ENVIRONMENT.md # Multi-env setup guide
```

## Design Decisions

### Why Virtual Machines over Container Services?
- **Cost optimization**: VMs provide better price/performance for small workloads
- **Flexibility**: Full OS control for custom application requirements  
- **Migration path**: Easy upgrade to AKS or Container Instances when scale demands it

### Why Module Separation?
- **Reusability**: Network module works across multiple application deployments
- **Security**: Clear boundaries prevent accidental cross-concern changes
- **Team autonomy**: Different teams can own different infrastructure layers

### Why This Specific Network Design?
- **Proven pattern**: Mirrors Azure Well-Architected Framework recommendations
- **Future-proof**: Easy to add database subnets, private endpoints
- **Cost-conscious**: Single-tier deployment minimizes network egress costs

## Operational Runbooks

### Daily Operations
- **Health monitoring**: `scripts/validate-setup.sh` validates all components
- **Security audit**: `scripts/validate-security.sh` checks configuration
- **Application health** : `https://[public-ip]/health` endpoint monitoring

### Scaling Operations  
- **Vertical scaling**: Modify `vm_size` in terraform.tfvars, apply changes
- **Horizontal scaling**: Add VM instances through `vm_count` parameter (future)
- **Load balancer**: Automatic addition when multiple VMs deployed

### Disaster Recovery
- **RTO target**: < 4 hours for complete environment rebuild
- **RPO target**: < 24 hours (daily snapshots)
- **Process**: `terraform destroy` + `terraform apply` with latest snapshots

## Limitations & Trade-offs

### Current Limitations
- **Single region deployment**: No built-in disaster recovery across regions
- **Basic monitoring**: Application-level observability requires additional setup  
- **Manual certificate setup**: Let's Encrypt automation requires one-time configuration
- **No CI/CD integration**: Terraform apply currently manual

### Conscious Trade-offs
- **Simplicity over features**: Intentionally minimal to reduce operational overhead
- **Cost over redundancy**: Single-VM deployment for cost optimization
- **Speed over governance**: Streamlined approval process for rapid iteration


## Why This Matters for Teams

### Business Impact
- **Time to market**: Deploy secure infrastructure in < 30 minutes
- **Cost predictability**: Clear resource allocation and tagging for budgets
- **Security confidence**: Industry-standard practices built-in from day one
- **Team productivity**: Developers focus on application code, not infrastructure

### Technical Benefits
- **Reproducible environments**: Identical dev/staging/production setups
- **Documentation as code**: Infrastructure changes tracked in version control
- **Disaster recovery**: Complete environment rebuild capability
- **Compliance readiness**: Audit trail and security controls pre-configured

## Security Validation

Run automated security checks to validate your configuration:

```bash
# Validate security configuration
./scripts/validate-security.sh dev

# Expected output: Security Score 85-100%
# 🏆 Security Score: 7/8 (87%) - ✅ Good security configuration
```

**Critical Security Features:**
- SSH access restricted to specific IP ranges
- HTTPS-only communication with security headers
- Azure Key Vault for secret management
- Network Security Group with minimal attack surface
- Automated security updates and intrusion detection

## Getting Help

### Quick Commands
```bash
# Setup new environment
./scripts/setup-backend.sh dev "East US" "subscription-id"

# Validate configuration
./scripts/validate-setup.sh dev
./scripts/validate-security.sh dev

# Deploy infrastructure
cd environments/dev && terraform apply

# Check application health
curl https://[public-ip]/health
```

### Common Issues
- **Backend setup fails**: Ensure Azure CLI is authenticated and subscription is active
- **SSH connection refused**: Check `allowed_ssh_cidrs` includes your IP address
- **Application not responding**: VM may still be initializing (wait 5-10 minutes)
- **Certificate errors**: Run `certbot --nginx` for SSL setup after deployment

---

**Created by falvear**  
*Enterprise-grade Azure infrastructure for growing SaaS companies*

**Need help adapting this for your specific requirements?** [Contact our team](mailto:fergabriel1104@gmail.com) for infrastructure consulting and implementation services.

---

## License

MIT License - see [LICENSE](LICENSE) for details.

Maintained as part of my Azure infrastructure consulting practice.