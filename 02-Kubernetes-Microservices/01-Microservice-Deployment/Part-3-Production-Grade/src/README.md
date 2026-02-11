# NGINX Microservice Helm Chart

Production-grade NGINX microservice deployment with Kubernetes and Helm.

## Features

- ✅ Isolated namespace deployment
- ✅ ConfigMap for nginx configuration
- ✅ Secret for Basic Auth
- ✅ Persistent storage (PVC)
- ✅ Resource limits and requests
- ✅ Liveness and Readiness probes
- ✅ Horizontal Pod Autoscaler (HPA)
- ✅ LoadBalancer Service
- ✅ Fully parameterized via values.yaml

## Prerequisites

- Kubernetes cluster (tested on Minikube)
- Helm 3.x
- kubectl

## Installation

### Add Helm repository
```bash
helm repo add nginx-microservice https://fiilipjaworski31.github.io/k8s-microservice-part3/
helm repo update
```

### Install the chart
```bash
helm install nginx-app nginx-microservice/nginx-app \
  --namespace nginx-app \
  --create-namespace
```

## Configuration

Key configuration parameters in `values.yaml`:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `replicaCount` | Number of replicas | `2` |
| `image.repository` | NGINX image repository | `nginx` |
| `image.tag` | NGINX image tag | `1.25.3` |
| `service.type` | Service type | `LoadBalancer` |
| `persistence.enabled` | Enable persistent storage | `true` |
| `persistence.size` | PVC size | `1Gi` |
| `autoscaling.enabled` | Enable HPA | `true` |
| `autoscaling.minReplicas` | Minimum replicas | `2` |
| `autoscaling.maxReplicas` | Maximum replicas | `5` |

## Testing

### Access the application
```bash
# Get LoadBalancer IP
kubectl get svc -n nginx-app

# Test with authentication
curl -u admin:secretpassword http://<EXTERNAL-IP>

# Test health endpoint (no auth required)
curl http://<EXTERNAL-IP>/health
```

### Default credentials

- Username: `admin`
- Password: `secretpassword`

## Uninstall
```bash
helm uninstall nginx-app -n nginx-app
kubectl delete namespace nginx-app
```

## Chart Structure
```
nginx-app/
├── Chart.yaml
├── values.yaml
└── templates/
    ├── configmap.yaml
    ├── secret.yaml
    ├── pvc.yaml
    ├── deployment.yaml
    ├── service.yaml
    ├── hpa.yaml
    └── _helpers.tpl
```

## Author

Filip - Cloud Academy DevOps Student
