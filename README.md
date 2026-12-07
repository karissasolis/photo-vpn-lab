# Private Photo Server over WireGuard

A self-hosted photo server (Nextcloud in Docker) that is reachable only through a WireGuard VPN. Built as a solo computer-networks final project.

## Overview
Photographers often store large image files on third-party cloud services. This project hosts a private Nextcloud instance on an Ubuntu VM and exposes it only on the WireGuard tunnel address, so it cannot be reached without the VPN.

Originally planned for AWS EC2; after AWS Academy access ended, the server was moved to a local Ubuntu VM in UTM on a Mac.

## Topology
| Item | Value |
|---|---|
| Client | MacBook, WireGuard app, tunnel IP 10.0.0.2 |
| Server | Ubuntu VM in UTM (Emulated VLAN), tunnel IP 10.0.0.1 |
| VM LAN address | 10.0.2.15 (UTM Emulated VLAN) |
| Tunnel subnet | 10.0.0.0/24 |
| Nextcloud | http://10.0.0.1:8080 (VPN address only) |
| WireGuard port | UDP 51820 |

UTM port forwards: UDP host 51820 -> guest 51820; TCP host 2222 -> guest 22.
Client endpoint: `127.0.0.1:51820`.

Flow: Mac (WireGuard) -> 127.0.0.1:51820 -> UTM forward -> VM wg0 (10.0.0.1) -> Nextcloud :8080.

## Setup
1. Create the UTM VM (Ubuntu), set network mode to **Emulated VLAN**, add the port forwards above.
2. Copy and run the setup script:

scp -P 2222 scripts/setup-server.sh ubuntu@127.0.0.1:~
ssh -p 2222 ubuntu@127.0.0.1
sudo bash setup-server.sh

3. Fill in `configs/*.example` with your own keys and import the client config into the WireGuard app.
4. Start Nextcloud: `docker compose up -d` (see `docker-compose.yml`).
5. With the tunnel active, open http://10.0.0.1:8080.

## Packet capture

sudo bash scripts/capture.sh # on the VM, upload a photo during the 60 s
scp -P 2222 "ubuntu@127.0.0.1:/tmp/*.pcap" captures/

PCAP files are not committed (they contain plaintext HTTP inside the tunnel).

## Network Architecture
![Flow diagram](docs/flow-diagram.png)

## Evidence
| File | Shows |
|---|---|
| screenshots/01-utm-network-settings | UTM Emulated VLAN and port forwards |
| screenshots/02-wireguard-tunnel-active | Active tunnel with handshake |
| screenshots/03-nextcloud-login | Nextcloud over the tunnel |
| screenshots/04-nextcloud-travel-folder | Five uploaded sample photos |
| screenshots/05-wireshark-encrypted.jpg | UDP/51820 WireGuard packets, encrypted payload |
| screenshots/06-wireshark-decrypted.jpg | HTTP PUT/201 seen inside the tunnel on wg0 |
| screenshots/07-tunnel-off-fail.jpeg | Server unreachable without VPN |
| screenshots/08-ping.jpeg | Ping to 10.0.0.1 |
| screenshots/09-wg-show.jpeg | Server peer and handshake |

## Troubleshooting
- UTM **Shared Network**: plain UDP reached the VM but WireGuard packets did not. Switching to **Emulated VLAN** with explicit port forwards fixed it.
- `zsh: no matches found` on `scp`: quote the remote path, `"ubuntu@127.0.0.1:/tmp/*.pcap"`.
- `capture.sh: No such file`: the script must exist on the VM, not just the Mac.

## Limitations
- Nextcloud uses HTTP inside the tunnel; the tunnel provides the encryption.
- Single client, local lab only.

## Security
No private keys, real configs, PCAPs, or credentials are committed (see `.gitignore`).