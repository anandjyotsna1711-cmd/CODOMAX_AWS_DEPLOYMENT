#!/bin/bash
set -euxo pipefail

# Replace this with your public GitHub repository URL after creating it.
REPO_URL="https://github.com/YOUR_GITHUB_USERNAME/CODOMAX_AWS_DEPLOYMENT.git"
APP_DIR="/opt/cloudlaunch"

dnf update -y
dnf install -y python3 python3-pip git nginx

if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" pull
else
  git clone "$REPO_URL" "$APP_DIR"
fi

python3 -m venv "$APP_DIR/venv"
"$APP_DIR/venv/bin/pip" install --upgrade pip
"$APP_DIR/venv/bin/pip" install -r "$APP_DIR/requirements.txt"

cat >/etc/systemd/system/cloudlaunch.service <<EOF
[Unit]
Description=CloudLaunch Flask application
After=network.target

[Service]
User=ec2-user
Group=ec2-user
WorkingDirectory=$APP_DIR
Environment=PATH=$APP_DIR/venv/bin
ExecStart=$APP_DIR/venv/bin/gunicorn --workers 2 --bind 127.0.0.1:8000 app:app
Restart=always

[Install]
WantedBy=multi-user.target
EOF

cat >/etc/nginx/conf.d/cloudlaunch.conf <<'EOF'
server {
    listen 80 default_server;
    server_name _;
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
EOF

nginx -t
systemctl daemon-reload
systemctl enable --now cloudlaunch
systemctl enable --now nginx
