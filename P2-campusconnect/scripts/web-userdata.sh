#!/bin/bash
# CAMPUSCONNECT WEB SERVER - Fill these six values before launching EC2.
RDS_ENDPOINT="REPLACE_WITH_RDS_ENDPOINT"
RDS_PASSWORD="REPLACE_WITH_RDS_PASSWORD"
EFS_ID="fs-REPLACE_WITH_EFS_ID"
GITHUB_USERNAME="REPLACE_WITH_GITHUB_USERNAME"
ROLL_NO="REPLACE_WITH_ROLL_NUMBER"
STUDENT_NAME="REPLACE_WITH_YOUR_NAME"

set -euxo pipefail
exec > >(tee /var/log/campusconnect-setup.log | logger -t campusconnect-setup -s 2>/dev/console) 2>&1

# Install the web runtime, Git, and EFS mount helper.
dnf update -y
dnf install -y git nodejs npm amazon-efs-utils

# Mount the shared EFS file system. EFS security group must allow NFS 2049
# from the web server security group, and mount targets must exist in the VPC.
mkdir -p /mnt/efs
if ! grep -q "${EFS_ID}:/ /mnt/efs" /etc/fstab; then
  echo "${EFS_ID}:/ /mnt/efs efs _netdev,tls 0 0" >> /etc/fstab
fi
mount -a
mkdir -p /mnt/efs/uploads
chmod 777 /mnt/efs/uploads

# Download the public repository. The repository must contain the app/ folder.
cd /opt
rm -rf campusconnect
git clone --branch main "https://github.com/${GITHUB_USERNAME}/aws-campusconnect-2tier-${ROLL_NO}.git" campusconnect
cd /opt/campusconnect/app
npm install --omit=dev

# Configure the application. Secrets stay on this EC2 instance, not in GitHub.
cat > /etc/campusconnect.env <<EOF
DB_HOST=${RDS_ENDPOINT}
DB_USER=admin
DB_PASSWORD=${RDS_PASSWORD}
DB_NAME=studentdb
PORT=80
STUDENT_NAME=${STUDENT_NAME}
EOF
chmod 600 /etc/campusconnect.env

cat > /etc/systemd/system/campusconnect.service <<'EOF'
[Unit]
Description=CampusConnect Student Directory
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=/opt/campusconnect/app
EnvironmentFile=/etc/campusconnect.env
ExecStart=/usr/bin/node /opt/campusconnect/app/server.js
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable campusconnect
systemctl restart campusconnect
