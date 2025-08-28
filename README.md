# Инструкция по запуску веб-приложения в Kubernetes

## Предварительные требования

Перед началом работы убедитесь, что у вас установлены следующие инструменты:

- [Docker](https://docs.docker.com/get-docker/)
- [Minikube](https://minikube.sigs.k8s.io/docs/start/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)

## Установка зависимостей

### Для macOS:
```bash
# Установка Homebrew (если не установлен)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Установка необходимых инструментов
brew install minikube kubectl docker
```

### Для Linux (Ubuntu/Debian):
```bash
# Установка Docker
sudo apt update
sudo apt install docker.io
sudo systemctl enable docker
sudo systemctl start docker
sudo usermod -aG docker $USER

# Установка kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Установка Minikube
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
```

После установки выполните команду:
```bash
newgrp docker  # Для применения изменений группы пользователей
```

## Запуск Minikube кластера

```bash
# Запуск Minikube с достаточными ресурсами
minikube start --driver=docker --cpus=2 --memory=4096

# Проверка статуса кластера
minikube status

# Настройка контекста kubectl
minikube update-context

# Проверка подключения к кластеру
kubectl cluster-info
```

## Развертывание приложения

1. Клонируйте репозиторий с конфигурациями:
```bash
git clone <ваш-репозиторий>
cd <директория-проекта>
```

2. Дайте права на выполнение скриптов:
```bash
chmod +x scripts/*.sh
```

3. Выполните развертывание:
```bash
# Развертывание в development окружении
./scripts/deploy.sh development

# Или для production окружения
./scripts/deploy.sh production
```

## Проверка развертывания

После успешного развертывания проверьте статус компонентов:

```bash
# Просмотр всех ресурсов в namespace development
kubectl get all -n development

# Просмотр статуса подов
kubectl get pods -n development

# Просмотр логов приложения
kubectl logs -n development deployment/webapp

# Просмотр сервиса
kubectl get service -n development

# Просмотр Horizontal Pod Autoscaler
kubectl get hpa -n development
```

## Доступ к приложению

Для доступа к приложению выполните:

```bash
# Получение URL для доступа к сервису
minikube service webapp-service -n development --url

# Или открытие в браузере
minikube service webapp-service -n development
```

Приложение будет доступно по URL, который вернет команда (обычно http://127.0.0.1:XXXXX).

## Остановка и очистка

```bash
# Остановка развертывания
kubectl delete -k k8s/overlays/development

# Остановка Minikube кластера
minikube stop

# Удаление Minikube кластера
minikube delete
```
# Task1
