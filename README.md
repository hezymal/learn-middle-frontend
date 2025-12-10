# Learn middle frontend

## NodeJS - кодирование

### 1. Создание приложения

```sh
# создание папки
mkdir learn-middle-frontend
cd learn-middle-frontend

# инициализация NPM-пакет
npm init -y

# создать в редакторе файл src/index.js, и скопипастить внутрь код
const { createServer } = require("http");

const server = createServer((req, res) => {
    res.writeHead(200, { "Content-Type": "text/plain" });
    res.end("Hello World!\n");
});

server.listen(3000, "127.0.0.1", () => {
    console.log("Listening on http://127.0.0.1:3000");
});

# это HTTP-приложение, который слушает локальный IP-адрес "127.0.0.1" и порт "3000"
# взято отсюда: https://nodejs.org/en, переписан импорт
```

### 2. Запуск приложения

```sh
# добавить в package.json скрипт запуска приложения
"scripts": {
    "start": "node ./src/index.js"
}

# запустить приложение
npm run start

# должно вывести в консоли: "Listening on 127.0.0.1:3000"
# если открыть http://127.0.0.1:3000 в браузере выйдет текст "Hello, World!"
# если выйдет закрываем приложение через CTRL+C
```

### 3. Ссылки

-   Команда "npm init": https://docs.npmjs.com/cli/v8/commands/npm-init
-   Документация пакета "http": https://nodejs.org/docs/latest/api/http.html
-   Про скрипты npm: https://docs.npmjs.com/cli/v8/using-npm/scripts
-   Хороший туториал: https://vc.ru/dev/418917-krupnyi-gaid-po-webpack

## Webpack - сборка

### 1. Написать webpack.config.js:

```sh
# устанавливаем webpack
npm i webpack webpack-cli --save-dev

# создаем файл webpack.config.js с содержимым
const path = require("path");

module.exports = {
    mode: "production",
    entry: "./src/index.js",
    output: {
        filename: "main.js",
        path: path.resolve(__dirname, "dist"),
    },
    target: "node",
};
```

### 2. Собрать и запустить приложение

```sh
# добавляем скрипт сборки, и меняем скрипт запуска на "./dist/main.js" в package.json
"scripts": {
    "build": "webpack",
    "start": "node ./dist/main.js"
}

# запускаем скрипт сборки
npm run build

# запускаем собранное приложение
npm run start
```

### 3. Ссылки

-   Минимальный конфиг webpack-а: https://webpack.js.org/guides/getting-started/
-   Про конфиг mode: https://webpack.js.org/concepts/#mode
-   Про конфиг target: https://webpack.js.org/configuration/target/#target

## Docker - контейнеризация

### 1. Написать Dockerfile

```sh
# создаем файл с название Dockerfile, с содержимым:

# OS Alpine + установленным NodeJS v20
FROM node:20.19.6-alpine

# устанавливаем рабочую папку
WORKDIR /app

# копируем внутрь образа исходники
COPY ./package.json ./package.json
COPY ./package-lock.json ./package-lock.json
COPY ./src ./src
COPY ./webpack.config.js ./webpack.config.js

# устанавливаем зависимости
RUN npm i

# собираем приложение
RUN npm run build

# запускаем приложение
CMD ["npm", "run", "start"]
```

### 2. Создать Docker-образ

```sh
# перед созданием образа мы должны начать слушать все IP-адреса, сейчас приложение слушает только 127.0.0.1
# меняем в коде src/index.js "127.0.0.1" на "0.0.0.0"
server.listen(3000, "0.0.0.0", () => {
    console.log("Listening on 0.0.0.0:3000");
});

# собираем образ командой
docker build --tag learn-middle-frontend-app .

# через флаг --tag указали название образа "learn-middle-frontend-app"
# через точку в конце указываем с какой папки нужно брать Dockerfile, точка === текущая папка

# проверяем образ в Docker-е создался или нет
docker image ls

# выведится список образов, среди них будет собранный "learn-middle-frontend-app"
```

### 3. Поднять Docker-контейнер

```sh
# создаем и запускам контейнер командой
docker run --name learn-middle-frontend-app -p 3000:3000 -d learn-middle-frontend-app

# через --name указываем название контейнера learn-middle-frontend-app
# через -d указываем название образа на основе которого создаем контейнер
# через -p указываем порты которые будут доступны из вне контейнера

# проверяем контейнер создался или нет
docker ps

# если все ОК, то в списке будет контейнер с названием "learn-middle-frontend-app"
# открываем в браузере ссылку: http://127.0.0.1:3000

# останавливаем контейнер, чтобы не мешалось
docker stop learn-middle-frontend-app
```

### 4. Ссылки

-   Хороший туториал: https://selectel.ru/blog/what-is-docker/
-   Docker-образ NodeJS: https://hub.docker.com/_/node
-   Документация Dockerfile: https://docs.docker.com/reference/dockerfile/
-   Документация по командам Docker-а: https://docs.docker.com/reference/cli/docker/

