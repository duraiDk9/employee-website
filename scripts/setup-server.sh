#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo bash scripts/setup-server.sh" >&2
  exit 1
fi

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y openjdk-21-jre-headless nginx
install -d -o www-data -g www-data /opt/employee-portal
install -d -m 0755 /etc/employee-portal

cat >/etc/systemd/system/employee-portal.service <<'UNIT'
[Unit]
Description=Employee Portal
After=network.target

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/opt/employee-portal
EnvironmentFile=/etc/employee-portal/employee-portal.env
ExecStart=/usr/bin/java -Xms64m -Xmx384m -jar /opt/employee-portal/employee-portal.jar
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=full
ProtectHome=true

[Install]
WantedBy=multi-user.target
UNIT

cat >/etc/nginx/sites-available/employee-portal <<'NGINX'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    client_max_body_size 1m;
    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
NGINX

ln -sfn /etc/nginx/sites-available/employee-portal /etc/nginx/sites-enabled/employee-portal
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl reload nginx
systemctl daemon-reload
systemctl enable employee-portal
echo "Server packages and service installed. Configure /etc/employee-portal/employee-portal.env, then deploy the JAR."
