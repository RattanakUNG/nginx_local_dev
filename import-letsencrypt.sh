#!/bin/bash

# Import Let's Encrypt Certificates Script
# Usage: ./import-letsencrypt.sh yourdomain.com

set -e

if [ -z "$1" ]; then
    echo "❌ Error: Domain name required"
    echo "Usage: ./import-letsencrypt.sh yourdomain.com"
    exit 1
fi

DOMAIN=$1
LETSENCRYPT_PATH="/etc/letsencrypt/live/$DOMAIN"
CERTS_DIR="nginx/certs"

echo "🔍 Checking for Let's Encrypt certificates for: $DOMAIN"

# Check if Let's Encrypt certificates exist
if [ ! -d "$LETSENCRYPT_PATH" ]; then
    echo "❌ Error: Let's Encrypt certificates not found at $LETSENCRYPT_PATH"
    echo ""
    echo "Make sure you have:"
    echo "  1. A valid Let's Encrypt certificate for $DOMAIN"
    echo "  2. Certbot installed and certificates generated"
    echo ""
    echo "To generate certificates, run:"
    echo "  sudo certbot certonly --standalone -d $DOMAIN -d www.$DOMAIN"
    exit 1
fi

echo "✅ Found Let's Encrypt certificates"

# Create certs directory
echo "📁 Creating certs directory..."
mkdir -p "$CERTS_DIR"

# Copy certificates
echo "📋 Copying certificates..."
sudo cp "$LETSENCRYPT_PATH/fullchain.pem" "$CERTS_DIR/"
sudo cp "$LETSENCRYPT_PATH/privkey.pem" "$CERTS_DIR/"

# Set permissions
echo "🔐 Setting permissions..."
sudo chown $USER:$USER "$CERTS_DIR"/*
chmod 644 "$CERTS_DIR/fullchain.pem"
chmod 600 "$CERTS_DIR/privkey.pem"

# Backup original config
if [ ! -f "nginx/conf.d/default.conf.backup" ]; then
    echo "💾 Backing up original nginx config..."
    cp nginx/conf.d/default.conf nginx/conf.d/default.conf.backup
fi

# Update nginx configuration
echo "⚙️  Updating nginx configuration..."
sed -i.tmp "s|nginx\.dev|$DOMAIN|g" nginx/conf.d/default.conf
sed -i.tmp "s|nginx\.dev\.crt|fullchain.pem|g" nginx/conf.d/default.conf
sed -i.tmp "s|nginx\.dev\.key|privkey.pem|g" nginx/conf.d/default.conf
rm nginx/conf.d/default.conf.tmp

# Verify certificates
echo "🔍 Verifying certificates..."
openssl x509 -in "$CERTS_DIR/fullchain.pem" -noout -dates
echo ""

# Create renewal script
cat > update-letsencrypt-certs.sh << EOF
#!/bin/bash
# Renewal script for Let's Encrypt certificates

echo "🔄 Updating Let's Encrypt certificates..."
sudo cp "$LETSENCRYPT_PATH/fullchain.pem" "$CERTS_DIR/"
sudo cp "$LETSENCRYPT_PATH/privkey.pem" "$CERTS_DIR/"
sudo chown \$USER:\$USER "$CERTS_DIR"/*
chmod 644 "$CERTS_DIR/fullchain.pem"
chmod 600 "$CERTS_DIR/privkey.pem"

if [ "\$(docker ps -q -f name=nginx-dev)" ]; then
    echo "🔄 Reloading nginx..."
    docker-compose exec nginx nginx -s reload
    echo "✅ Certificates updated and nginx reloaded"
else
    echo "⚠️  nginx container not running. Start it with: docker-compose up -d"
fi
EOF

chmod +x update-letsencrypt-certs.sh

echo ""
echo "✅ Let's Encrypt certificates imported successfully!"
echo ""
echo "📝 Next steps:"
echo "  1. Start/restart the nginx container:"
echo "     docker-compose up -d"
echo ""
echo "  2. Test your site:"
echo "     curl -I https://$DOMAIN"
echo ""
echo "  3. When certificates are renewed, run:"
echo "     ./update-letsencrypt-certs.sh"
echo ""
echo "🔧 Configuration files:"
echo "  - Certificates: $CERTS_DIR/"
echo "  - Nginx config: nginx/conf.d/default.conf"
echo "  - Backup config: nginx/conf.d/default.conf.backup"
echo ""
