#!/bin/bash
set -e
kubectl delete -f gateway-ingress.yaml || true
kubectl delete -f users-deploy.yaml || true
kubectl delete -f catalog-deploy.yaml || true
kubectl delete -f orders-deploy.yaml || true
kubectl delete namespace micro-lab || true
