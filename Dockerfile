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

# открываем порты
EXPOSE 3000

# запускаем приложение
CMD ["npm", "run", "start"]
