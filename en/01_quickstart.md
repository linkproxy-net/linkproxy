# 01. Installation & Quick Start

This chapter covers hardware and memory sizing by fleet scale, fast deployment of LinkProxy v2.5.0 on Linux or Windows, and your first Web console walkthrough.

---

## Server Sizing & Memory Planning

LinkProxy uses a native Go high-concurrency engine with minimal memory overhead for direct TCP/TLS proxying. When running large-scale **Zstd encrypted tunnels**, size RAM according to active concurrent streams:

| Connected Miners | Recommended CPU | Recommended RAM (Direct / Snappy) | Recommended RAM (Zstd Tunnel) | Bandwidth | Recommended OS |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1 ~ 500 miners** | 1 ~ 2 Cores | 1 GB ~ 2 GB | 2 GB | 10 Mbps | Debian 12 / Ubuntu 22.04+ |
| **500 ~ 3,000 miners** | 2 ~ 4 Cores | 2 GB ~ 4 GB | 4 GB ~ 6 GB | 20 ~ 30 Mbps | Debian 12 / Rocky Linux 9 |
| **3,000 ~ 10,000 miners** | 4 ~ 8 Cores | 8 GB | 12 GB ~ 16 GB | 50 ~ 100 Mbps | Debian 12 (with BBR enabled) |
| **10,000+ miners** | 8 ~ 16 Cores | 16 GB | 24 GB ~ 32 GB | 100 Mbps+ | Debian 12 Cloud VPS / Bare Metal |

> **Memory Sizing Notes**:
> - **Zstd engine** (90%+ compression ratio): each active tunnel stream uses roughly `0.45 ~ 0.56 MiB` of codec window buffers.
> - **Snappy engine** (~65%–75% compression ratio): borrows buffers on demand via `sync.Pool` with **0 B resident memory for idle streams**, making it ideal for low-RAM hosts or 32-bit legacy systems at high concurrency.
> - For Linux servers exceeding 1,000 miners, run CLI menu option **`[7]`** (sets `NOFILE = 1048576`) and execute `scripts/sysctl-tune.sh` from the repository to enable BBR and high-concurrency TCP tuning.

---

## Linux One-Click Installation & CLI Manager

### 1. Fully Automated One-Click Install

**International English Installation (GitHub Direct):**
```bash
curl -fsSL https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo LP_LANG=en bash
```

**Mainland China Accelerated Mirror (auto-selects fastest mirror):**
```bash
curl -fsSL https://ghfast.top/https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo bash
```

The installer automatically downloads the release archive, verifies its SHA-256 checksum, tunes file descriptor limits, and registers the `systemd` auto-start service. On first boot, LinkProxy **automatically generates a random non-default Web port, a random admin username, and a 12-character strong random password**, printing them once to the terminal—record them immediately.

### 2. Interactive Terminal Management Menu

After installation, run `linkproxy` from any terminal to open the interactive manager:

```bash
linkproxy
```

```text
==============================================
        LinkProxy Console Management Menu
==============================================
 1. Install / Reinstall LinkProxy
 2. Check and upgrade online to latest (preserves config)
 3. Completely uninstall LinkProxy
 4. Start proxy service
 5. Stop proxy service
 6. Check current file descriptor limit
 7. Adjust file descriptor limit (1048576)
 8. Enable auto-start on boot
 9. View or reset admin password / Web port / disable IP whitelist
 10. View service status and listening ports
 11. Clean proxy runtime logs
 12. Switch download source (auto / mirror / GitHub direct / custom)
 0. Exit management script
==============================================
```

---

## Windows 64-Bit Deployment & Background Service

1. Download `linkproxy-windows-amd64.zip` from [GitHub Releases](https://github.com/linkproxy-net/linkproxy/releases/latest);
2. Extract to a directory without spaces or non-ASCII characters (for example, `D:\LinkProxy`);
3. **Foreground / Testing Mode**: Double-click `windows\start.bat` and note the initial random console URL and admin credentials printed in the console window;
4. **Production Auto-Start Service (Recommended)**: Right-click `windows\install-service.bat` and choose **Run as Administrator** to register a supervised SYSTEM boot service; run `windows\uninstall-service.bat` as Administrator to remove the background task.

> **Firewall Tip**: On cloud servers, make sure inbound TCP rules in your cloud **Security Group** allow both the Web console port and every mining business port you create.

---

## First Login & Live Status Bar Overview

1. Open the console URL in a desktop or mobile browser (e.g. `http://YOUR_SERVER_IP:PORT/ui/`) and sign in with the random initial credentials printed on first boot;
2. The console provides a **desktop + mobile portrait responsive layout**, allowing smooth port card browsing, horizontally scrollable miner tables with a sticky first column, and compact action menus on mobile phones;
3. Inspect the live top status bar (auto-refreshes every 30 seconds):
   - **Miners**: Global online miner total and backup connection breakdown;
   - **System**: High-precision 3-second sliding-window **CPU usage (1 decimal place, eliminating false 0% rounding under 1% load)** and physical/process memory details;
   - **Bandwidth**: Real-time RX/TX throughput (minimum unit `KB/s`) and cumulative traffic (`KB` under `1MB`, `MB` from `1MB`, `GB` from `1GB`); click to expand pool ACK latency (`P50 / P95 / P99`), upstream/downstream socket counts, and **anti-ban cooldown target count**;
   - **Version & Language**: When a newer release is available, a green `● Update` badge appears in the top-right corner for one-click SHA-256 verified hot upgrade; click **`EN / 中文`** to switch interface language instantly.
4. **Recommended First Actions**: Open **Settings → Account / Security** to set your preferred strong credentials and configure Web IP Whitelist, custom security path, or Secondary Password (see [07. Security Hardening, Alerts, Audit & Monitoring](07_security_defense.md)).
