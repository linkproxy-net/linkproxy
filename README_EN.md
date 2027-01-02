<div align="center">
  <a href="https://github.com/linkproxy-net/linkproxy">
    <img src="images/logo.png" alt="LinkProxy Logo" width="128" height="128" />
  </a>

  <h1>LinkProxy</h1>

  <p>
    <strong>Enterprise High-Performance Multi-Coin Stratum / EthProxy Gateway &amp; Tunnel Service</strong>
  </p>

  <p align="center">
    <a href="README.md">简体中文</a>
    ·
    <strong>English</strong>
    ·
    <a href="https://linkproxy-net.github.io/linkproxy/">在线手册 (中文)</a>
    ·
    <a href="https://linkproxy-net.github.io/linkproxy/en/">Online Manual (EN)</a>
    ·
    <a href="https://linkproxy-net.github.io/gpu-overclock-database/">⚡ GPU Overclock Database</a>
  </p>

  <p align="center">
    <a href="https://github.com/linkproxy-net/linkproxy/releases/latest"><img src="https://img.shields.io/badge/Release-v2.5.1-blue.svg?style=flat-square" alt="Version"></a>
    <a href="https://linkproxy-net.github.io/linkproxy/en/"><img src="https://img.shields.io/badge/Docs-Online%20Manual-brightgreen.svg?style=flat-square" alt="Docs"></a>
    <img src="https://img.shields.io/badge/Protocol-Stratum%20%7C%20EthProxy-success.svg?style=flat-square" alt="Protocol">
    <img src="https://img.shields.io/badge/Platform-Linux%20%7C%20Windows-lightgrey.svg?style=flat-square" alt="Platform">
    <img src="https://img.shields.io/badge/License-MIT-orange.svg?style=flat-square" alt="License">
    <a href="https://t.me/+fKG-u6OEDexlMDIx"><img src="https://img.shields.io/badge/Telegram-Community-2CA5E0?logo=telegram&logoColor=white&style=flat-square" alt="Telegram"></a>
  </p>
</div>

---

## What is LinkProxy

LinkProxy is an enterprise-grade PoW mining gateway engineered for large-scale mining operations, hashrate hosting providers, and cross-border routing. It provides strict 1:1 Stratum protocol state-machine alignment, zero-latency stealth fee switching, dynamic difficulty alignment (VarDiff), encrypted tunnel transport, and a modern Web management console.

<div align="center">
  <img src="images/architecture.svg" alt="LinkProxy Architecture" width="100%"/>
</div>

---

## Core Capabilities

| Capability | Description |
| :--- | :--- |
| **Strict 1:1 Stratum Mapping** | Maintains a dedicated physical Stratum session per miner. Avoids session multiplexing, eliminating upstream task collisions and VarDiff storms. |
| **Seamless Fee Transitions & Warm Slot Pool** | Built-in persistent warm `FeeSlotPool` (zero handshake storms), 10ms paced sync, lossless Coinbase Prefix Splicing, and native handshake tickets for specialized ASIC firmwares. |
| **Dual-Layer Outbound Anti-Ban (`OutboundGovernor`)** | Provider-level outbound dial pacing (default 25/s, tunable 5–100/s) and `<2.5s` 0-byte immediate-FIN exponential circuit breaker to mitigate ViaBTC and pool IP bans on mass reconnects. |
| **O(1) Duplicate & Stale Pre-Filtering** | Sliding window deduplication (`RecentShareTracker`) and cross-parent stale suppression protect rigs from upstream penalties. |
| **Stealth HTTPS/WSS Anti-DPI Tunnel** | Standard `TLS 1.2+` (`ALPN: http/1.1`) + RFC 5705 exporter auth + `SPKI SHA-256` pinning + nginx 404 probe decoy, with **Zstd (90%+ compression)** and **Snappy** engines; single-binary clients support Linux & Windows 7–11. |
| **Enterprise Ops & Multi-Device Console** | 49 built-in coin presets + custom coins, Multi-Node Cluster Control (`X-API-Key`), L4 NetSwap + sniffer, Read-Only Customer Observer Links, mobile portrait responsive UI, Secondary Password, TOTP 2FA, and Prometheus `/metrics`. |

---

## 💡 Why LinkProxy? (Comparison with Legacy Proxies)

