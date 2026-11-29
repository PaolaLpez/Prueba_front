# Dockerfile para compilar y servir Flutter Web en Render
# Etapa 1: Compilar la aplicación Flutter Web con la versión exacta del proyecto (3.24.5)
FROM ghcr.io/cirruslabs/flutter:3.24.5 AS build

WORKDIR /app

# Copiar manifiesto de dependencias para aprovechar la caché de Docker
COPY pubspec.yaml ./
RUN flutter pub get

# Copiar el código fuente completo
COPY . .

# Compilar la versión de producción web sin advertencias de wasm
RUN flutter build web --release --no-wasm-dry-run

# Etapa 2: Servir los archivos estáticos con Nginx
FROM nginx:alpine

# Copiar la aplicación compilada al directorio público de Nginx
COPY --from=build /app/build/web /usr/share/nginx/html

# Copiar configuración personalizada de Nginx
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Exponer el puerto estándar de Render y HTTP
EXPOSE 80
EXPOSE 10000

CMD ["nginx", "-g", "daemon off;"]
