#!/bin/bash

# Trust the self-signed certificate on macOS
# This will add the certificate to your system keychain

CERT_FILE="nginx/certs/nginx.dev.crt"

if [ ! -f "$CERT_FILE" ]; then
    echo "❌ Certificate not found: $CERT_FILE"
    exit 1
fi

echo "📜 Adding certificate to macOS Keychain..."
echo "You will be prompted for your password..."

sudo security add-trusted-cert -d -r trustRoot \
    -k /Library/Keychains/System.keychain \
    "$CERT_FILE"

if [ $? -eq 0 ]; then
    echo "✅ Certificate trusted successfully!"
    echo "🔄 You may need to restart your browser"
    echo ""
    echo "To remove this certificate later, run:"
    echo "sudo security delete-certificate -c nginx.dev"
else
    echo "❌ Failed to trust certificate"
    exit 1
fi
