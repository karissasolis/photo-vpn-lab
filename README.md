# Photo VPN Lab

Private, self-hosted photo server (Nextcloud) reachable only through a WireGuard VPN tunnel, built on AWS EC2. Final project for Computer Networks.

## Overview
This project hosts a personal photo gallery on a cloud server and makes it
reachable only through an encrypted WireGuard VPN. The photo service is not
exposed to the public internet. Only the VPN port (UDP 51820) and SSH are open.

## Why it matters
- Keeps personal photos off third-party cloud services.
- Protects traffic on untrusted networks (public Wi-Fi at airports, hotels, cafes).
- Shows core networking concepts: subnetting, tunneling, NAT, firewalls, and packet analysis.

## Topology
| Device | Role | Address |
|---|---|---|
| AWS EC2 Ubuntu (t3.small) | WireGuard server + Nextcloud (Docker) | Public IP / 10.0.0.1 |
| Mac laptop | WireGuard client, browser, Wireshark | 10.0.0.2 |

Tunnel subnet: 10.0.0.0/24. WireGuard: UDP 51820. Nextcloud: 10.0.0.1:8080 (VPN only).
