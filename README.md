# Nginx Docker Development Server with SSL

Complete guide to run a local nginx web server with Docker, SSL/TLS certificates, and custom domain.

## 📋 Prerequisites

- Docker and Docker Compose installed
- Basic terminal/command line knowledge
- Administrator/sudo access (for hosts file modification)

## � SSL Certificate Options

**Choose one:**

### Option A: Self-Signed Certificates (Local Development)

- ✅ Quick setup for local testing
- ✅ Works with `.dev` domains
- ⚠️ Browser security warnings (normal for dev)
- 👉 **Follow instructions below**

### Option B: Let's Encrypt Certificates (Production/Real Domain)

- ✅ Trusted by browsers (no warnings)
- ✅ Free SSL certificates
- ⚠️ Requires a real domain name
- 👉 **See [LETSENCRYPT.md](LETSENCRYPT.md) for complete guide**
- 🚀 **Quick start:** `./import-letsencrypt.sh yourdomain.com`

## �🗂️ Project Structure

```
nginx/
├── docker-compose.yml          # Docker Compose configuration
├── generate-ssl-certs.sh       # SSL certificate generation script├── trust-certificate.sh        # Trust certificate in macOS keychain
├── change-domain.sh            # Automated domain change script
├── import-letsencrypt.sh       # Import Let's Encrypt certificates
├── README.md                   # This file - complete documentation
├── QUICKSTART.md               # Quick start guide
├── LETSENCRYPT.md              # Let's Encrypt guide├── html/                       # Your website files
│   └── index.html
└── nginx/
    ├── certs/                  # SSL certificates (generated)
    │   ├── nginx.dev.crt
    │   └── nginx.dev.key
    └── conf.d/                 # Nginx configuration
        └── default.conf
```

## 🚀 Setup Instructions

### Step 1: Generate SSL Certificates

Generate self-signed SSL certificates for local development:

```bash
chmod +x generate-ssl-certs.sh
./generate-ssl-certs.sh
```

This creates:

- `nginx/certs/nginx.dev.crt` - SSL certificate
- `nginx/certs/nginx.dev.key` - Private key

**Note:** Self-signed certificates will show a browser warning. This is normal for local development.

### Step 2: Update Your Hosts File

Add the local domain to your system's hosts file:

**macOS/Linux:**

```bash
sudo nano /etc/hosts
```

**Windows:**

```cmd
notepad C:\Windows\System32\drivers\etc\hosts
```

Add this line:

```
127.0.0.1    nginx.dev www.nginx.dev
```

Save and exit (Ctrl+X, then Y, then Enter on nano).

### Step 3: Start the Docker Container

Run the nginx server:

```bash
docker-compose up -d
```

The `-d` flag runs it in detached mode (background).

### Step 4: Verify It's Running

Check the container status:

```bash
docker-compose ps
```

View logs:

```bash
docker-compose logs -f nginx
```

### Step 5: Access Your Site

Open your browser and navigate to:

- **HTTPS:** https://nginx.dev
- **HTTP:** http://nginx.dev (redirects to HTTPS)

**Browser Security Warning:**

- Your browser will show a security warning for self-signed certificates
- Click "Advanced" → "Proceed to nginx.dev" (or similar)
- This is safe for local development

## 🔧 Common Commands

### Start the server

```bash
docker-compose up -d
```

### Stop the server

```bash
docker-compose down
```

### Restart the server

```bash
docker-compose restart
```

### View logs

```bash
docker-compose logs -f nginx
```

### Rebuild after configuration changes

```bash
docker-compose down
docker-compose up -d
```

### Access the container shell

```bash
docker exec -it nginx-dev sh
```

## 📝 Customization

### Adding Your Own Content

Place your HTML, CSS, JavaScript files in the `html/` directory. The `index.html` file is already set up as an example.

### Modifying Nginx Configuration

Edit `nginx/conf.d/default.conf` to:

- Add new server blocks
- Configure reverse proxies
- Add custom location blocks
- Modify SSL settings

After changes, restart nginx:

```bash
docker-compose restart
```

### Changing the Domain Name

To change from `nginx.dev` to another domain (e.g., `areiyproperty.dev`), follow these steps:

#### 🚀 Automated Method (Recommended)

Use the automated script to change all settings at once:

```bash
./change-domain.sh nginx.dev propertypulse.dev
```

This script will automatically:

- ✅ Remove old certificate from keychain
- ✅ Update all configuration files
- ✅ Update /etc/hosts
- ✅ Generate new SSL certificates
- ✅ Trust the new certificate
- ✅ Restart Docker container

**Or follow the manual steps below:**

---

#### 📝 Manual Method

#### Step 1: Remove Old Certificate from Keychain

```bash
# Remove the old trusted certificate
sudo security delete-certificate -c nginx.dev
```

#### Step 2: Update SSL Certificate Generation Script

Edit `generate-ssl-certs.sh` and change the domain:

