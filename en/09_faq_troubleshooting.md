# 09. Troubleshooting & Emergency Recovery FAQ

This chapter summarizes production troubleshooting workflows for connectivity, share rejections, ViaBTC single-IP anti-ban boundaries, and zero-data-loss CLI emergency recovery in LinkProxy v2.5.0.

---

## Four-Step Miner Connectivity Checklist

1. **Check Cloud Security Groups & Host Firewalls (Most Common)**:
   - Open the business TCP port in your cloud provider's **Security Group inbound rules** (AWS / Alibaba Cloud / Tencent Cloud / GCP / etc.);
   - If `ufw` or `firewalld` is active on Linux, allow the port: `sudo ufw allow 10690/tcp`.
2. **Confirm LinkProxy Is Listening on That Port**:
   ```bash
   ss -tulpn | grep 10690
   ```
   If no socket appears, verify no other daemon holds the port and confirm the port toggle in the console is `◉ ON`.
3. **Verify Downstream Protocol Compatibility**:
   - Use **`SSLMIX`** (or `TCP`) for direct miners—never point direct rigs at a tunnel-only **`ZSTD-TLS`** port, or plaintext rigs at a strict **`SSL`** port.
4. **Check NAT Farm Per-IP Limits**:
   - When many miners share one WAN egress IP, open **Advanced Settings** and verify both **`MaxConnectionsPerIp`** and **`MaxUnauthUpstreamPerIp`** are set to **`0`** (unlimited).

---

## Stale, Main-Pool Reject & Fee-Reject Forensics

The miner list separates shares into **Valid / Stale / Invalid (Main Reject)** and **Fee Valid (`Rej N`)**. Always click **Logs** on the affected miner row first and inspect **Rejected Shares** and **Fee Shares** for the pool's exact error code (enable `Raw Stratum Packet Capture Log` temporarily if deep packet capture is needed):

1. **High Stale Shares (`[21, "Job not found"]` / `Stale`)**:
   - **Check Proxy-to-Pool Latency**: Review pool Ping in Port Overview; if >`150ms`, move to a closer server region;
   - **Check Farm-to-Proxy Packet Loss & TCP Retransmits**: Run `ss -etni | grep <PORT>` on the Linux proxy host. Sustained `Send-Q` backlog or `timer:(on, ..., 2)` retransmit timers indicate local broadband loss delaying shares by 1–3s across block transitions. **Best Practice**: Deploy `linkproxy-tunnel` inside the farm LAN over Stealth WSS and enable BBR on the server (`scripts/sysctl-tune.sh`).
2. **Main-Pool Rejects (`Duplicate share` / `Low difficulty share` / `Bad user name`)**:
   - Confirm the miner algorithm matches the port's coin type (never mix `QTC` with `QUBIT`, or mix Quai's three algorithms);
   - On **ViaBTC**, if logs show invalid worker separators or truncation, add **`-viabtc-map-worker`** to `AdvanceParams` for deterministic safe normalization;
   - On **F2Pool `SC` (Siacoin)**, ensure miners use a full 76-character hex wallet address rather than a retired sub-account.
3. **Rejects Only During Cross-Pool Fee Switching**:
   - Verify the fee wallet/sub-account is active on the target fee pool;
   - For rare custom firmwares that ignore `mining.set_extranonce` and cannot use Coinbase Prefix Splicing, LinkProxy automatically triggers `[Auto-Compat]` fallback to same-pool mode after 2 consecutive rejects; you can also switch directly to **Same-Pool Smooth Fee** or set **`-special=1`** in `AdvanceParams` to force native handshake tickets.

---

## ViaBTC Single-IP Anti-Ban Protections & Physical Cap

