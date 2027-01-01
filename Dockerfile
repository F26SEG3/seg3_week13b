# Stage 1: Build with Node and Parcel
FROM node:20-alpine AS builder

WORKDIR /app

# Copy dependency manifests first for layer caching
COPY package.json package-lock.json* ./
RUN npm ci || npm install

# Copy project source files
COPY . .

# Build static assets into /app/dist
RUN npx parcel build src/index.html --dist-dir dist --public-url /

# Stage 2: Serve with Nginx
FROM nginx:1.27-alpine

RUN rm -rf /usr/share/nginx/html/*
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
