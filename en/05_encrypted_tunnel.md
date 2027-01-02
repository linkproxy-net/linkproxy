# 05. Stealth WSS Encrypted Tunnel Guide

When your mining farm operates across cross-border links with heavy packet loss / TCP retransmissions (causing stale shares on block switches) or ISP DPI traffic interference, deploy LinkProxy v2.5.0's built-in **Stealth HTTPS/WebSocket (Stealth WSS) Encrypted Tunnel**.

---

## Stealth HTTPS/WSS Architecture & Dual Compression Engines

### 1. Next-Gen Anti-DPI Architecture (Stealth WSS)
- **Zero Plaintext Magic Headers**: Eliminates detectable plaintext `ZSDT` headers and custom ALPN strings by running over standard **`TLS 1.2+` (`ALPN: http/1.1`) + RFC 6455 binary WebSocket upgrade**;
- **Mutual Cryptographic Authentication**: Clients embed the server's **`SPKI SHA-256` certificate pin** and `AuthToken`, completing identity verification via RFC 5705 TLS Exporter HMAC proofs to defeat MITM interception and unauthorized leeching;
- **nginx-Grade Active-Probe Decoy**: Unauthenticated HTTP/HTTPS probes against the tunnel port receive responses identical to standard `nginx` `404 Not Found` / `400 Bad Request` pages;
- **Optional Custom Domain & Automated ACME TLS**: Configure a custom tunnel domain (`TunnelDomain`), WebSocket path (`TunnelWSPath`, default `/ws`), and Let's Encrypt ACME auto-issuance under **Settings → Security** to present a publicly trusted HTTPS certificate chain.

### 2. Choosing Between Zstd and Snappy (Selectable in Tunnel Client UI)

| Compression Engine | Measured Ratio | Memory & CPU Profile | Best Fit |
| :--- | :--- | :--- | :--- |
| **⚡ Zstd (Default Recommended)** | **90% ~ 99%** (Maximum bandwidth savings) | ~`0.45 ~ 0.56 MiB` per active stream with low-latency `Flush()` | Metered cross-border VPS links and bandwidth-constrained high-concurrency farms (size server RAM accordingly). |
| **🚀 Snappy** | **~65% ~ 75%** | Borrows buffers via `sync.Pool`; **0 B resident memory for idle streams**, minimal CPU | Low-RAM industrial PCs, 32-bit Win7 hosts, or ultra-high rig counts on compact nodes. |

---

## Step 1: Configure Port Mappings

1. Ensure the LinkProxy server has business ports created for your target coins with downstream protocol set to **`SSLMIX`** (or dedicated **`ZSTD-TLS`**);
2. Open **Tunnel Client** → **Port Mappings** in the left menu;
3. Add one or more mappings and save (e.g., local farm listen `:3333` → remote server `your-server.com:10510`; local `:3334` → remote `your-server.com:10690`);
4. Select your preferred compression engine (`⚡ Zstd` or `🚀 Snappy`).

> **Note**: Each local listen port on the same farm relay host must be unique (an OS cannot bind two listeners to the same port).

---

## Step 2: Deploy via Linux One-Liner or Zero-Config Binaries

Choose the fastest deployment method for your local farm relay host:

### Option A: Linux Farm Host — One-Liner Script (Strongly Recommended)
1. Switch to **One-Click Script** and copy the generated command (contains a **15-minute single-use HMAC download token** embedding your current port mappings, SPKI pin, and compression engine);
2. Paste and run on your local Linux industrial PC or soft-router: the script downloads the customized binary, verifies its **SHA-256 checksum**, cleanly replaces any previous process, and launches it in the background with `nohup ./linkproxy-tunnel > tunnel.log 2>&1 &`.

### Option B: Zero-Config Single-Binary Downloads
Switch to **Client Download** to download a ready-to-run binary with embedded mappings, SPKI fingerprint, and auth token:

- **Linux 64-bit**: Download single binary **`linkproxy-tunnel`**, upload to your local Linux host, and run:
  ```bash
  chmod +x linkproxy-tunnel
  nohup ./linkproxy-tunnel > tunnel.log 2>&1 &
  ```
- **Windows (Win7 ~ Win11 / Server 2008 R2+)**: Download **`linkproxy-tunnel-windows.zip`** and extract **`linkproxy-tunnel.exe`**:
  - Built with **Go 1.20.14 32-bit windowless GUI (`-H=windowsgui`) standard PE** with **no UPX packer**, natively compatible with Windows 7 (32/64-bit) through Windows 11 and clean under Windows Defender;
  - Double-click to run silently in the background (no console window), or add it to Windows Startup;
- Finally, point your farm LAN miners to **`LOCAL_RELAY_LAN_IP:LOCAL_MAPPED_PORT`** (for example, `stratum+tcp://192.168.1.50:3333`).

---

## Step 3: Live Node Telemetry, Hot-Push Mappings & Remote Restart

Open **Tunnel Client → Online Nodes** on the server to manage all remote farm relay nodes centrally:

- View each node's egress IP, uptime, connected miner count, active compression engine badge (`⚡ Zstd` / `🚀 Snappy`), and live RX/TX traffic;
- **Hot-Push Updated Port Mappings**: After adding or modifying remote ports, select online nodes and push updated mappings over the encrypted bidirectional control channel (protected by replay-resistant clock verification) without SSHing into farm hosts;
- **Remote Restart / Force Disconnect**: Trigger graceful restarts or force-disconnect individual or batched tunnel clients remotely.

---

## Client CLI Flags & Ultra-Large Farm Scaling (`-max-streams`)

Each port mapping maintains a persistent TLS/WSS + `yamux` multiplexed tunnel supporting up to **`4096` concurrent miner streams** by default. **If a single mapping serves more than 4,096 miners, you MUST pass `-max-streams` when launching `linkproxy-tunnel`** (the server automatically relaxes its side in alignment with port `MaxConnectionsPerIP`).

Common CLI override flags (zero-config downloads require no arguments unless overriding settings or scaling past 4,096 miners):

| Flag | Description |
| :--- | :--- |
| `-local` / `-remote` | Manually specify a single local listen address and remote server endpoint (e.g. `-local 0.0.0.0:3333 -remote 203.0.113.10:10510`) |
| `-compress` | Compression codec: `zstd` (default) or `snappy` |
| `-pin` / `-token` | Server certificate `SPKI SHA-256` hex pin and tunnel auth token |
| `-sni` / `-wspath` | Custom TLS SNI / Host domain and WebSocket path (default `/ws`) |
| `-verify-ca` | Enable system root CA chain verification when using ACME public domain certificates (combinable with `-pin`; incompatible with `-legacy-zsdt`) |
| `-max-streams` | Max concurrent miner streams per mapping (`0` = default `4096`, max `1000000`; required for >4,096 rigs per mapping, e.g. `-max-streams 10000`) |
| `-reset-pin` | Clears cached TOFU pins in `tunnel_pins.json` (run once after server cert rotation; never leave permanently in startup scripts) |
| `-legacy-zsdt` | Legacy protocol fallback solely for older `ZSTD-TLS` dedicated ports (not recommended for new deployments) |
