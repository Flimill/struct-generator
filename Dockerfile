FROM node:20-alpine

WORKDIR /app

# Копируем манифесты зависимостей первыми (для кэширования)
COPY package*.json ./

# Устанавливаем зависимости
RUN npm ci

# Копируем исходный код
COPY . .

# Компилируем TypeScript
RUN npm run compile

# Создаём папку для артефактов с полными правами
RUN mkdir -p /out && chmod 777 /out

# Упаковываем расширение (только валидный флаг)
# vsce создаст файл с именем из package.json, например struct-generator-0.0.1.vsix
RUN npx @vscode/vsce package --allow-missing-repository && \
    find . -maxdepth 1 -name "*.vsix" -exec mv {} /out/my-extension.vsix \;

CMD ["echo", "✅ Build complete. Artifact: /out/my-extension.vsix"]