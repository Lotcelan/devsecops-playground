# Kubernetes Manifests for DevSecOps Application

This directory contains Kubernetes manifests for deploying the DevSecOps application to Azure AKS.

## 📁 Files Overview

| File | Description |
|------|-------------|
| `namespace.yaml` | Creates the `devsecops-app` namespace |
| `backend-deployment.yaml` | Backend deployment + ClusterIP service |
| `frontend-deployment.yaml` | Frontend deployment + LoadBalancer service |
| `configmap.yaml` | Application configuration |
| `networkpolicy.yaml` | Network policies for secure communication |

## 🚀 Deployment Order

The manifests are applied in this order by Jenkins:

1. **Namespace** - Isolates the application
2. **ConfigMap** - Application configuration
3. **Backend** - API service (ClusterIP)
4. **Frontend** - Web service (LoadBalancer with public IP)
5. **NetworkPolicy** - Microsegmentation

## 🔧 Manual Deployment

If you want to deploy manually:

```bash
# Apply all manifests
kubectl apply -f k8s/

# Or apply in order
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml
kubectl apply -f k8s/networkpolicy.yaml
```

## 🔍 Verification

```bash
# Check all resources
kubectl get all -n devsecops-app

# Get LoadBalancer public IP
kubectl get svc frontend -n devsecops-app -o jsonpath='{.status.loadBalancer.ingress[0].ip}'

# Check pods status
kubectl get pods -n devsecops-app -w

# View logs
kubectl logs -n devsecops-app -l app=backend --tail=50
kubectl logs -n devsecops-app -l app=frontend --tail=50
```

## 🌐 Access the Application

Once deployed, get the public IP:

```bash
EXTERNAL_IP=$(kubectl get svc frontend -n devsecops-app -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "Application accessible at: http://$EXTERNAL_IP"
```

## 🔒 Security Features

- ✅ **Network Policies**: Restrict pod-to-pod communication
- ✅ **Non-root containers**: Runs as unprivileged user
- ✅ **Security contexts**: Capabilities dropped, no privilege escalation
- ✅ **Resource limits**: CPU and memory constraints
- ✅ **Health checks**: Liveness and readiness probes

## 🧹 Cleanup

```bash
# Delete all resources
kubectl delete namespace devsecops-app

# Or delete individually
kubectl delete -f k8s/
```

## 📝 Notes

- Images are pulled from ACR: `acrdevsecopse57eb042.azurecr.io`
- AKS has `AcrPull` role assigned via Terraform
- LoadBalancer provisioning can take 2-3 minutes
- Frontend communicates with backend via internal DNS: `http://backend:3000`
