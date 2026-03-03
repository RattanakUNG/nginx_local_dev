# Quick Start Guide

## Run nginx with Docker + SSL

### 🔒 Choose Your SSL Certificate Type:

#### Option A: Self-Signed (Local Development)

**For local testing with `.dev` domains:**

### 1️⃣ Generate SSL Certificates

```bash
chmod +x generate-ssl-certs.sh
./generate-ssl-certs.sh
```

### 2️⃣ Add Domain to Hosts File

```bash
sudo nano /etc/hosts
```

Add this line:

```
127.0.0.1    nginx.dev www.nginx.dev
```

### 3️⃣ Trust the Certificate (Recommended)

```bash
./trust-certificate.sh
```

This avoids browser security warnings!

### 4️⃣ Start the Server

```bash
docker-compose up -d
```

### 5️⃣ Visit Your Site

Open: **https://nginx.dev**

(No security warnings if you ran step 3!)

**⚡️ Change Domain Later:**

```bash
./change-domain.sh nginx.dev newdomain.dev
```

---

#### Option B: Let's Encrypt (Production/Real Domain)

**For real domains with trusted certificates:**

### 1️⃣ Import Your Let's Encrypt Certificates

```bash
./import-letsencrypt.sh yourdomain.com
```

### 2️⃣ Start the Server

```bash
docker-compose up -d
```

### 3️⃣ Visit Your Site

Open: **https://yourdomain.com**

(No security warnings!)

---

📖 **Full documentation:**

- [README.md](README.md) - Complete guide
- [LETSENCRYPT.md](LETSENCRYPT.md) - Let's Encrypt details
