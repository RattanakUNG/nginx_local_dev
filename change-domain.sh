#!/bin/bash

# Change Domain Script
# Usage: ./change-domain.sh old-domain.dev new-domain.dev

set -e

if [ $# -ne 2 ]; then
    echo "❌ Error: Two domain names required"
    echo "Usage: ./change-domain.sh old-domain.dev new-domain.dev"
    echo "Example: ./change-domain.sh nginx.dev areiyproperty.dev"
    exit 1
fi

OLD_DOMAIN=$1
NEW_DOMAIN=$2

echo "🔄 Changing domain from $OLD_DOMAIN to $NEW_DOMAIN"
echo ""

# Step 1: Remove old certificate
echo "📋 Step 1: Removing old certificate from keychain..."
if sudo security delete-certificate -c "$OLD_DOMAIN" 2>/dev/null; then
    echo "✅ Old certificate removed"
else
    echo "⚠️  Old certificate not found in keychain (this is OK)"
fi
echo ""

# Step 2: Update generate-ssl-certs.sh
echo "📋 Step 2: Updating SSL certificate generation script..."
if [ -f "generate-ssl-certs.sh" ]; then
    sed -i.bak "s/$OLD_DOMAIN/$NEW_DOMAIN/g" generate-ssl-certs.sh
    echo "✅ Updated generate-ssl-certs.sh"
else
    echo "❌ generate-ssl-certs.sh not found"
    exit 1
fi
echo ""

# Step 3: Update nginx configuration
echo "📋 Step 3: Updating nginx configuration..."
if [ -f "nginx/conf.d/default.conf" ]; then
    sed -i.bak "s/$OLD_DOMAIN/$NEW_DOMAIN/g" nginx/conf.d/default.conf
    echo "✅ Updated nginx/conf.d/default.conf"
else
    echo "❌ nginx/conf.d/default.conf not found"
    exit 1
fi
echo ""

# Step 4: Update hosts file
echo "📋 Step 4: Updating hosts file..."
echo "You will be prompted for your password..."
if sudo sed -i.bak "s/$OLD_DOMAIN/$NEW_DOMAIN/g" /etc/hosts; then
    echo "✅ Updated /etc/hosts"
else
    echo "⚠️  Could not automatically update /etc/hosts"
    echo "Please manually edit /etc/hosts and change:"
    echo "  127.0.0.1    $OLD_DOMAIN www.$OLD_DOMAIN"
    echo "To:"
    echo "  127.0.0.1    $NEW_DOMAIN www.$NEW_DOMAIN"
fi
echo ""

# Step 5: Remove old certificates
echo "📋 Step 5: Removing old certificates..."
rm -f nginx/certs/$OLD_DOMAIN.*
echo "✅ Old certificates removed"
echo ""

# Step 6: Generate new certificates
echo "📋 Step 6: Generating new SSL certificates..."
if ./generate-ssl-certs.sh; then
    echo "✅ New certificates generated"
else
    echo "❌ Failed to generate certificates"
    exit 1
fi
echo ""

# Step 7: Trust the new certificate
echo "📋 Step 7: Trusting new certificate..."
if [ -f "trust-certificate.sh" ]; then
    if ./trust-certificate.sh; then
        echo "✅ Certificate trusted"
    else
        echo "⚠️  Could not trust certificate automatically"
        echo "Run: ./trust-certificate.sh manually"
    fi
else
    echo "⚠️  trust-certificate.sh not found"
fi
echo ""

# Step 8: Restart Docker
echo "📋 Step 8: Restarting Docker container..."
if docker-compose restart; then
    echo "✅ Docker container restarted"
else
    echo "⚠️  Could not restart Docker container"
    echo "Run: docker-compose restart"
fi
echo ""

# Final verification
echo "🧪 Verifying configuration..."
sleep 2

if curl -k -I https://$NEW_DOMAIN 2>/dev/null | grep -q "HTTP"; then
    echo "✅ Server is responding!"
else
    echo "⚠️  Server might not be ready yet. Wait a moment and try:"
    echo "   curl -I https://$NEW_DOMAIN"
fi
echo ""

echo "🎉 Domain change complete!"
echo ""
echo "📝 Next steps:"
echo "  1. Close and restart your browser"
echo "  2. Visit: https://$NEW_DOMAIN"
echo ""
echo "💡 Backup files created:"
echo "  - generate-ssl-certs.sh.bak"
echo "  - nginx/conf.d/default.conf.bak"
echo "  - /etc/hosts.bak"
echo ""
