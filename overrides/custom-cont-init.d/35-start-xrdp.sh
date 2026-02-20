#!/usr/bin/env bash
set -e

RDP_USER="${RDP_USER:-rdpuser}"
RDP_PASSWORD="${RDP_PASSWORD:-CHANGE_ME}"

if ! id "$RDP_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$RDP_USER"
fi

echo "$RDP_USER:$RDP_PASSWORD" | chpasswd
echo "startxfce4" > "/home/$RDP_USER/.xsession"
chown "$RDP_USER:$RDP_USER" "/home/$RDP_USER/.xsession"

adduser xrdp ssl-cert >/dev/null 2>&1 || true
sed -i 's/^security_layer=.*/security_layer=rdp/' /etc/xrdp/xrdp.ini || true
sed -i 's/^crypt_level=.*/crypt_level=high/' /etc/xrdp/xrdp.ini || true

pkill -x xrdp >/dev/null 2>&1 || true
pkill -x xrdp-sesman >/dev/null 2>&1 || true
/usr/sbin/xrdp-sesman >/dev/null 2>&1 &
/usr/sbin/xrdp >/dev/null 2>&1 &