## Kubernetes - кластеризация

### 1. Установить minikube

```sh
# скачиваем minikube
$ProgressPreference = 'SilentlyContinue'; Invoke-WebRequest -OutFile 'D:\projects\learn-middle-frontend\minikube\minikube.exe' -Uri 'https://github.com/kubernetes/minikube/releases/latest/download/minikube-windows-amd64.exe' -UseBasicParsing

# добавляем в PATH (запускаем с правами администратора)
$oldPath = [Environment]::GetEnvironmentVariable('Path', [EnvironmentVariableTarget]::Machine)
if ($oldPath.Split(';') -inotcontains 'D:\projects\learn-middle-frontend\minikube'){
  [Environment]::SetEnvironmentVariable('Path', $('{0};D:\projects\learn-middle-frontend\minikube' -f $oldPath), [EnvironmentVariableTarget]::Machine)
}

# перезапускаем консоль, чтобы обновить PATH

# запускаем кластер Kubernetes, скачаются Docker-образы minikube
minikube start
```

### 2. Установить kubectl

```sh
# скачиваем kubectl
curl.exe -LO "https://dl.k8s.io/release/v1.34.0/bin/windows/amd64/kubectl.exe"

# перемещаем kubectl в папку minikube, чтобы он добавился в PATH
move kubectl.exe ./minikube/kubectl.exe

# перезапускаем консоль, чтобы обновить PATH

# проверяем kubectl и ранее запущенный кластер, должен вернуть запущенные Pod-ы
kubectl get pods -A
```

### 3. Написать Deployment и Service

```sh
# создаем папку k8s
mkdir k8s

# создаем файл deployment.yml с таким содержимым
apiVersion: apps/v1
kind: Deployment
metadata:
    name: learn-middle-frontend-app-deployment
spec:
    selector:
        matchLabels:
            app: learn-middle-frontend-app
    replicas: 2 # говорим что нужно два инстанса/Pod-а
    template:
        metadata:
            labels:
                app: learn-middle-frontend-app
        spec:
            containers:
                - name: learn-middle-frontend-app
                  image: learn-middle-frontend-app:latest
                  ports:
                      - containerPort: 3000
                  imagePullPolicy: IfNotPresent

# создаем файл service.yml с таким содержимым
apiVersion: v1
kind: Service
metadata:
    name: learn-middle-frontend-app-service
spec:
    type: NodePort
    selector:
        app: learn-middle-frontend-app
    ports:
        - protocol: TCP
          port: 3000
          targetPort: 3000
```

### 4. Поднять Pod

```sh
# настраиваем Docker CLI таким образом, чтобы он ссылался на хост-докера внутри minikube
minikube docker-env

# после запуска "minikube docker-env" напишет переменные окружения которые нужно настроить, нужно все скопировать и ввести в терминал
# например
$Env:DOCKER_TLS_VERIFY = "1"
$Env:DOCKER_HOST = "tcp://127.0.0.1:32222"
$Env:DOCKER_CERT_PATH = "C:\Users\hezym\.minikube\certs"
$Env:MINIKUBE_ACTIVE_DOCKERD = "minikube"

# пересобираем образ в настроенный регистри (возможно тут другой порт, порт был указан при установке аддона регистри)
docker build --tag learn-middle-frontend-app .

# применяем Deployment, должно вернуться сообщение "learn-middle-frontend-app-deployment created"
kubectl apply -f ./k8s/deployment.yml

# проверяем Deployment запущен или нет, в списке должно быть "learn-middle-frontend-app-deployment"
kubectl get deployments

# применяем Service, должно вернуться сообщение "learn-middle-frontend-app-service created"
kubectl apply -f ./k8s/service.yml

# проверяем Service запущен или нет, в списке должно быть "learn-middle-frontend-app-service"
kubectl get services

# открываем туннель на Service
minikube service learn-middle-frontend-app-service --url
```

### 5. Ссылки

-   Инструкция по установке minikube: https://minikube.sigs.k8s.io/docs/start/
-   Инструкция по установке kubectl: https://kubernetes.io/docs/tasks/tools/
-   Команды minikube: https://minikube.sigs.k8s.io/docs/commands/
-   Команды kubectl: https://kubernetes.io/docs/reference/kubectl/generated/
-   Про "minikube service": https://minikube.sigs.k8s.io/docs/handbook/accessing/
-   Про "minikube docker-env": https://minikube.sigs.k8s.io/docs/handbook/pushing/
-   Хорошее руководство по Kubernetes: https://cloud.ru/blog/chto-takoye-kubernetes-deployment

## GitLab - автоматизация

### 1. Установка GitLab

### Ссылки

-   Инструкция по установке GitLab как Docker-контейнер: https://docs.gitlab.com/install/docker/installation/
