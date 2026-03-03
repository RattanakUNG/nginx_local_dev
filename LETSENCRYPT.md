# Using Your Own Let's Encrypt Certificates

This guide explains how to use your own Let's Encrypt certificates instead of self-signed certificates.

## 📋 Prerequisites

- You already have Let's Encrypt certificates (usually from Certbot)
- Certificates are for your domain
- You have access to the certificate files

## 📁 Let's Encrypt Certificate Files

Let's Encrypt (via Certbot) typically creates these files:

```
/etc/letsencrypt/live/yourdomain.com/
├── fullchain.pem       # Full certificate chain (public certificate)
├── privkey.pem         # Private key
├── cert.pem            # Your certificate only
└── chain.pem           # Intermediate certificates
```

You'll need:

- **fullchain.pem** (certificate)
- **privkey.pem** (private key)

## 🔧 Setup Instructions

### Option 1: Copy Your Certificates (Recommended)

1. **Create the certs directory:**

   ```bash
   mkdir -p nginx/certs
   ```

2. **Copy your Let's Encrypt certificates:**

   ```bash
   # Replace 'yourdomain.com' with your actual domain
   sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem nginx/certs/
   sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem nginx/certs/
   ```

3. **Set proper permissions:**

   ```bash
   sudo chmod 644 nginx/certs/fullchain.pem
   sudo chmod 600 nginx/certs/privkey.pem
   sudo chown $USER:$USER nginx/certs/*
   ```

4. **Update the nginx configuration to use Let's Encrypt naming:**

   Edit `nginx/conf.d/default.conf` and change the SSL certificate lines:

   ```nginx
   ssl_certificate /etc/nginx/certs/fullchain.pem;
   ssl_certificate_key /etc/nginx/certs/privkey.pem;
   ```

5. **Update the server_name in nginx config:**

   Replace `nginx.dev` with your actual domain:

   ```nginx
   server_name yourdomain.com www.yourdomain.com;
   ```

6. **Restart the Docker container:**
   ```bash
   docker-compose restart
   ```

### Option 2: Mount Let's Encrypt Directory Directly

You can mount the Let's Encrypt directory directly in your `docker-compose.yml`:

```yaml
services:
  nginx:
    image: nginx:alpine
    container_name: nginx-dev
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx/conf.d:/etc/nginx/conf.d
      - /etc/letsencrypt:/etc/letsencrypt:ro # Read-only mount
      - ./html:/usr/share/nginx/html
    restart: unless-stopped
```

Then update `nginx/conf.d/default.conf`:

```nginx
ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;
```

**Note:** This requires root access and makes all Let's Encrypt certificates available to the container.

## 🔄 Certificate Renewal

### If Using Copied Certificates (Option 1)

When your Let's Encrypt certificates are renewed, you need to copy them again:

```bash
# Create a renewal script
cat > update-certs.sh << 'EOF'
#!/bin/bash
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem nginx/certs/
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem nginx/certs/
sudo chown $USER:$USER nginx/certs/*
docker-compose restart nginx
echo "✅ Certificates updated and nginx restarted"
EOF

chmod +x update-certs.sh
```

Run this script after each renewal:

```bash
./update-certs.sh
```

### If Using Direct Mount (Option 2)

Just reload nginx after renewal:

```bash
docker-compose exec nginx nginx -s reload
```

Or add a Certbot renewal hook:

```bash
sudo nano /etc/letsencrypt/renewal-hooks/post/reload-nginx-docker.sh
```

Add:

```bash
#!/bin/bash
docker exec nginx-dev nginx -s reload
```

Make it executable:

```bash
sudo chmod +x /etc/letsencrypt/renewal-hooks/post/reload-nginx-docker.sh
```

## 🧪 Testing Your Setup

1. **Test nginx configuration:**

   ```bash
   docker-compose exec nginx nginx -t
   ```

2. **Check certificate details:**

   ```bash
   openssl s_client -connect yourdomain.com:443 -servername yourdomain.com < /dev/null 2>/dev/null | openssl x509 -noout -dates
   ```

3. **View nginx logs:**
   ```bash
   docker-compose logs -f nginx
   ```

## 📝 Complete Example

Here's a complete workflow for using Let's Encrypt certificates for `example.com`:

```bash
# 1. Stop any running containers
docker-compose down

# 2. Create certs directory
mkdir -p nginx/certs

# 3. Copy certificates
sudo cp /etc/letsencrypt/live/example.com/fullchain.pem nginx/certs/
sudo cp /etc/letsencrypt/live/example.com/privkey.pem nginx/certs/
sudo chown $USER:$USER nginx/certs/*

# 4. Update nginx/conf.d/default.conf
# Change:
#   server_name to: example.com www.example.com
#   ssl_certificate to: /etc/nginx/certs/fullchain.pem
#   ssl_certificate_key to: /etc/nginx/certs/privkey.pem

# 5. Start the container
docker-compose up -d

# 6. Test
curl -I https://example.com
```

## 🔒 Security Best Practices

- ✅ Keep private keys secure (permissions 600)
- ✅ Use read-only mounts when possible
- ✅ Regularly renew certificates (Let's Encrypt expires every 90 days)
- ✅ Set up automatic renewal
- ✅ Test certificate renewal process
- ✅ Monitor certificate expiration dates

## 🆘 Troubleshooting

### Permission Denied Errors

```bash
sudo chown -R $USER:$USER nginx/certs/
chmod 644 nginx/certs/fullchain.pem
chmod 600 nginx/certs/privkey.pem
```

### Certificate Verification Failed

```bash
# Check certificate validity
openssl x509 -in nginx/certs/fullchain.pem -text -noout

# Check if private key matches certificate
diff <(openssl x509 -in nginx/certs/fullchain.pem -pubkey -noout) \
     <(openssl rsa -in nginx/certs/privkey.pem -pubout 2>/dev/null)
```

### Nginx Won't Start

```bash
# Check nginx configuration syntax
docker-compose exec nginx nginx -t

# Check logs
docker-compose logs nginx
```

## 📚 Additional Resources

- [Let's Encrypt Documentation](https://letsencrypt.org/docs/)
- [Certbot Documentation](https://eff-certbot.readthedocs.io/)
- [Nginx SSL Configuration](https://nginx.org/en/docs/http/configuring_https_servers.html)

---

**Next Step:** Update your nginx configuration to use your Let's Encrypt certificates!
