# FinPay Platform Helm Chart

Production-ready Helm chart for deploying FinPay payment platform on Kubernetes.

## Architecture

This chart deploys:
- **Payment API**: REST API for payment processing (3-10 replicas)
- **Payment Worker**: Background job processor (2-8 replicas)
- **Redis**: Message queue and cache (StatefulSet with persistent storage)

## Prerequisites

- Kubernetes 1.28+
- Helm 3.13+
- Azure Kubernetes Service (AKS)
- Azure Container Registry (ACR)
- Azure PostgreSQL Flexible Server

## Installation

### 1. Add ACR credentials (if using private registry)
```bash
kubectl create secret docker-registry acr-secret \
  --namespace finpay-production \
  --docker-server=finpayacrfilip.azurecr.io \
  --docker-username=<acr-username> \
  --docker-password=<acr-password>
```

### 2. Create secrets
```bash
# Create database connection secret
kubectl create secret generic finpay-platform-secret \
  --namespace finpay-production \
  --from-literal=DATABASE_URL='postgresql://user:pass@host:5432/finpaydb?sslmode=require'
```

### 3. Install chart - Development
```bash
helm install finpay-platform ./helm/finpay-platform \
  --namespace finpay-dev \
  --create-namespace \
  --values ./helm/finpay-platform/values-dev.yaml
```

### 4. Install chart - Production
```bash
helm install finpay-platform ./helm/finpay-platform \
  --namespace finpay-production \
  --create-namespace \
  --values ./helm/finpay-platform/values-prod.yaml
```

## Configuration

### Key Values

| Parameter | Description | Default |
|-----------|-------------|---------|
| `global.namespace` | Kubernetes namespace | `finpay-production` |
| `global.environment` | Environment name | `production` |
| `image.registry` | Container registry | `finpayacrfilip.azurecr.io` |
| `image.tag` | Image tag | `latest` |
| `paymentApi.replicaCount` | API replicas | `3` |
| `paymentApi.autoscaling.minReplicas` | Min API replicas | `3` |
| `paymentApi.autoscaling.maxReplicas` | Max API replicas | `10` |
| `paymentWorker.replicaCount` | Worker replicas | `2` |
| `redis.persistence.size` | Redis storage | `10Gi` |

### Environments

- **Development**: `values-dev.yaml` - Lower resources, debug logging
- **Production**: `values-prod.yaml` - Full HA, info logging

## Upgrading
```bash
# Development
helm upgrade finpay-platform ./helm/finpay-platform \
  --namespace finpay-dev \
  --values ./helm/finpay-platform/values-dev.yaml

# Production
helm upgrade finpay-platform ./helm/finpay-platform \
  --namespace finpay-production \
  --values ./helm/finpay-platform/values-prod.yaml
```

## Rollback
```bash
# List releases
helm history finpay-platform -n finpay-production

# Rollback to previous version
helm rollback finpay-platform -n finpay-production

# Rollback to specific revision
helm rollback finpay-platform 3 -n finpay-production
```

## Uninstall
```bash
helm uninstall finpay-platform -n finpay-production
```

## Testing

### 1. Validate chart
```bash
helm lint ./helm/finpay-platform
```

### 2. Dry-run install
```bash
helm install finpay-platform ./helm/finpay-platform \
  --namespace finpay-production \
  --values ./helm/finpay-platform/values-prod.yaml \
  --dry-run --debug
```

### 3. Template rendering
```bash
helm template finpay-platform ./helm/finpay-platform \
  --namespace finpay-production \
  --values ./helm/finpay-platform/values-prod.yaml \
  > rendered-manifests.yaml
```

## Monitoring

All pods expose Prometheus metrics:
- Payment API: `:8080/metrics`
- Payment Worker: `:9090/metrics`

## Security Features

- ✅ Network Policies (Calico)
- ✅ Pod Security Context (non-root)
- ✅ Resource Limits
- ✅ PodDisruptionBudgets
- ✅ Health Probes
- ✅ Secret management via Kubernetes Secrets

## High Availability

- ✅ Multi-replica deployments
- ✅ Horizontal Pod Autoscaling (HPA)
- ✅ PodDisruptionBudgets (PDB)
- ✅ RollingUpdate strategy (zero downtime)
- ✅ Readiness/Liveness probes

## Troubleshooting

### Check pods
```bash
kubectl get pods -n finpay-production
kubectl describe pod <pod-name> -n finpay-production
kubectl logs <pod-name> -n finpay-production
```

### Check HPA
```bash
kubectl get hpa -n finpay-production
kubectl describe hpa payment-api-hpa -n finpay-production
```

### Check NetworkPolicies
```bash
kubectl get networkpolicies -n finpay-production
kubectl describe networkpolicy payment-api-netpol -n finpay-production
```

## Author

Filip Jaworski - Cloud Academy DevOps Student