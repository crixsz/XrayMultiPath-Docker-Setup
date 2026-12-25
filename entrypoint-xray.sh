#!/bin/bash
set -euo pipefail

# Wait for the WARP service to be ready
# while [ ! -S /var/run/warp.sock ]; do
#     echo "Waiting for WARP service..."
#     sleep 1
# done

# Start SSH-WS tunnel (forwards WebSocket connections to dropbear)
python3 /usr/local/bin/websocket/ws-stunnel &

# Start Dropbear SSH on local port 69 (only reachable via ws-stunnel)
/usr/sbin/dropbear -p 127.0.0.1:69 -R

# Start Nginx in the background
nginx -g 'daemon off;' &

# Start the Xray services
# Note: Using systemctl directly doesn't work well in basic Docker containers.
# We run them directly as background processes instead.
/usr/local/bin/xray -config /usr/local/etc/xray/none.json &
/usr/local/bin/xray -config /usr/local/etc/xray/config.json &
/usr/local/bin/xray -config /usr/local/etc/xray/direct.json &

# Wait for any process to exit
wait -n

# Exit with status of process that exited first
exit $?
