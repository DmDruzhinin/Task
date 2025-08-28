#!/bin/bash
set -e

ENVIRONMENT=${1:-development}
OVERLAY_DIR="k8s/overlays/${ENVIRONMENT}"

check_kubectl() {
    if ! command -v kubectl &> /dev/null; then
        echo "Ошибка: kubectl не установлен"
        echo "Установите kubectl: https://kubernetes.io/docs/tasks/tools/"
        exit 1
    fi
}

check_cluster() {
    if ! kubectl cluster-info &> /dev/null; then
        echo "Не удается подключиться к Kubernetes кластеру"
        echo "Хотите запустить Minikube для локальной разработки? (y/n)"
        read -r response
        if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
            echo "Запуск Minikube..."
            ./scripts/init-minikube.sh
        else
            echo "Настройте доступ к Kubernetes кластеру вручную"
            exit 1
        fi
    fi
}

check_overlay_dir() {
    if [ ! -d "${OVERLAY_DIR}" ]; then
        echo "Ошибка: Директория окружения ${OVERLAY_DIR} не существует"
        echo "Доступные окружения:"
        find k8s/overlays -maxdepth 1 -type d | tail -n +2 | sed 's|k8s/overlays/||'
        exit 1
    fi
}

create_namespace() {
    local namespace=$1
    if ! kubectl get namespace "${namespace}" &> /dev/null; then
        echo "Создаем namespace ${namespace}..."
        kubectl create namespace "${namespace}"
    else
        echo "Namespace ${namespace} уже существует"
    fi
}

deploy() {
    echo "Развертывание в окружении ${ENVIRONMENT}..."
    
    create_namespace "${ENVIRONMENT}"
    
    kubectl apply -k "${OVERLAY_DIR}"
    
    echo "Развертывание завершено. Ожидание готовности подов..."
    
if kubectl rollout status deployment/webapp -n "${ENVIRONMENT}" --timeout=180s; then
        echo "Все поды успешно запущены!"
        
        echo "Текущий статус:"
        kubectl get pods -l app=webapp -n "${ENVIRONMENT}"
        
        if kubectl config current-context | grep -q "minikube"; then
            echo ""
            echo "Для доступа к приложению выполните:"
            echo "minikube service webapp-service -n ${ENVIRONMENT} --url"
        fi
    else
        echo "Предупреждение: не все поды перешли в состояние Ready"
        echo "Подробная информация:"
        kubectl describe pods -l app=webapp -n "${ENVIRONMENT}"
        kubectl get pods -l app=webapp -n "${ENVIRONMENT}"
    fi
}

check_kubectl
check_cluster
check_overlay_dir

deploy