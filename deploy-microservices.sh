#!/bin/bash
set -e

# -----------------------------
# 1. Start Minikube
# -----------------------------
echo "[STEP 1] Starting Minikube..."
minikube start --driver=docker --cpus=2 --memory=8192

# Ensure correct context
kubectl config use-context minikube
kubectl cluster-info

# Enable ingress addon
echo "[STEP 2] Enabling ingress..."
minikube addons enable ingress

# -----------------------------
# 2. Create namespace
# -----------------------------
echo "[STEP 3] Creating namespace micro-lab..."
kubectl create namespace micro-lab || true
kubectl config set-context --current --namespace=micro-lab

# -----------------------------
# 3. Deploy microservices
# -----------------------------
echo "[STEP 4] Applying deployment files..."
kubectl apply -f users-deploy.yaml
kubectl apply -f catalog-deploy.yaml
kubectl apply -f orders-deploy.yaml
kubectl apply -f gateway-ingress.yaml

# -----------------------------
# 4. Verify resources
# -----------------------------
echo "[STEP 5] Verifying resources..."
kubectl get pods
kubectl get svc
kubectl get ingress

# -----------------------------
# 5. Setup hosts entry
# -----------------------------
MINIKUBE_IP=$(minikube ip)
echo "[STEP 6] Minikube IP is $MINIKUBE_IP"
echo "Add the following line to your /etc/hosts (Linux/macOS)"
echo "Or to C:\\Windows\\System32\\drivers\\etc\\hosts (Windows):"
echo ""
echo "    $MINIKUBE_IP micro.local"
echo ""

# -----------------------------
# 6. Test with curl
# -----------------------------
echo "[STEP 7] Testing endpoints (need hosts entry set)..."
curl -s http://micro.local/users || echo ">> Please update /etc/hosts first"
curl -s http://micro.local/catalog || true
curl -s http://micro.local/orders || true

# -----------------------------
# 7. Scale catalog service
# -----------------------------
echo "[STEP 8] Scaling catalog service to 3 replicas..."
kubectl scale deploy catalog-deploy --replicas=3
kubectl get pods -l app=catalog

echo "[DONE] Deployment complete. Try curl http://micro.local/{users|catalog|orders}"
