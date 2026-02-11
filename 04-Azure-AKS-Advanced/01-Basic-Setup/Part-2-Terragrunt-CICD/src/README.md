# AKS Terragrunt Setup - Part 2

Minimal AKS cluster provisioning using Terragrunt with CI/CD pipeline.

## Project Structure
```
aks-terragrunt-part2/
├── terragrunt.hcl              # Root config with backend & provider
├── modules/
│   └── aks/                    # AKS module
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── versions.tf
├── live/
│   └── dev/
│       ├── terragrunt.hcl      # Dev environment config
│       └── aks/
│           └── terragrunt.hcl  # AKS instance config
├── .github/
│   └── workflows/
│       └── terraform.yml       # CI/CD pipeline
├── nginx-pod.yaml              # Test Pod manifest
└── README.md
```

## Prerequisites

- Terraform >= 1.5.0
- Terragrunt >= 0.55.0
- Azure CLI
- kubectl
- Azure Subscription with Contributor access

## Setup Backend Storage

Before running Terragrunt, create Azure Storage for Terraform state:
```bash
# Login to Azure
az login

# Create resource group
az group create --name rg-tfstate-aks --location westeurope

# Create storage account (name must be globally unique)
az storage account create \
  --name tfstateaksfilip001 \
  --resource-group rg-tfstate-aks \
  --location westeurope \
  --sku Standard_LRS \
  --encryption-services blob

# Create container
az storage container create \
  --name tfstate \
  --account-name tfstateaksfilip001
```

## Local Development

### Validate Configuration
```bash
cd live/dev/aks

# Format HCL files
terragrunt hclfmt

# Validate configuration
terragrunt validate

# Plan infrastructure
terragrunt plan
```

### Deploy Infrastructure (Manual - for testing only)
```bash
cd live/dev/aks

# Initialize
terragrunt init

# Apply changes
terragrunt apply
```

### Access AKS Cluster
```bash
# Get credentials
az aks get-credentials \
  --resource-group rg-aks-dev \
  --name aks-dev-cluster

# Verify connection
kubectl get nodes
kubectl cluster-info
```

### Deploy Test Pod
```bash
# Deploy nginx Pod
kubectl apply -f nginx-pod.yaml

# Check Pod status
kubectl get pods
kubectl describe pod nginx-test

# Test HTTP connection
kubectl port-forward nginx-test 8080:80

# In another terminal
curl http://localhost:8080
```

## CI/CD Pipeline

All infrastructure changes MUST go through GitHub Actions pipeline:

### Pull Request Flow
1. Create feature branch
2. Make changes
3. Push and create PR to main
4. Pipeline runs: fmt, validate, plan
5. Review plan output in PR artifacts

### Deployment Flow
1. Merge PR to main
2. Pipeline automatically runs: apply
3. Infrastructure provisioned

### GitHub Secrets Required
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`  
- `AZURE_SUBSCRIPTION_ID`

## Cleanup
```bash
cd live/dev/aks

# Delete Pod first
kubectl delete -f ../../../nginx-pod.yaml

# Destroy infrastructure
terragrunt destroy
```

## Tags

All resources are tagged with:
- `project`: aks-cluster
- `environment`: dev
- `managed_by`: terragrunt
- `owner`: filip

## Cost Estimation

- AKS Control Plane: Free
- 1x Standard_B2s node: ~$30/month
- Storage Account: ~$0.50/month
- **Total**: ~$31/month (~$1/day)

## Notes

- State locking prevents concurrent modifications
- Remote state in Azure Storage enables team collaboration
- OIDC authentication eliminates credential storage in GitHub
