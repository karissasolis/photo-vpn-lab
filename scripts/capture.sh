#!/usr/bin/env bash
# Run on the server: sudo bash capture.sh
# Captures encrypted (public NIC) and decrypted (wg0) traffic for 60 seconds each.
WAN_IF=$(ip route show default | awk '{print $5}' | head -n1)
timeout 60 tcpdump -i "$WAN_IF" -w /tmp/encrypted_ens.pcap udp port 51820 &
timeout 60 tcpdump -i wg0 -w /tmp/decrypted_wg0.pcap tcp port 8080 &
wait
echo "Done. Files in /tmp"