### 1. Built-In v2.5.0 Defenses (Always Active by Default)
Temporary ViaBTC IP blocks (typically presenting as immediate 0-byte `FIN/RST` within `<2.5s` of TCP connect) historically stemmed from mass reconnect floods, short fee-cycle dials, and protocol anomalies. LinkProxy v2.5.0 addresses these by default:
- **Provider-Wide Dial Pacing & Immediate-FIN Circuit Breaker (`OutboundGovernor`)**: Aggregates all ports targeting the same provider (e.g., ViaBTC) at `25 conn/s` (burst `35`); 5 consecutive 0-byte immediate FINs trigger exponential backoff (`5s → 10s → 20s → 40s → 60s`), releasing 1 half-open probe upon recovery and **never failing over to another domain of the same provider during cooldown**;
- **Persistent Warm Fee Slot Pool (`FeeSlotPool`)**: Reuses pre-warmed TCP connections for fee shares instead of opening/closing sockets every 30 seconds;
- **Protocol Affinity + Read-Only KeepAlive + Malformed Frame Guards**: `AUTO` caches TCP/SSL affinity; ViaBTC keepalive uses read-only `mining.get_transactions` instead of `suggest_difficulty`; locally blocks oversized non-zero `extranonce2` and out-of-mask `version_bits` and places `version-rolling` first in `mining.configure`;
- **0-Share Backup Pool Hibernation**: Prevents Pool 2/3 standby entries from tripling idle upstream TCP connections.

### 2. Operational Best Practices & Hard Per-IP Ceiling
- **Always Pick a Different Provider for Backup Pool**: Pair a ViaBTC primary with F2Pool, AntPool, or Poolin as backup;
- **Lower Dial Rate on Unstable Power Sites**: Reduce `OutboundRatePerSec` in **Settings → Basic Settings** from `25/s` to `10 ~ 15/s` if frequent outages cause fleet-wide reconnect waves;
- **Physical Single-IP Limit**: Because LinkProxy enforces strict `1:1` Stratum sessions (1 online rig = 1 upstream TCP socket), if **total simultaneous online rigs behind a single egress IP exceed ViaBTC's hard per-IP socket ceiling (typically hundreds of concurrent connections)**, excess sockets can still be throttled by the pool edge firewall. Distribute very large single-pool fleets across **multiple egress IPs** or **multiple nodes via Cluster Control**.

---

## Emergency Recovery (Password, TOTP, Secondary Password & IP Whitelist)

Both admin and secondary passwords are stored as `bcrypt` hashes inside `data/proxy.db` (never edit password hashes manually in SQLite). Use the built-in zero-data-loss CLI recovery tools instead:

### Linux

**Option 1: Interactive Terminal Menu (Easiest)**
```bash
linkproxy
# Select 9: reset admin password, change Web port, or disable Web IP whitelist
```

**Option 2: One-Shot CLI Maintenance Flags (Pass Only What You Need)**
```bash
# 1. Stop the service first
sudo systemctl stop linkproxy

# 2. Run one-shot DB maintenance (exits automatically once applied)
sudo /root/linkproxy/linkproxy-linux-amd64 -workdir /root/linkproxy \
  -reset-password "YourNewStrongPassword" \
  -reset-second-password \
  -reset-totp \
  -disable-whitelist \
  -spec_url "-" \
  -web-ui on

# 3. Restart the service
sudo systemctl start linkproxy
```

Flag reference:
- `-reset-password "<NEW_PASSWORD>"`: Resets the admin login password (combine with `-reset-account "<NEW_USER>"` to change the username too);
- `-reset-second-password`: Clears the secondary operation password;
- `-reset-totp`: Disables TOTP two-factor authentication;
- `-disable-whitelist`: Disables the Web IP whitelist once (recommended—never leave `-close-whitelist` permanently in systemd unit args);
- `-spec_url "-"`: Clears the custom secret entry path prefix;
- `-web-ui on` (or `local` / `off` / `status`): Restores or switches the Web console access mode.

### Windows
Stop the running LinkProxy process or service first, run the maintenance flags in PowerShell from the program folder, then start LinkProxy again:
```powershell
.\linkproxy-windows-amd64.exe -reset-password "YourNewStrongPassword" -reset-second-password -reset-totp -disable-whitelist
```

---

## Seamless Online Upgrades & Full-Node Migration

**Zero Data Loss Guarantee**: All ports, fee rules, security policies, and stats live in `data/proxy.db` and are preserved across upgrades.

- **Web Console One-Click Hot Upgrade**: Click the green `● Update` badge in the top bar for automatic download, SHA-256 verification, and graceful restart;
- **Linux CLI Upgrade**: Run `linkproxy` and select option **`[2]`** (switch download mirror first via option **`[12]`** if needed);
- **Windows Upgrade**: Download the latest `linkproxy-windows-amd64.zip`, extract over the existing `.exe`, and restart the service;
- **Full-Node Migration**: Export `LinkProxy_Backup.json` under **Settings → Clone Backup** and import on the new server, or stop the service and copy `data/proxy.db`.
