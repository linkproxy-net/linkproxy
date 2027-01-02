# 02. Topologies, Cluster Control & L4 NetSwap

LinkProxy v2.5.0 offers four standardized production topologies tailored for different farm sizes, cross-border routes, and hosting models. You can deploy them standalone or combine them freely.

---

## Mode 1: LAN / Cloud Direct Gateway

### 1. Best Fit
- Direct latency from the mining farm or cloud VPS to the upstream pool is clean and below 80ms;
- You need single-node multi-coin routing, multi-wallet fee splitting, unified pool sub-account aggregation, or malware wallet protection.

### 2. Topology Diagram
```text
[Miner A (ASIC / GPU)] ──┐
[Miner B (ASIC / GPU)] ──┼──► [LinkProxy Server (SSLMIX)] ── (Strict 1:1 Sessions) ──► [Upstream Pool]
[Miner C (ASIC / GPU)] ──┘
```

### 3. Deployment Steps
1. Install LinkProxy on a local farm industrial PC or a nearby cloud VPS;
2. Open **Port Overview** → **+ Add Port** to create your coin port (recommended downstream: `SSLMIX`, upstream: `AUTO`);
3. Point your miners' pool URL to `stratum+tcp://PROXY_IP:LISTEN_PORT` (or `stratum+ssl://`).

---

## Mode 2: Cross-Border Stealth HTTPS/WSS Encrypted Tunnel

### 1. Best Fit
- Direct connections from the farm to offshore pools suffer from packet loss, TCP retransmission queues (causing stale shares on block transitions), or ISP DPI interference;
- You want high-ratio traffic compression (90%+ cross-border bandwidth savings) disguised as standard HTTPS traffic.

### 2. Topology Diagram
```text
[Farm Local LAN Miner Fleet]
        │  (Local LAN Plaintext Stratum TCP)
        ▼
[Farm Local Host / Soft-Router / Windows PC]
  Zero-config single binary: linkproxy-tunnel (.exe)
        │
        ║  Stealth WSS (Standard TLS 1.2+ / ALPN http/1.1 + SPKI Pinning)
        ║  Yamux Multiplexing + Zstd (90%+) / Snappy Stream Compression
        ▼
[Offshore VPS / Pool-Adjacent Cloud Host (LinkProxy Server)]
        │  (Low-Latency Direct Pool Connection)
        ▼
[Offshore Upstream Pool]
```

### 3. Key Advantages
- **Active-Probe Resistant**: Non-tunnel HTTP/HTTPS probes hitting the server port receive responses identical to standard `nginx` `404 Not Found` / `400 Bad Request` decoys;
- **Universal OS & Clean AV Compatibility**: The Windows client `linkproxy-tunnel.exe` is built with Go 1.20.14 32-bit standard PE (windowless GUI, no UPX packer), supporting **Windows 7 through Windows 11** cleanly without antivirus false positives. See [05. Stealth WSS Encrypted Tunnel Guide](05_encrypted_tunnel.md) for step-by-step setup.

---

## Mode 3: L4 NetSwap Forwarding & Multi-Hop Edge Pass-Through

When you need transparent Layer-4 forwarding **without parsing Stratum frames**, LinkProxy provides two high-speed options:

1. **NetSwap Module (L4 Port Forwarding)**:
   - Open **NetSwap** from the top bar and map `Local Listen Port → Target Host:Port` for zero-parsing TCP/TLS forwarding with optional connection rate limits;
   - Includes a **real-time protocol sniffer** that lets you capture, inspect, clear, or download raw packet logs during diagnostics.
2. **Port-Level Cascade Byte Pass-Through (`isFrontProxy`)**:
   - Ideal for multi-hop edge relay nodes (edge relay → backend primary LinkProxy): enable `Cascade Front-End Pure Byte Pass-Through` under **Advanced Settings → Low-Level Debug** (and optionally `Legacy FX 8-Byte XOR Edge Compatibility` when interoperating with legacy FX front nodes). The edge node forwards raw bytes at wire speed while the backend primary handles routing, telemetry, and fees.

---

## Mode 4: Multi-Node Cluster Control & Customer Observer Dashboards

### 1. Multi-Node Cluster Control (`Cluster Control` Module)
When operating LinkProxy nodes across multiple regions (e.g., Hong Kong, Singapore, North America):
- Generate a **static Cluster `X-API-Key`** under **Settings → Account** on each child node (strictly scoped by the server to only `/api/system/status`, `/api/stats`, and `/api/config/batch`; logs, backups, key rotation, and admin endpoints are explicitly denied);
- Open **Cluster Control** on your primary dashboard and add child node URLs and keys to monitor fleet-wide hashrate, miner totals, and system load from a single pane, with **batch port config deployment**.

### 2. Customer Read-Only Observer Links (`Observer Links`)
For hosting clients and partners who need real-time visibility without admin access:
- Create **Read-Only Observer Links** under **Settings → Security**, scoped strictly to **specific ports** or **specific client wallets**, with optional expiration dates, instant enable/disable toggles, and an optional dedicated **Observer Port (`observer_port`)**;
- Clients can open the link directly on mobile browsers (full portrait responsive UI) to view live hashrate charts, worker status, and shares with zero exposure of fee settings or admin controls.

---

## Miner Session Lifecycle Guarantees

- **Strict 1:1 Physical Sessions**: Every online miner maintains its own independent upstream Stratum connection so pools assign accurate per-rig VarDiff targets without task-space collisions.
- **3-Minute Graceful Offline Cache (`CleanOfflineWorker`)**: During transient pool disconnects, failovers, or WAN flaps, miners reconnecting within 3 minutes seamlessly resume their accumulated shares, reject counters, and hashrate history without creating duplicate zombie records.
- **45-Second Silent Stall Self-Healing & 0-Share Backup Pool Hibernation**: Automatically detects half-open stalled upstream sockets and recovers them; automatically hibernates zero-share Pool 2 / Pool 3 standby sockets so idle backup connections never waste upstream per-IP connection quotas.
