#!/bin/bash
set -euxo pipefail
exec > >(tee /var/log/user-data.log) 2>&1

dnf -y update || yum -y update
dnf -y install httpd || yum -y install httpd

systemctl enable httpd
systemctl start httpd

# IMDSv2 token (works even if IMDSv1 is disabled)
TOKEN="$(curl -sX PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" || true)"

imds() {
  local path="$1"
  if [ -n "${TOKEN:-}" ]; then
    curl -s -H "X-aws-ec2-metadata-token: $TOKEN" "http://169.254.169.254/latest/${path}" || true
  else
    curl -s "http://169.254.169.254/latest/${path}" || true
  fi
}

INSTANCE_ID="$(imds meta-data/instance-id)"
AZ="$(imds meta-data/placement/availability-zone)"
HOST="$(hostname)"

cat > /var/www/html/index.html <<EOF
<!doctype html>
<html>
  <head><title>ASG Web Tier</title></head>
  <body>
    <h1>ASG Web Tier</h1>
    <p><b>Hostname:</b> ${HOST}</p>
    <p><b>Instance ID:</b> ${INSTANCE_ID}</p>
    <p><b>AZ:</b> ${AZ}</p>
  </body>
</html>
EOF

echo "ok" > /var/www/html/health
systemctl restart httpd