#!/bin/bash
set -e

echo "Проверяем установлен ли Minikube..."
if ! command -v minikube &> /dev/null; then
    echo "Minikube не установлен. Установите Minikube:"
    echo "https://minikube.sigs.k8s.io/docs/start/"
    exit 1
fi

echo "Запускаем Minikube кластер..."
minikube start --driver=docker --cpus=2 --memory=4096

echo "Настраиваем локальный контекст..."
minikube update-context

echo "Проверяем статус..."
minikube status
kubectl config current-context
kubectl cluster-info

echo "Minikube готов к использованию!"