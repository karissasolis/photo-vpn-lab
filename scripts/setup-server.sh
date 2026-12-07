#!/usr/bin/env bash
# Sets up WireGuard + Docker on Ubuntu EC2. Run: sudo bash setup-server.sh
set -euo pipefail

WAN_IF=$(ip route show default | awk '{print $5}' | head -n1)
echo "Using WAN interface: $WAN_IF"

apt-get update
apt-get install -y wireguard docker.io docker-compose-v2 ufw tcpdump
systemctl enable --now docker

grep -q '^net.ipv4.ip_forward=1' /etc/sysctl.conf || echo 'net.ipv4.ip_forward=1' >> /etc/sysctl.conf
sysctl -p

mkdir -p /etc/wireguard && cd /etc/wireguard
umask 077
wg genkey | tee server_private.key | wg pubkey > server_public.key
wg genkey | tee client_private.key | wg pubkey > client_public.key

cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
Address = 10.0.0.1/24
ListenPort = 51820
PrivateKey = $(cat server_private.key)
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o $WAN_IF -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o $WAN_IF -j MASQUERADE

[Peer]
# Mac client
PublicKey = $(cat client_public.key)
AllowedIPs = 10.0.0.2/32
EOF

ufw allow OpenSSH
ufw allow 51820/udp
ufw allow in on wg0 to any port 8080 proto tcp
ufw --force enable

systemctl enable --now wg-quick@wg0
wg show

echo "=== CLIENT CONFIG (copy into WireGuard app on Mac) ==="
SERVER_IP=$(ip -4 addr show "$WAN_IF" | awk '/inet /{print $2}' | cut -d/ -f1 | head -n1)
cat <<EOF
[Interface]
PrivateKey = $(cat client_private.key)
Address = 10.0.0.2/24

[Peer]
PublicKey = $(cat server_public.key)
Endpoint = $SERVER_IP:51820
AllowedIPs = 10.0.0.0/24
PersistentKeepalive = 25
EOF