| Dimension | Legacy Proxies (minerProxy / Early Clones) | LinkProxy v2.5.0 Enterprise Gateway |
| :--- | :--- | :--- |
| **Session Discipline** | Multiplexing multiple rigs onto one upstream socket; causes task collisions | **Strict 1:1 Stratum session mapping** per physical miner |
| **Pipeline & Fee Stability** | Repeated short fee dials & abrupt job flushes; triggers S19/S21 resets & bans | **Warm `FeeSlotPool` + 10ms sync + Coinbase Prefix Splicing + Special-ASIC tickets** |
| **Anti-Ban & Share Hygiene** | Unthrottled reconnect floods & blind forwarding of malformed/duplicate shares | **Provider-wide dial pacing + FIN circuit breaker + ViaBTC frame guards + O(1) dedup** |
| **Network Flapping Grace** | Instant offline marking and graph reset; noisy false alarms | **3-minute grace cache + 2-minute alert damping**; smooth reconnect preserves stats |
| **Encrypted Tunneling** | Plaintext headers detectable by DPI or complex third-party proxy setups | **Stealth HTTPS/WSS tunnel (nginx 404 decoy) + Zstd(90%+)/Snappy**, Win7–Win11 ready |
| **Console & Hosting Ops** | Weak defaults, no 2FA, no audit trail, no client read-only dashboard | **Random strong creds + bcrypt + Secondary Password + TOTP + IP Whitelist (404) + Observer Links + Cluster Control** |
| **Multi-Coin Support** | Limited to legacy PoW; fails on modern algorithms or ticker collisions | **49 built-in coin presets + custom tickers** (PRL, QTC/QUBIT isolated, ZEC ZIP-301, Kaspa, etc.) |

---

## Quick Start

### 1. Linux One-Click (Ubuntu / Debian / CentOS / Rocky)

Run the following command to download, install, and register systemd auto-start service:

```bash
curl -fsSL https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo LP_LANG=en bash
```

After installation:
- **Web Console**: `http://YOUR_SERVER_IP:PORT/ui/` (random initial port & strong random admin credentials printed once on first boot)
- **CLI Manager**: Type `linkproxy` in any terminal (option `[9]` resets credentials, changes Web port, or disables IP whitelist).

### 2. Windows 64-bit

