# 07. Security Hardening, Alerts, Audit & Monitoring

LinkProxy v2.5.0 integrates enterprise security controls, multi-channel alerting, immutable configuration auditing, and Prometheus observability across **Settings** (7 sub-sections) and **Runtime Logs**.

---

## Basic Settings, Access Modes & Outbound Rate Limiting

Open **Settings → Basic Settings**:
- **Web Console Port**: Customize the management listen port (hot-rebinds automatically on save).
- **Web Access Mode (`WebUIMode`)**:
  - `public`: Reachable on public interfaces (harden with IP Whitelist, custom path, HTTPS, and TOTP below);
  - `local`: Binds strictly to `127.0.0.1` loopback (access via SSH tunnel only, completely hiding the admin UI from the internet);
  - `off`: Headless proxy mode—shuts down the Web HTTP server entirely with zero miner impact (re-enable anytime via CLI `-web-ui on`).
- **Global Outbound Dial Rate Limit (`OutboundRatePerSec`)**: Defaults to **`25` conn/s** (tunable `5 ~ 100 /s`), pacing aggregate outbound dials across all ports targeting the same upstream pool provider to prevent L4 firewall IP bans.

---

## Account Protection, Secondary Password & TOTP 2FA

1. **Strong Hashing & Brute-Force Lockout (`Account Settings`)**:
   - Admin passwords are stored using salted `bcrypt` hashes; changing the password **immediately invalidates all active JWT sessions**;
   - 5 consecutive failed logins from one IP (aggregated by `/64` for IPv6) trigger an automatic 15-minute lockout.
2. **Static Cluster Key (`X-API-Key`)**:
   - Used by the primary node in Multi-Node Cluster Control. Stored as a SHA-256 digest only and **strictly restricted to `/api/system/status`, `/api/stats`, and `/api/config/batch`**—all logs, backups, key rotation, and admin mutations are denied.
3. **Secondary Operation Password (`SecondPassword`)**:
   - When enabled, sensitive write actions (deleting ports, clearing logs, changing fee/security settings, exporting backups) require secondary password verification (15-minute unlock session).
4. **TOTP Two-Factor Authentication (`Security`)**:
   - Works with Google Authenticator, Microsoft Authenticator, or any RFC 6238 TOTP app so leaked passwords alone cannot grant login access.

---

## Web IP Whitelist, Secret Path, HTTPS & Multi-Cert Store

Harden panel exposure under **Settings → Security**:
- **Web IP Whitelist**: Allow specific IPs or CIDR blocks; non-whitelisted clients receive a bare HTTP **`404 page not found`** revealing zero LinkProxy fingerprint. Built-in anti-lockout validation runs on save, and CLI `-disable-whitelist` recovers instantly if your egress IP changes.
- **Custom Secret Entry Path (`-spec_url`)**: Setting e.g. `/my-secret-entry` requires browsers to hit that secret path first to obtain an authorization cookie; direct scans of `/ui/` or `/api/` return 404.
- **Console HTTPS (`TLS 1.2+`) & Multi-Certificate Store**: Upload custom PEM cert/key pairs or manage multiple certificates centrally; also supports custom domain + Let's Encrypt ACME auto-renewal for Stealth WSS tunnels.

---

## Customer Read-Only Observer Links & Prometheus Monitoring

### 1. Customer Read-Only Observer Links (`Observer Links`)
- Create login-free read-only links for hosted clients under **Settings → Security**:
  - Scope visibility strictly to **selected business ports** or **specific client wallets**;
  - Configure notes, expiry timestamps, instant pause/resume, or revocation;
  - Optionally bind an isolated **Observer Port (`observer_port`)** to physically separate client dashboards from the admin Web port;
  - Mobile portrait responsive out of the box, showing live hashrate graphs, worker status, and valid/stale/reject metrics with **zero operational fee exposure**.

### 2. Prometheus `/metrics` Endpoint
- Enable Prometheus export under Security and generate a dedicated **`MetricsToken`** (stored only as a SHA-256 digest);
- Scrape via `GET http(s)://<ADMIN_HOST>/metrics` with header **`Authorization: Bearer <MetricsToken>`** (rejects static `X-API-Key`, admin JWTs, and `?token=` query params) and respects Web Access Mode and IP Whitelist rules.

---

## Multi-Channel Alerts, Clone Backup & Config Audit

- **Alert Notifications (`Settings → Alerts`)**: Combine **SMTP Email (SSL supported)**, **ServerChan WeChat Push**, and **Global Webhooks (DingTalk / Lark / WeCom / Telegram)** across 8 event types (miner offline, entire wallet offline, abnormal hashrate, pool disconnect, primary/backup failover, service restart, config change, admin login) with configurable repeat-reminder intervals.
- **Clone Backup & Restore (`Settings → Clone Backup`)**: Export all port and global settings to `LinkProxy_Backup.json` and upload onto a fresh server for instant full-node migration.
- **System Info & One-Click Hot Upgrade (`Settings → System Info`)**: Inspect version and runtime environment, check for releases, and run SHA-256 verified seamless hot upgrades.
- **Configuration Audit (`Settings → Config Audit`)**: Immutable read-only audit log recording operator, source IP, timestamp, and field-level before/after diffs for every port, global, and security change.

---

## Runtime Logs & 5-Tab Per-Miner Forensics

Open **Runtime Logs** for system output and global **Critical Events**:
- **2-Minute Offline Damping**: Brief WAN flaps recovering within 2 minutes do not spam offline alerts; only devices offline past 2 minutes emit alerts;
- **Backup Pool Noise Suppression**: Pool recycling of 0-share Pool 2 / Pool 3 standby sockets is handled silently.

### 5-Tab Per-Miner Log Modal (`MinerLogModal`)
Click **Logs** on any miner row in **Port Details** or **Global Miners** to inspect its 5 independent in-memory diagnostic ring buffers (200 entries each):
- **Normal Shares**: Accepted shares, difficulty, and pool ACK latency (ms);
- **Rejected Shares**: Raw upstream rejection error codes and messages (e.g. `[21 Job not found]`, `[23 Low difficulty]`);
- **Fee Shares**: Operational fee accepted and rejected entries;
- **Network Events**: Connects, authorizations, firmware detection, and disconnects/reconnects;
- **Share Detail Export**: Inspect the latest 100 structured share submissions and export as a TSV spreadsheet for forensic analysis.
