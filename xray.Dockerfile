# Use a standard Debian base image
FROM debian:bullseye-slim

# Install prerequisites
RUN apt-get update && apt-get install -y \
    curl \
    socat \
    nginx \
    gnupg \
    lsb-release \
    python3 \
    dropbear \
    passwd \
    && rm -rf /var/lib/apt/lists/*

# Install Dharak custom Xray core (supports multipath, vision and httpupgrade)
RUN curl -fL https://raw.githubusercontent.com/crixsz/XrayMultiPath-SSH-WS/main/Xray/xray.linux.64bit -o /usr/local/bin/xray && \
    chmod +x /usr/local/bin/xray && \
    /usr/local/bin/xray version

# Create log directory for Xray
RUN mkdir -p /var/log/xray && \
    chown -R nobody:nogroup /var/log/xray

# Create SSH-WS user and dropbear host key directory
RUN mkdir -p /etc/dropbear && \
    useradd -m -s /bin/bash aku && \
    echo "aku:aku" | chpasswd

# Copy Nginx and Xray configuration files into the container

COPY Nginx/nginx.conf /etc/nginx/nginx.conf
COPY Nginx/xray.conf /etc/nginx/conf.d/xray.conf
COPY Xray/config.json /usr/local/etc/xray/config.json
COPY Xray/direct.json /usr/local/etc/xray/direct.json
COPY Xray/none.json /usr/local/etc/xray/none.json
COPY websocket/ws-stunnel /usr/local/bin/websocket/ws-stunnel
RUN chmod +x /usr/local/bin/websocket/ws-stunnel
# Expose ports for HTTP and HTTPS
EXPOSE 80 443

# Add an entrypoint script to start services
COPY entrypoint-xray.sh /entrypoint-xray.sh
RUN chmod +x /entrypoint-xray.sh

# Set the entrypoint
ENTRYPOINT ["/entrypoint-xray.sh"]

