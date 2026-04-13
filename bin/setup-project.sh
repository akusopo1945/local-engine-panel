#!/bin/bash

# ==========================================
# 🚀 Project Automator with DuckDNS & SSL
# ==========================================

# Konfigurasi Default
WWW_ROOT="/var/www/html"
NGINX_AVAILABLE="/etc/nginx/sites-available"
NGINX_ENABLED="/etc/nginx/sites-enabled"

# 1. Argument Checking
if [ "$#" -lt 3 ]; then
    echo "Usage: sudo $0 <project-name> <duckdns-subdomain> <duckdns-token> [enable-ssl: true|false]"
    echo "Example: sudo $0 my-app akuncilik-app d73a-... true"
    exit 1
fi

PROJECT_NAME=$1
DUCKDNS_SUBDOMAIN=$2
DUCKDNS_TOKEN=$3
ENABLE_SSL=${4:-false}
PROJECT_DIR="$WWW_ROOT/$PROJECT_NAME"
NGINX_CONF="$NGINX_AVAILABLE/$PROJECT_NAME"

# 2. Create Project Directory & Sample File
echo "📂 Creating project directory at $PROJECT_DIR..."
mkdir -p "$PROJECT_DIR"
cat <<EOF > "$PROJECT_DIR/index.html"
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>$PROJECT_NAME - Live on DuckDNS</title>
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; background: #fafafa; color: #333; }
        .card { background: white; padding: 3rem; border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.05); text-align: center; border: 1px solid #eaeaea; }
        h1 { color: #0070f3; margin-top: 0; }
        p { line-height: 1.6; color: #666; }
        code { background: #f0f0f0; padding: 0.2rem 0.4rem; border-radius: 4px; font-size: 0.9em; }
        .success-badge { display: inline-block; background: #e6fffa; color: #2c7a7b; padding: 0.25rem 0.75rem; border-radius: 9999px; font-size: 0.875rem; font-weight: 600; margin-bottom: 1rem; }
    </style>
</head>
<body>
    <div class="card">
        <div class="success-badge">Deployment Successful</div>
        <h1>🚀 Project: $PROJECT_NAME</h1>
        <p>Aplikasi Anda kini bisa diakses melalui:</p>
        <p>🌐 <a href="http://$DUCKDNS_SUBDOMAIN.duckdns.org" style="color: #0070f3; text-decoration: none; font-weight: bold;">$DUCKDNS_SUBDOMAIN.duckdns.org</a></p>
        <hr style="border: 0; border-top: 1px solid #eaeaea; margin: 2rem 0;">
        <p style="font-size: 0.85rem;">Root Directory: <code>$PROJECT_DIR</code></p>
    </div>
</body>
</html>
EOF

# 3. Create Nginx Config
echo "⚙️  Generating Nginx configuration..."
cat <<EOF > "$NGINX_CONF"
server {
    listen 80;
    server_name $DUCKDNS_SUBDOMAIN.duckdns.org;

    root $PROJECT_DIR;
    index index.html;

    # Gzip Compression
    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml;

    # Real IP dari Cloudflare
    set_real_ip_from 103.21.244.0/22;
    set_real_ip_from 103.22.200.0/22;
    set_real_ip_from 103.31.4.0/22;
    set_real_ip_from 104.16.0.0/13;
    set_real_ip_from 104.24.0.0/14;
    set_real_ip_from 108.162.192.0/18;
    set_real_ip_from 131.0.72.0/22;
    set_real_ip_from 141.101.64.0/18;
    set_real_ip_from 162.158.0.0/15;
    set_real_ip_from 172.64.0.0/13;
    set_real_ip_from 173.245.48.0/20;
    set_real_ip_from 188.114.96.0/20;
    set_real_ip_from 190.93.240.0/20;
    set_real_ip_from 197.234.240.0/22;
    set_real_ip_from 198.41.128.0/17;
    real_ip_header CF-Connecting-IP;

    location / {
        try_files \$uri \$uri/ /index.html;
    }

    access_log /var/log/nginx/${PROJECT_NAME}_access.log;
    error_log /var/log/nginx/${PROJECT_NAME}_error.log;
}
EOF

# 4. Enable Config & Reload Nginx
echo "🔗 Enabling site and reloading Nginx..."
ln -sf "$NGINX_CONF" "$NGINX_ENABLED/"
nginx -t && systemctl reload nginx

# 5. Update DuckDNS
echo "🌐 Updating DuckDNS record for $DUCKDNS_SUBDOMAIN..."
RESULT=$(curl -s "https://www.duckdns.org/update?domains=$DUCKDNS_SUBDOMAIN&token=$DUCKDNS_TOKEN")

if [ "$RESULT" == "OK" ]; then
    echo "✅ DuckDNS updated."
else
    echo "❌ DuckDNS update failed: $RESULT"
fi

# 6. SSL Configuration (Certbot)
if [ "$ENABLE_SSL" == "true" ]; then
    echo "🔒 Securing with SSL (Certbot)..."
    # Menggunakan --non-interactive agar bisa jalan dari script
    certbot --nginx -d "$DUCKDNS_SUBDOMAIN.duckdns.org" --non-interactive --agree-tos --register-unsafely-without-email
    
    if [ $? -eq 0 ]; then
        echo "✅ SSL successfully installed."
    else
        echo "❌ SSL installation failed."
    fi
fi

echo "---"
echo "DONE: Project $PROJECT_NAME is ready."
