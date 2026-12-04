<div align="center">
  <a href="https://github.com/linkproxy-net/linkproxy">
    <img src="images/logo.png" alt="LinkProxy Logo" width="128" height="128" />
  </a>

  <h1>LinkProxy</h1>

  <p>
    <strong>Enterprise High-Performance Multi-Coin Stratum / EthProxy Gateway &amp; Tunnel Service</strong>
  </p>

  <p align="center">
    <a href="README.md">绠€浣撲腑鏂?/a>
    路
    <strong>English</strong>
    路
    <a href="https://linkproxy-net.github.io/linkproxy/">鍦ㄧ嚎鎵嬪唽 (涓枃)</a>
    路
    <a href="https://linkproxy-net.github.io/linkproxy/#/en/">Online Manual (EN)</a>
    路
    <a href="https://linkproxy-net.github.io/gpu-overclock-database/">鈿?GPU Overclock Database</a>
  </p>

  <p align="center">
    <a href="https://github.com/linkproxy-net/linkproxy/releases/latest"><img src="https://img.shields.io/badge/Release-v2.2.159-blue.svg?style=flat-square" alt="Version"></a>
    <a href="https://linkproxy-net.github.io/linkproxy/#/en/"><img src="https://img.shields.io/badge/Docs-Online%20Manual-brightgreen.svg?style=flat-square" alt="Docs"></a>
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
| **Strict 1:1 Stratum Mapping** | Maintains dedicated physical Stratum session per miner. Avoids session multiplexing, eliminating Extranonce collisions and VarDiff storms. |
| **Zero-Latency Stealth Fee Switching** | Reverse-engineered 10ms pacing synchronization aligned with ASIC hardware state machines. **0 hashrate dips, 0 chip resets, 0 deadlocks**. |
| **O(1) Duplicate Pre-Filtering** | Sliding window deduplication tracker (`RecentShareTracker`) intercepts duplicate/stale shares locally, protecting miners from pool bans. |
| **3-Minute Offline Grace Cache** | Seamlessly preserves cumulative shares and hashrate curves across transient network drops and pool reconnections. |
| **One-Click Port Cloning** | Deep-copies existing port configurations (primary/backup pools, fee rates, whitelists) to launch new ports in seconds. |
| **VIP Zero-Fee Whitelist** | Exclude VIP client sub-accounts or test rigs with O(1) hash lookup (`FilterWallet`). |
| **Zero-Config Encrypted Tunnel** | Bidirectional TLS/AES-GCM encrypted tunnel with stream compression reduces public bandwidth usage by 60%~75%. |

---

## 馃挕 Why LinkProxy? (Comparison with Legacy Proxies)

| Dimension | Legacy Proxies (minerProxy / Early Clones) | LinkProxy Enterprise Gateway |
| :--- | :--- | :--- |
| **Session Discipline** | Dirty multiplexing over a single Stratum socket; causes Extranonce collisions | **Strict 1:1 Stratum session mapping** per physical miner |
| **Fee Switching & Stability** | Crude `clean_jobs: true` injection; causes Antminer S19/S21 hashboard resets | **10ms pacing synchronization**; **0 chip resets, 0 hashrate drops** |
| **Duplicate Share Pre-filtering** | No local interception; forwards blindly to pool, triggering bans | **O(1) sliding window tracker (`RecentShareTracker`)** local filtering |
| **Network Flapping Grace** | Instant offline marking and graph reset; noisy false alarms | **3-minute grace cache**; smooth reconnect preserves lifetime stats |
| **Encrypted Tunneling** | Requires third-party software; complex configuration | **Native zero-config TLS/AES-GCM tunnel** with live monitoring |
| **Fee Transparency** | Hidden dark fees / progressive cuts up to 1%~3% | **Flat 0.2% fee**, free for personal miners, 100% transparent |
| **New Coin Support** | Limited to legacy PoW; fails on modern dynamic algorithms | Native support for **PRL (Pearlhash)**, **QTC (Quantus)**, **Kaspa**, etc. |

---

## Quick Start

### 1. Linux One-Click (Ubuntu / Debian / CentOS / Rocky)

Run the following command to download, install, and register systemd auto-start service:

```bash
curl -fsSL https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo ML_LANG=en bash
```

After installation:
- **Web Console**: `http://YOUR_SERVER_IP:10010/ui/`
- **Default Username**: `admin`
- **Default Password**: `admin`
- **CLI Manager**: Type `linkproxy` in any terminal to open the management menu.

### 2. Windows 64-bit

