# ---------- Etapa 1: compilar la app React con Vite ----------
FROM node:22-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
# El front llama a una ruta relativa (/api/libros) y nginx la reenvía al backend.
# Así la IP del backend no queda "quemada" dentro del JavaScript compilado.
ARG VITE_BACKEND_URL=/api/libros
ENV VITE_BACKEND_URL=$VITE_BACKEND_URL
RUN npm run build

# ---------- Etapa 2: servir los archivos estáticos con nginx ----------
FROM nginx:1.27-alpine

# La imagen oficial de nginx reemplaza ${BACKEND_URL} en las plantillas al iniciar.
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist /usr/share/nginx/html

# Dirección del backend (en AWS: http://<IP privada de la EC2 del backend>:8080)
ENV BACKEND_URL=http://localhost:8080

EXPOSE 80
