# AKS Private Cluster Setup - Part 3

##  Architecture Overview

Production-grade AKS private cluster with enterprise security patterns:

- **Private API Server**: Accessible only via private endpoint
- **Private Nodes**: No public IPs on any worker nodes
- **Custom VNet**: Multi-subnet design (system, workload, bastion, Azure Bastion)
- **NAT Gateway**: Controlled egress with User Defined Routing
- **Azure Bastion**: Secure management access without SSH exposure
- **Network Policies**: Azure CNI with network isolation

##  Repository Structure
```
.
 .github/workflows/
    terraform.yml          # CI/CD pipeline
 modules/
    networking/            # VNet, subnets, NAT, UDR, NSG
    aks/                   # AKS private cluster
    bastion/               # Bastion VM + Azure Bastion
 live/dev/
    resource_group.tf      # Resource group
    networking/            # Network live config
    aks/                   # AKS live config
    bastion/               # Bastion live config
 terragrunt.hcl             # Root config
 nginx-pod.yaml             # Test workload
 README.md
```

##  Deployment

### Prerequisites
- Azure subscription
- GitHub account with secrets configured
- SSH key for bastion: `~/.ssh/aks-bastion-key`

### Deploy via CI/CD
```bash
# 1. Create feature branch
git checkout -b feature/initial-deployment

# 2. Push changes
git push -u origin feature/initial-deployment

# 3. Create PR  triggers Plan
# 4. Review plan in Actions
# 5. Merge PR  triggers Apply
```

##  Access Cluster

### Via Azure Bastion
```bash
# 1. Connect via Azure Portal
# Go to VM: vm-bastion-aks  Connect  Bastion

# 2. Get AKS credentials (on bastion VM)
az aks get-credentials \
  --resource-group rg-aks-private-dev \
  --name aks-private-dev

# 3. Verify access
kubectl get nodes
```

##  Test Deployment
```bash
# Deploy test pod
kubectl apply -f nginx-pod.yaml

# Verify pod is running
kubectl get pods

# Test connectivity
kubectl port-forward nginx-test 8080:80
curl http://localhost:8080
```

##  Cleanup
```bash
cd live/dev
terragrunt run-all destroy
```

##  Security Features

 Private cluster (no public API endpoint)  
 No public IPs on nodes  
 OIDC authentication (no static secrets)  
 Network policies enabled  
 Azure Bastion for secure access  
 Centralized state with locking  

##  Costs

**Estimated monthly cost:** ~$150-180
- AKS nodes: ~$75 (1x Standard_D2s_v3)
- Azure Bastion: ~$140
- NAT Gateway: ~$5

**Optimization tips:**
- Use spot instances for dev
- Destroy when not in use
- Consider B-series VMs for bastion

---

**Author:** Filip Jaworski  
**Project:** Cloud Academy - AKS Private Cluster Part 3  
**Date:** February 2026
