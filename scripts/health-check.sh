#!/bin/bash
NAMESPACE=${1:-development}
echo "Checking health of webapp in $NAMESPACE namespace..."
kubectl get pods -l app=webapp -n $NAMESPACE
kubectl logs -l app=webapp -n $NAMESPACE --tail=10