1. Download `linkproxy-windows-amd64.zip` from [Releases](https://github.com/linkproxy-net/linkproxy/releases/latest).
2. Extract the archive (e.g. to `D:\LinkProxy`).
3. Run `start.bat` for interactive console mode.
4. For production background auto-start, right-click `install-service.bat` and select **Run as Administrator**.
5. Open `http://127.0.0.1:10010/ui/` in your browser.

---

## Documentation Navigation

Comprehensive guides are available at the **[LinkProxy Online Documentation Manual](https://linkproxy-net.github.io/linkproxy/en/)**:

| Topic | Guide Link | Key Content |
| :--- | :--- | :--- |
| **01. Quick Start** | [Installation Guide](https://linkproxy-net.github.io/linkproxy/en/01_quickstart.html) | Hardware & memory sizing, Linux & Windows service setup, first login |
| **02. Topologies & Cluster** | [Networking Schemes](https://linkproxy-net.github.io/linkproxy/en/02_architecture.html) | Direct gateway, Stealth WSS tunnel, L4 NetSwap, Cluster Control & Observer Links |
| **03. Ports & Protocols** | [Port Management](https://linkproxy-net.github.io/linkproxy/en/03_ports_and_pools.html) | Downstream (`SSLMIX`/`ZSTD-TLS`) & 6 upstream protocols, AutoSwitchBack, FX/RMS/CSV import |
| **04. Fee & Pool Mode** | [Fee & PayList](https://linkproxy-net.github.io/linkproxy/en/04_fee_mining.html) | Same-pool vs cross-pool, multi-wallet tabs, live per-miner overrides, unified wallet/worker mode |
| **05. Encrypted Tunnel** | [Tunnel Guide](https://linkproxy-net.github.io/linkproxy/en/05_encrypted_tunnel.html) | Stealth WSS anti-DPI, Zstd/Snappy engines, one-liner script & Win7–11 clients, `-max-streams` |
| **06. Advanced & Directives** | [Advanced Tuning](https://linkproxy-net.github.io/linkproxy/en/06_advanced_vardiff.html) | 8 built-in kernel protections, anti-hijack admission, `SpecialPoolRules` & `AdvanceParams` |
| **07. Security & Monitoring** | [Security Defense](https://linkproxy-net.github.io/linkproxy/en/07_security_defense.html) | Secondary password, TOTP 2FA, IP whitelist, Observer links, Prometheus `/metrics`, alerts & audit |
| **08. Supported Coins** | [Coin Matrix](https://linkproxy-net.github.io/linkproxy/en/08_coins_matrix.html) | 49 built-in coin presets, `QTC`/`QUBIT` & `QUAI` isolation, ASIC/GPU/CPU rig configs |
| **09. Troubleshooting** | [FAQ & Troubleshooting](https://linkproxy-net.github.io/linkproxy/en/09_faq_troubleshooting.html) | Connectivity checks, stale vs invalid vs fee rejects, ViaBTC anti-ban & CLI recovery flags |

---

## ⚡ Hardware & Third-Party Firmware Compatibility Matrix

LinkProxy has been extensively benchmarked on live mining hardware across mainstream ASIC controller state machines and third-party overclocking/undervolting firmware, ensuring **zero hashboard resets, zero chip restarts, and zero packet loss** during routine operations and failover transitions:

| Category | Brand / Firmware / Miner | Supported Models & Key Features |
| :--- | :--- | :--- |
| **Mainstream ASICs** | **Bitmain Antminer** | • S21 / S21 XP / S21 Pro / S19 / S19 Pro / S19 XP / S19j Pro / T21 / T19<br>• Scrypt: L9 / L7 / L3+ series<br>• Etchash: E9 / E9 Pro (strict 8-byte hex Nonce normalization)<br>• Kaspa: KS5 / KS5 Pro / KS3; Alephium: AL3 |
| | **MicroBT Whatsminer** | • M50 / M50S / M50S++ / M30S / M30S+ / M30S++ / M20S series (Hydro & Air-cooled)<br>• Whatsminer-specific handshake sequencing to eliminate timeout and deadlocks |
| | **Canaan Avalon** | • A1566 / A1466 / A1346 / A1246 series<br>• Strictly ordered `mining.authorize` and difficulty packet sequencing |
| | **IceRiver** | • KS5L / KS3M / KS3 / KS2 / KS1 / KS0 Pro / KS0 (Full Kaspa fleet)<br>• AL0 / AL1 (Alephium fleet) low-latency streaming optimization |
| | **Jasminer / iPollo / Innosilicon / Goldshell** | • **Jasminer**: X16-Q / X16-P / X4 Etchash ASIC chip compatibility<br>• **iPollo**: V1 / V1 Mini series<br>• **Innosilicon**: A11 / A10 Pro / T3+ / T2T<br>• **Goldshell**: AL-BOX / KA-BOX / MINI-DOGE / E-XB |
| **Custom Overclocking Firmware** | **Vnish Firmware** | • Industry-standard S19/S21 aftermarket firmware with auto-tuning and voltage scaling<br>• 100% transparent telemetry with zero disconnection during fee transitions |
| | **Braiins OS / Braiins OS+ (BOS)** | • Enterprise open-source firmware, full Stratum V1 standard compliance |
| | **Hiveon ASIC Firmware** | • HiveOS mining fleet management firmware with synchronized batch switching |
| | **MSKminer / Mara / LuxOS** | • Native telemetry compatibility for high-frequency industrial mining firmware |
| | **Factory OEM Firmware** | • 100% compatible with Bitmain, MicroBT Whatsminer, and Canaan Avalon stock firmware |
| **GPU & CPU Computing Rigs** | **GPU Mining Software** | • **SRBMiner-MULTI**: Day-1 optimized miner for PRL (Pearlhash) & QTC (Quantus)<br>• **lolMiner / GMiner / T-Rex / TeamRedMiner / NBMiner / Rigel / BzMiner**: Full GPU fleet support for ETC, RVN, Kaspa, ALPH, IRON |
| | **CPU Mining Software** | • **XMRig**: Ultra-fast Stratum connection for Monero (XMR), Zephyr (ZEPH), QTC |

---

## 🌐 Supported Mining Pools & Ecosystem Compatibility

LinkProxy is benchmarked and verified against top mining pools globally for zero packet drops, 10ms seamless fee synchronization, and ultra-low reject rates:

| Pool Category | Verified Mining Pools | Key Optimizations & Architectural Parity |
| :--- | :--- | :--- |
| **Tier-1 Mining Pools** | **F2Pool**, **ViaBTC**, **AntPool**, **Binance Pool**, **Poolin** | • **ViaBTC**: Resolves pre-auth difficulty push race condition for Avalon and Whatsminer ASICs<br>• **F2Pool**: Full session state alignment with 10ms pacing and optional Kaspa difficulty tuning<br>• **AntPool / Binance**: Native support for observer links, worker sub-accounts, and proportion-based multi-wallet routing |
| **Fast-Listing & Altcoins** | **Kryptex Pool**, **WoolyPooly**, **HeroMiners**, **2Miners**, **HummerPool** | • **Kryptex**: Full regional cluster support with automated failover routing<br>• **Trending Altcoins**: Day-1 support for **PRL (Pearlhash)**, **QTC (Quantus)**, **Kaspa**, **ALPH** and emerging PoW coins<br>• **Low-Latency Pipeline**: Dedicated streaming pipeline for rapid-block coins |
| **Global & Institutional** | **Foundry USA**, **EMCD**, **NiceHash**, **MiningPoolHub**, **Pool-X** | • **NiceHash**: Strict compliance with Stratum/SSL standards and dynamic session subscription<br>• **Cross-Border Optimization**: Adaptive TCP KeepAlive and BBR congestion tuning for high-latency intercontinental links |

---

## Supported Coins & Algorithms

<details>
<summary><strong>Click to expand full algorithm &amp; coin matrix</strong></summary>

| Algorithm | Supported Coins | Typical Hardware |
| :--- | :--- | :--- |
| **Pearlhash** | PRL (Pearl) | RedPearl, SRBMiner, custom GPU nodes |
| **Quantus PoW** | QTC (Quantus) | Quantus GPU / CPU compute nodes |
| **SHA256d** | BTC, BCH, BSV, FB (Fractal), QUAI, XEC, DGB | Antminer S19 / S21, Whatsminer M30 / M50, Avalon |
| **Scrypt** | LTC, DOGE, BEL, QUAI-Scrypt | Antminer L7 / L9, Goldshell series |
| **kHeavyHash** | KAS (Kaspa) | Antminer KS3 / KS5, IceRiver series |
| **Equihash** | ZEC, ZEN | Antminer Z11 / Z15 series |
| **Etchash / Ethash** | ETC, ETHW, OCTA | GPU Rigs, Jasminer, iPollo ASIC |
| **KawPow** | RVN, QUAI-KawPow, XNA / NEURAL | NVIDIA / AMD GPU Rigs |
| **FishHash** | IRON (Iron Fish) | GPU compute nodes |
| **XelisHash** | XEL (Xelis) | Modern GPU Rigs |
| **Autolykos2** | ERG (Ergo) | GPU compute nodes |
| **Octopus** | CFX (Conflux) | GPU Rigs |
| **NexaPow** | NEXA | GPU Rigs |
| **Blake3** | ALPH (Alephium) | IceRiver AL0/AL1, Antminer AL3 |
| **SHA3X / C29 / RX**| TARI (SHA3X, Cuckaroo29, RandomX) | ASIC, GPU and CPU compute nodes |
| **RandomX** | XMR (Monero), ZEPH (Zephyr), TARI-RX | AMD EPYC, Ryzen, Intel CPUs |
| **Legacy PoW** | SC, DASH, CKB, ALEO | Antminer D9/K7, GPU clusters |
| **Custom / Stratum**| Custom Stratum Tokens | All compatible hardware and software |

</details>

---

## 🛠️ Ecosystem Utilities

* 🌐 **[GPU Overclock Database](https://linkproxy-net.github.io/gpu-overclock-database/)**
  * **Quick Lookup**: Best overclock presets for popular GPUs and PoW algorithms (PRL, QTC, RVN, ETC, IRON, XEL, etc.).
  * **Multi-Platform Conversion**: Automatic memory clock offset conversion for Windows MSI Afterburner (prevents driver crashes) and one-click `--cclock / --mclock / --pl` miner launch arguments.
  * **Static Preset Index**: Fast browser lookup and JSON export across mainstream NVIDIA and AMD cards.

---

## Community & Support

- **Telegram Group**: [https://t.me/+fKG-u6OEDexlMDIx](https://t.me/+fKG-u6OEDexlMDIx)
- **Online Documentation**: [https://linkproxy-net.github.io/linkproxy/en/](https://linkproxy-net.github.io/linkproxy/en/)
- **Bug Reports & Feedback**: Please submit via GitHub Issues.

---

## License

Deployment scripts and documentation in this repository are licensed under the [MIT License](https://github.com/linkproxy-net/linkproxy/blob/main/LICENSE).