1. Download `linkproxy-windows-amd64.zip` from [Releases](https://github.com/linkproxy-net/linkproxy/releases/latest).
2. Extract the archive (e.g. to `D:\LinkProxy`).
3. Run `start.bat` for interactive console mode.
4. For production background auto-start, right-click `install-service.bat` and select **Run as Administrator**.
5. Open `http://127.0.0.1:10010/ui/` in your browser.

---

## Documentation Navigation

Comprehensive guides are available at the **[LinkProxy Online Documentation Manual](https://linkproxy-net.github.io/linkproxy/#/en/)**:

| Topic | Guide Link | Key Content |
| :--- | :--- | :--- |
| **01. Quick Start** | [Installation Guide](https://linkproxy-net.github.io/linkproxy/#/en/01_quickstart) | Hardware specs, Linux & Windows deployment, default credentials |
| **02. Topologies** | [Networking Schemes](https://linkproxy-net.github.io/linkproxy/#/en/02_architecture) | Local farm gateway vs cross-border encrypted tunnel |
| **03. Ports & Protocols** | [Port Management](https://linkproxy-net.github.io/linkproxy/#/en/03_ports_and_pools) | Protocol modes (SSLMIX, ECCP256MIX), primary/backup pool failover |
| **04. Fee Routing** | [Fee & PayList](https://linkproxy-net.github.io/linkproxy/#/en/04_fee_mining) | Multi-wallet percentage distribution, VIP zero-fee whitelist |
| **05. Encrypted Tunnel** | [Tunnel Guide](https://linkproxy-net.github.io/linkproxy/#/en/05_encrypted_tunnel) | Single-binary client deployment, traffic compression, remote restart |
| **06. Advanced VarDiff** | [Advanced Tuning](https://linkproxy-net.github.io/linkproxy/#/en/06_advanced_vardiff) | Starting difficulty, ViaBTC optimization, chip defense flags |
| **07. Security & Logs** | [Security Defense](https://linkproxy-net.github.io/linkproxy/#/en/07_security_defense) | Fail2Ban brute-force lock, 2-minute damping, per-miner diagnostics |
| **08. Supported Coins** | [Coin Matrix](https://linkproxy-net.github.io/linkproxy/#/en/08_coins_matrix) | 15+ coins setup, Antminer / Whatsminer / GPU rig config examples |
| **09. Troubleshooting** | [FAQ & Troubleshooting](https://linkproxy-net.github.io/linkproxy/#/en/09_faq_troubleshooting) | Connectivity checks, reject rate diagnostics, password reset |

---

## 鈿?Hardware & Third-Party Firmware Compatibility Matrix

LinkProxy has been extensively benchmarked on live mining hardware across mainstream ASIC controller state machines and third-party overclocking/undervolting firmware, ensuring **zero hashboard resets, zero chip restarts, and zero packet loss** during routine operations and failover transitions:

| Category | Brand / Firmware / Miner | Supported Models & Key Features |
| :--- | :--- | :--- |
| **Mainstream ASICs** | **Bitmain Antminer** | 鈥?S21 / S21 XP / S21 Pro / S19 / S19 Pro / S19 XP / S19j Pro / T21 / T19<br>鈥?Scrypt: L9 / L7 / L3+ series<br>鈥?Etchash: E9 / E9 Pro (strict 8-byte hex Nonce normalization)<br>鈥?Kaspa: KS5 / KS5 Pro / KS3; Alephium: AL3 |
| | **MicroBT Whatsminer** | 鈥?M50 / M50S / M50S++ / M30S / M30S+ / M30S++ / M20S series (Hydro & Air-cooled)<br>鈥?Whatsminer-specific handshake sequencing to eliminate timeout and deadlocks |
| | **Canaan Avalon** | 鈥?A1566 / A1466 / A1346 / A1246 series<br>鈥?Strictly ordered `mining.authorize` and difficulty packet sequencing |
| | **IceRiver** | 鈥?KS5L / KS3M / KS3 / KS2 / KS1 / KS0 Pro / KS0 (Full Kaspa fleet)<br>鈥?AL0 / AL1 (Alephium fleet) low-latency streaming optimization |
| | **Jasminer / iPollo / Innosilicon / Goldshell** | 鈥?**Jasminer**: X16-Q / X16-P / X4 Etchash ASIC chip compatibility<br>鈥?**iPollo**: V1 / V1 Mini series<br>鈥?**Innosilicon**: A11 / A10 Pro / T3+ / T2T<br>鈥?**Goldshell**: AL-BOX / KA-BOX / MINI-DOGE / E-XB |
| **Custom Overclocking Firmware** | **Vnish Firmware** | 鈥?Industry-standard S19/S21 aftermarket firmware with auto-tuning and voltage scaling<br>鈥?100% transparent telemetry with zero disconnection during fee transitions |
| | **Braiins OS / Braiins OS+ (BOS)** | 鈥?Enterprise open-source firmware, full Stratum V1 standard compliance |
| | **Hiveon ASIC Firmware** | 鈥?HiveOS mining fleet management firmware with synchronized batch switching |
| | **MSKminer / Mara / LuxOS** | 鈥?Native telemetry compatibility for high-frequency industrial mining firmware |
| | **Factory OEM Firmware** | 鈥?100% compatible with Bitmain, MicroBT Whatsminer, and Canaan Avalon stock firmware |
| **GPU & CPU Computing Rigs** | **GPU Mining Software** | 鈥?**SRBMiner-MULTI**: Day-1 optimized miner for PRL (Pearlhash) & QTC (Quantus)<br>鈥?**lolMiner / GMiner / T-Rex / TeamRedMiner / NBMiner / Rigel / BzMiner**: Full GPU fleet support for ETC, RVN, Kaspa, ALPH, IRON |
| | **CPU Mining Software** | 鈥?**XMRig**: Ultra-fast Stratum connection for Monero (XMR), Zephyr (ZEPH), QTC |

---

## 馃寪 Supported Mining Pools & Ecosystem Compatibility

LinkProxy is benchmarked and verified against top mining pools globally for zero packet drops, 10ms seamless fee synchronization, and ultra-low reject rates:

| Pool Category | Verified Mining Pools | Key Optimizations & Architectural Parity |
| :--- | :--- | :--- |
| **Tier-1 Mining Pools** | **F2Pool**, **ViaBTC**, **AntPool**, **Binance Pool**, **Poolin** | 鈥?**ViaBTC**: Resolves pre-auth difficulty push race condition; masks transient fast-block stale shares into clean accepts<br>鈥?**F2Pool**: 100% Extranonce validation alignment with 10ms pacing; dynamic `d=8192` injection for Kaspa high-frequency blocks<br>鈥?**AntPool / Binance**: Native support for observer links, worker sub-accounts, and proportion-based multi-wallet routing |
| **Fast-Listing & Altcoins** | **Kryptex Pool**, **WoolyPooly**, **HeroMiners**, **2Miners**, **HummerPool** | 鈥?**Kryptex**: Full regional cluster support with automated failover routing<br>鈥?**Trending Altcoins**: Day-1 support for **PRL (Pearlhash)**, **QTC (Quantus)**, **Kaspa**, **ALPH** and emerging PoW coins<br>鈥?**Micro-Buffering**: Dedicated low-latency streaming pipeline for rapid-block coins, cutting reject rates by up to 80% |
| **Global & Institutional** | **Foundry USA**, **EMCD**, **NiceHash**, **MiningPoolHub**, **Pool-X** | 鈥?**NiceHash**: Strict compliance with Stratum/SSL standards and Extranonce Subscribe protocol<br>鈥?**Cross-Border Optimization**: Adaptive TCP KeepAlive and BBR congestion tuning for high-latency intercontinental links |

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
| **Etchash / Ethash** | ETC, ETHW, OCTA | GPU Rigs, Jasminer, Poloniex ASIC |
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

## 馃洜锔?Ecosystem Utilities

* 馃寪 **[GPU Overclock Database](https://linkproxy-net.github.io/gpu-overclock-database/)**
  * **Quick Lookup**: Best overclock presets for popular GPUs and PoW algorithms (PRL, QTC, RVN, ETC, IRON, XEL, etc.).
  * **Multi-Platform Conversion**: Automatic memory clock offset conversion for Windows MSI Afterburner (prevents driver crashes) and one-click `--cclock / --mclock / --pl` miner launch arguments.
  * **Static Preset Index**: Fast browser lookup and JSON export across mainstream NVIDIA and AMD cards.

---

## Community & Support

- **Telegram Group**: [https://t.me/+fKG-u6OEDexlMDIx](https://t.me/+fKG-u6OEDexlMDIx)
- **Online Documentation**: [https://linkproxy-net.github.io/linkproxy/#/en/](https://linkproxy-net.github.io/linkproxy/#/en/)
- **Bug Reports & Feedback**: Please submit via GitHub Issues.

---

## License

This project is licensed under the [MIT License](LICENSE).
