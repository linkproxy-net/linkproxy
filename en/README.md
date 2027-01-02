# LinkProxy Official Documentation (v2.5.0)

LinkProxy is an enterprise-grade, high-performance Stratum / EthProxy routing gateway engineered for cryptocurrency mining farms, hashrate hosting operators, and cross-border network relay. Built on a high-concurrency Go core and a modern Web console (supporting both desktop and **mobile portrait responsive layouts**), LinkProxy delivers zero-hashrate-loss routing, anti-DPI Stealth WSS encrypted tunnels, and enterprise security at 10,000+ concurrent miners per node.

---

## Overview & Core Capabilities

- **49 Built-In Coin Presets + Custom Tickers**: Covers BTC, BCH, LTC (including DOGE/BEL merge mining), KAS, ZEC (ZIP-301), ETC, ETHW, PRL, QTC, QUBIT, ALEO, ALPH, XMR, and more across ASIC / GPU / CPU fleets, plus `ANY_COIN` universal pass-through mode.
- **Single-Port Multi-Protocol Ingestion**: Selecting `SSLMIX` on a downstream port simultaneously accepts plaintext TCP, standard SSL/TLS, and Stealth HTTPS/WSS encrypted tunnel streams; upstream pool dialing supports 6 modes (`AUTO` / `TCP` / `SSL` / `SSL_NOSNI` / `DNS_TCP` / `DNS_SSL`).
- **Out-of-the-Box Anti-Ban & Seamless Fee Switching**: Built-in **persistent warm fee slot pool (`FeeSlotPool`)**, **provider-wide outbound dial pacing & 0-byte FIN circuit breaker (`OutboundGovernor`)**, **lossless Coinbase Prefix Splicing**, and **10ms paced sync / native handshake tickets** protect miners from hashboard resets and mitigate ViaBTC and pool IP bans without manual tuning.
- **Next-Gen Stealth Encrypted Tunnel (Stealth WSS)**: Eliminates detectable plaintext magic headers by using standard `TLS 1.2+` + `SPKI SHA-256` certificate pinning + nginx 404 probe decoy, with **Zstd (90%+ compression)** and **Snappy** dual engines; zero-config single-binary clients natively support **Linux and Windows 7–11**.
- **Hosting Ops & Enterprise Security**: Visual multi-wallet fee splitting, live per-miner hot fee overrides, malware blacklist silent rescue redirection, **Customer Read-Only Observer Links**, **Multi-Node Cluster Control**, **Secondary Password + TOTP 2FA + Prometheus `/metrics`**, and read-only Configuration Audit logs.

---

## Seven Core Console Modules

After signing in to the Web console, the top navigation bar provides 7 operational modules (with instant **中文 / EN** language toggle and one-click **Hot Restart**):

| Module | Core Purpose | Chapter |
| :--- | :--- | :--- |
| **Port Overview** | Create/clone/lock/star ports, live primary/backup pool ping tests, FX/RMS/CSV migration import/export, drill into per-port miners & fee details | [03. Port Management](03_ports_and_pools.md) / [04. Fee Routing](04_fee_mining.md) |
| **Global Miners** | Search all online/offline/abnormal miners across ports, group by wallet, live hot-edit fee ratio per miner/wallet, inspect hashrate charts & 5-tab diagnostics | [04. Fee Routing](04_fee_mining.md) / [07. Security & Logs](07_security_defense.md) |
| **Cluster Control** | Centrally monitor hashrate, miner counts, and health across multiple LinkProxy child nodes via static scoped `X-API-Key`, and push batch configs | [02. Topologies & Cluster](02_architecture.md) |
| **NetSwap (L4)** | Layer-4 TCP/TLS high-speed port forwarding with zero protocol parsing and a built-in real-time protocol sniffer | [02. Topologies & Cluster](02_architecture.md) |
| **Runtime Logs** | Live global critical event feed (2-minute offline/reconnect damping) and system logs with export | [07. Security & Logs](07_security_defense.md) |
| **Tunnel Client** | Port mapping manager, live node telemetry, Linux one-liner installer, Win7–11 zero-config downloads, remote mapping hot-push & remote restart | [05. Encrypted Tunnel](05_encrypted_tunnel.md) |
| **Settings** | Basic settings, Account & Cluster API key, Security & Observer Links, Multi-channel Alerts, Clone Backup/Restore, System Info & Hot Upgrade, Config Audit | [07. Security & Logs](07_security_defense.md) |

---

## Recommended Network Topologies

### Topology 1: LAN / Cloud Direct Gateway (Best for Low-Latency Links)
```text
[Miner Fleet] ── (TCP / SSL) ──► [LinkProxy Server] ── (Strict 1:1 Sessions) ──► [Upstream Pool]
```

### Topology 2: Cross-Border Stealth WSS Encrypted Tunnel (Anti-Loss, Anti-DPI, 90%+ Bandwidth Savings)
```text
[Farm Miners] ──► [Local linkproxy-tunnel] ══ (Stealth WSS + Zstd/Snappy) ══► [Offshore LinkProxy] ──► [Upstream Pool]
```

### Topology 3: Multi-Node Cluster Control + Customer Read-Only Observer Hosting
```text
[Primary LinkProxy (Cluster Control)] ── (X-API-Key) ──► [Multi-Region Child Nodes]
[Hosted Client Mobile / Browser]      ── (Observer Link) ──► [Port/Wallet-Isolated Hashrate View]
```

---

## Quick Navigation by Scenario

- **First-time deployment**: Read [01. Installation & Quick Start](01_quickstart.md) → [03. Port Management, Protocols & Migration](03_ports_and_pools.md)
- **Fee splitting & VIP exemptions**: See [04. Fee Routing, Multi-Wallet & Pool Mode](04_fee_mining.md)
- **Cross-border tunnel & Win7–11 client**: See [05. Stealth WSS Encrypted Tunnel Guide](05_encrypted_tunnel.md)
- **Anti-hijack admission & expert directives**: See [06. Advanced Settings, Anti-Hijack & Directives](06_advanced_vardiff.md)
- **Security hardening, Observer Links & alerts**: See [07. Security Hardening, Alerts, Audit & Monitoring](07_security_defense.md)
- **49-coin matrix & rig setup examples**: See [08. Supported Coins & Miner Configuration Examples](08_coins_matrix.md)
- **Connectivity, rejects, ViaBTC anti-ban & CLI recovery**: See [09. Troubleshooting & Emergency Recovery FAQ](09_faq_troubleshooting.md)
