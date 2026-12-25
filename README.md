
<div align="center">
  <img src="assets/logo.svg" alt="XrayMultiPath Docker logo" width="640">
  <p><img src="assets/icon.svg" alt="Linux only icon" width="56"></p>
  <p>
    <img src="https://img.shields.io/badge/Platform-Linux%20Only-ef4444?style=for-the-badge&logo=linux&logoColor=white" alt="Linux only">
    <img src="https://img.shields.io/badge/Docker-Compose-2496ed?style=for-the-badge&logo=docker&logoColor=white" alt="Docker Compose">
    <img src="https://img.shields.io/badge/Xray-Core-38bdf8?style=for-the-badge" alt="Xray Core">
    <img src="https://img.shields.io/badge/Protocols-VLESS%20%7C%20Trojan%20%7C%20SSH--WS-818cf8?style=for-the-badge" alt="Protocols">
  </p>
</div>

# 🚀 XrayMultiPath with Docker

> 🐧 **Linux only:** This deployment (including its host scripts, `acme.sh` renewal, crontab setup, and networking requirements) is supported on Linux only. Windows and macOS hosts are not supported.

This repository provides a Docker-based setup for a powerful and flexible proxy server using Xray-core, Nginx, and Cloudflare WARP. The primary feature is a "multi-path" configuration that allows routing traffic through either a direct connection or via Cloudflare WARP for enhanced privacy.

## ✨ Key Features

- 🐳 **Containerized:** All services run in isolated Docker containers, managed by Docker Compose.
- 🔐 **Automated SSL:** Includes an installer script to automatically generate SSL certificates using `acme.sh`.
- 🎛️ **Easy Management:** A simple menu script handles starting, stopping, and managing the services.
- 🔀 **Dual Routing:** Simultaneously supports direct connections and connections routed through Cloudflare WARP.
- 🧩 **Multiple Protocols:** Comes pre-configured with VLESS, Trojan, SSH-WS, and HTTPUpgrade support.

## 📋 Prerequisites

- 🐧 **Linux Host:** Required for the host-side setup, certificate renewal, and management scripts.
- 🐳 **Docker & Docker Compose V2:** You must have both installed on your system.
- 🌐 **Domain Name:** You need a domain name pointing to your server's IP address.
- 📦 **Git:** Required to clone the repository.
- 🌍 **Curl:** Required by the installer to download `acme.sh`.

## 🛠️ How to Run

### 1️⃣ Step 1: Clone the Repository
```bash
git clone https://github.com/crixsz/XrayMultiPath-Docker-Setup.git
cd XrayMultiPath-Docker-Setup
```

### 2️⃣ Step 2: Generate SSL Certificates 🔐
The `selfcertgenerator.sh` script will handle the generation of your SSL certificates.

First, make the script executable:
```bash
chmod +x selfcertgenerator.sh
```

Then, run the script and follow the prompts:
```bash
./selfcertgenerator.sh
```
The script will ask for your domain name and automatically generate the necessary `xray.crt` and `xray.key` files, placing them in the `./xray-certs` directory.

### 3️⃣ Step 3: Use the Management Script 🎛️
Once the certificates are generated, you can use the `menu.sh` script to manage the application.

Make the menu script executable:
```bash
chmod +x menu.sh
```

Then, run the script:
```bash
./menu.sh
```

The menu provides the following options:
- ▶️ **Install and Start Services:** Builds and starts the Docker containers.
- 🛑 **Stop and Remove Services:** Stops and removes all containers, networks, and volumes.
- 📜 **View Service Logs:** Tails the logs from the running containers.
- 🚪 **Exit:** Exits the menu.

## 📱 Client Configurations

Your server is now running. Replace `your.domain.com` with your actual domain name in the configurations below.

### ☁️ Cloudflare Warp Route (Port 80 & 443)

**VLESS-WS (Port 80)**
```
vless://5d871382-b2ec-4d82-b5b8-712498a348e5@your.domain.com:80?security=&type=ws&path=/vless-ws&host=your.domain.com&encryption=none
```

**VLESS-WS (Port 443 - TLS)**
```
vless://5d871382-b2ec-4d82-b5b8-712498a348e5@your.domain.com:443?security=tls&sni=your.domain.com&allowInsecure=1&type=ws&path=/vless-ws&encryption=none
```

**TROJAN-WS (Port 80)**
```
trojan://trojanaku@your.domain.com:80?security=&type=ws&path=/trojan-ws&host=your.domain.com#
```

**TROJAN-WS (Port 443 - TLS)**
```
trojan://trojanaku@your.domain.com:443?security=&type=ws&path=/trojan-ws&host=your.domain.com#
```

### ⚡ Direct Route (Port 80)

**TROJAN-WS (Direct)**
```
trojan://trojanaku@your.domain.com:80?security=&type=ws&path=/direct-trojan&host=your.domain.com#
```

**VLESS-WS (Direct)**
```
vless://5d871382-b2ec-4d82-b5b8-712498a348e5@your.domain.com:80?security=&type=ws&path=/direct-vless&host=your.domain.com&encryption=none
```

## 🖥️ SSH-WS Configuration

The `xray-nginx` container also runs Dropbear SSH (bound to local port 69) behind `ws-stunnel` (local port 700). Nginx proxies the root path `/` to it, so SSH-over-WebSocket is available on the same ports as the proxy:

- 🛣️ **Path:** `/`
- 🔌 **Port:** `80` (or `443` via the Xray fallback)
- 👤 **Username:** `aku`
- 🔑 **Password:** `aku`

Port 69 is not exposed outside the container; connections must go through Nginx on port 80/443.

## 🚄 HTTPUpgrade (STRX) VLESS

The deployment uses the Dharak custom Xray core and includes VLESS over HTTPUpgrade. Nginx proxies the paths to the local Xray inbounds:

- ☁️ **WARP route:** path `/httpupgrade` (port 80/443) -> `127.0.0.1:800`, client id `vlessaku`
- ⚡ **Direct route:** path `/httpupgrade-direct` (port 80/443) -> `127.0.0.1:900`, client id `vlessaku`

## 🔄 Certificate Auto-Renewal

`selfcertgenerator.sh` saves the domain in `.acme_domain` and installs a monthly cron job that runs `renew_certs.sh`. The renewal script stops the `xray-nginx` container while `acme.sh` renews the certificate, then starts it again.

```mermaid
flowchart TD
    A["Run selfcertgenerator.sh"] --> B["Validate domain & email"]
    B --> C["Save domain to .acme_domain"]
    C --> D["Issue certificate with acme.sh (standalone)"]
    D --> E["Install xray.crt & xray.key to ./xray-certs/"]
    E --> F["Install monthly cron job (1st of month, 03:00)"]

    F -.->|Time passes / cron triggers| G["renew_certs.sh"]
    G --> H{"Domain found in .acme_domain?"}
    H -- "No" --> I["Log error to .acme_renew.log and exit"]
    H -- "Yes" --> J["Log renewal start"]
    J --> K["docker compose stop xray-nginx"]
    K --> L["acme.sh --renew --force"]
    L --> M{"Renewal successful?"}
    M -- "Yes" --> N["acme.sh installs renewed certs to ./xray-certs/"]
    M -- "No" --> O["Log renewal failed"]
    N --> P["docker compose start xray-nginx"]
    O --> P
    P --> Q["Container picks up renewed certs"]
```
