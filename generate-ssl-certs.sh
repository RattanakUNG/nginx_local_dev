#!/bin/bash

# Create certs directory if it doesn't exist
mkdir -p nginx/certs

# Generate self-signed SSL certificate for local development
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout nginx/certs/nginx.dev.key \
    -out nginx/certs/nginx.dev.crt \
    -subj "/C=US/ST=State/L=City/O=Organization/OU=IT/CN=nginx.dev" \
    -addext "subjectAltName=DNS:nginx.dev,DNS:www.nginx.dev"

echo "✅ SSL certificates generated successfully!"
echo "📁 Location: nginx/certs/"
echo "🔑 Key: nginx.dev.key"
echo "📜 Certificate: nginx.dev.crt"