```bash
# Change these lines:
-subj "/C=US/ST=State/L=City/O=Organization/OU=IT/CN=nginx.dev" \
-addext "subjectAltName=DNS:nginx.dev,DNS:www.nginx.dev"

# To:
-subj "/C=US/ST=State/L=City/O=Organization/OU=IT/CN=areiyproperty.dev" \
-addext "subjectAltName=DNS:areiyproperty.dev,DNS:www.areiyproperty.dev"

# Also change the certificate filenames:
nginx.dev.key → areiyproperty.dev.key
nginx.dev.crt → areiyproperty.dev.crt
```

#### Step 3: Update Nginx Configuration

Edit `nginx/conf.d/default.conf` and change:

```nginx
# Change server_name on both server blocks
server_name nginx.dev www.nginx.dev;
# To:
server_name areiyproperty.dev www.areiyproperty.dev;

# Change SSL certificate paths
ssl_certificate /etc/nginx/certs/nginx.dev.crt;
ssl_certificate_key /etc/nginx/certs/nginx.dev.key;
# To:
ssl_certificate /etc/nginx/certs/areiyproperty.dev.crt;
ssl_certificate_key /etc/nginx/certs/areiyproperty.dev.key;
```

#### Step 4: Regenerate SSL Certificates

```bash
# Remove old certificates
rm -f nginx/certs/nginx.dev.*

# Generate new certificates
./generate-ssl-certs.sh
```

#### Step 5: Update Hosts File

Edit your hosts file:

```bash
sudo nano /etc/hosts
```

Change the line:

```
# From:
127.0.0.1    nginx.dev www.nginx.dev

# To:
127.0.0.1    areiyproperty.dev www.areiyproperty.dev
```

Save and exit (Ctrl+X, Y, Enter)

#### Step 6: Trust the New Certificate

```bash
./trust-certificate.sh
```

#### Step 7: Restart Docker Container

```bash
docker-compose restart
```

#### Step 8: Verify

```bash
# Test the connection
curl -I https://areiyproperty.dev

# Open in browser
open https://areiyproperty.dev
```

**Quick Script (All-in-one):**

```bash
# Replace OLD_DOMAIN and NEW_DOMAIN with your values
OLD_DOMAIN="nginx.dev"
NEW_DOMAIN="areiyproperty.dev"

# Remove old certificate
sudo security delete-certificate -c "$OLD_DOMAIN"

# Update files
sed -i '' "s/$OLD_DOMAIN/$NEW_DOMAIN/g" generate-ssl-certs.sh
sed -i '' "s/$OLD_DOMAIN/$NEW_DOMAIN/g" nginx/conf.d/default.conf
sudo sed -i '' "s/$OLD_DOMAIN/$NEW_DOMAIN/g" /etc/hosts

# Regenerate certificates
rm -f nginx/certs/$OLD_DOMAIN.*
./generate-ssl-certs.sh

# Trust and restart
./trust-certificate.sh
docker-compose restart

echo "✅ Domain changed to $NEW_DOMAIN"
```

## 🔒 About SSL Certificates

### For Local Development (Current Setup)

- Uses self-signed certificates
- Free and immediate
- Browser warnings are normal
- Perfect for development

### For Production (Let's Encrypt)

**Want to use real Let's Encrypt certificates?**

📖 **See [LETSENCRYPT.md](LETSENCRYPT.md) for complete instructions**

**Quick import if you already have certificates:**

```bash
./import-letsencrypt.sh yourdomain.com
```

This script will:

- ✅ Copy your Let's Encrypt certificates
- ✅ Update nginx configuration
- ✅ Set proper permissions
- ✅ Create an auto-renewal script

## 🛠️ Troubleshooting

### Port Already in Use

```bash
# Check what's using port 80 or 443
sudo lsof -i :80
sudo lsof -i :443

# Stop the conflicting service or change ports in docker-compose.yml
```

### Can't Access nginx.dev

1. Verify hosts file entry: `cat /etc/hosts | grep nginx.dev`
2. Flush DNS cache (macOS): `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder`
3. Check container is running: `docker-compose ps`

### Certificate Errors

```bash
# Regenerate certificates
rm -rf nginx/certs/*
./generate-ssl-certs.sh
docker-compose restart
```

### Nginx Configuration Errors

```bash
# Test nginx configuration
docker exec nginx-dev nginx -t

# View detailed logs
docker-compose logs nginx
```

## 📚 Additional Resources

- [Nginx Documentation](https://nginx.org/en/docs/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Let's Encrypt Documentation](https://letsencrypt.org/docs/)

## 🎯 What You've Accomplished

✅ Dockerized nginx web server  
✅ SSL/TLS encryption (HTTPS)  
✅ Custom local domain (nginx.dev)  
✅ HTTP to HTTPS redirect  
✅ Modern security headers  
✅ Easy deployment and management

---

Happy coding! 🚀
