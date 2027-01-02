# 06. Advanced Settings, Anti-Hijack & Directives

In LinkProxy v2.5.0, fragile legacy compatibility checkboxes have been consolidated into **always-on kernel defaults**. The **Advanced Settings** tab focuses on four high-impact areas operators actually configure per deployment.

---

## 1. Eight Built-In Kernel Protections (Enabled by Default)

These 8 revenue-protection and anti-ban mechanisms are **active automatically with zero manual checkboxes**:

1. **Persistent Warm Fee Slot Pool (`FeeSlotPool`)**: Reuses pre-warmed fee connections, eliminating single-IP reconnect handshake storms;
2. **Provider-Wide Dial Pacing & 0-Byte FIN Circuit Breaker (`OutboundGovernor`)**: Paces outbound dials per pool provider (default 25 conn/s) and applies exponential backoff when encountering immediate 0-byte FIN throttles;
3. **80% Cross-Parent Stale Share Scrubbing**: Locally scrubs genuinely expired cross-parent shares past the 3.5-second grace window while naturally forwarding 20% to avoid artificial 0.00% stale fingerprints on pools;
4. **45-Second Silent In-Flight Stall Recovery**: Automatically probes and rebuilds half-open stalled upstream TCP sockets so miners never idle silently;
5. **0-Share Backup Pool Auto-Hibernation**: Hibernates zero-share Pool 2 / Pool 3 standby sockets to avoid wasting per-IP upstream pool quotas;
6. **TCP NoDelay Zero-Buffering**: Disables Nagle buffering end-to-end to minimize share ACK latency;
7. **BIP320 AsicBoost & Adaptive Extranonce**: Automatically negotiates `version-rolling` masks, supports lossless Coinbase Prefix Splicing, and implements ZEC ZIP-301;
8. **ViaBTC / SpiderPool / Antminer E9 Auto-Compatibility**: Buffers pre-auth ViaBTC `set_difficulty` pushes, blocks malformed ViaBTC `extranonce2` and out-of-mask `version_bits`, aligns Antminer E9/E9 Pro 8-byte nonces, and absorbs mid-session SpiderPool `en2size` changes.

---

## 2. Anti-Hijack & Connection Admission Controls

Designed for public hosting ports to defend against scanners and miner malware stealing hashrate:

| Setting | Recommended Value & Behavior |
| :--- | :--- |
| **Port Max Connections (`MaxConnections`)** | `0` = unlimited; cap according to expected fleet size to prevent port scanners from exhausting file descriptors. |
| **Max Connections Per Wallet (`MaxConnectionsPerWallet`)** | `0` = unlimited; rejects excess new handshakes without kicking already-online rigs. |
| **Max Connections Per Source IP (`MaxConnectionsPerIp`)** | **⚠️ Keep `0` for NAT / MikroTik mining farms!** If hundreds of miners share one WAN egress IP, setting a low limit will block legitimate rigs from connecting. |
| **Max Unauthenticated Upstream Dials Per IP (`MaxUnauthUpstreamPerIp`)** | Default `0` (disabled); caps concurrent "upstream dialed but not yet authorized" sessions per source IP (released upon auth or close). Keep `0` or above power-recovery burst peak on large NAT farms. |
| **Lock Worker Name to Source IP (`LockWorkerIP`)** | Binds active worker names to their source IP to stop remote hijacking; automatically releases after WAN redial disconnects for legitimate recovery. |
| **Allowed Wallet Whitelist (`WhitelistWallet`)** | Comma-separated client wallets/sub-accounts allowed on private hosting ports; all unlisted wallets are rejected. |
| **Malware Wallet Blacklist (`BlacklistWallet`)** | Comma-separated hacker wallets known from mining viruses; intercepted immediately upon detection. |
| **Blacklist Rescue Replacement Wallet (`BlacklistWalletReplace`)** | Optional: pairs with `BlacklistWallet` to **silently redirect infected miners' hashrate into your safe rescue wallet** while you clean the malware. |
| **Per-Port Alert Webhook** | Optional DingTalk / Lark / WeCom / Telegram / Slack Webhook URL scoped strictly to events on this port. |

---

## 3. Multi-Model & Dual-Protocol Auto-Routing (`SpecialPoolRules`)

When mixing different ASIC vendors or both `EthStratum` and `EthProxy` miners on one listen port, configure **Firmware / Protocol Pool Routing Rules (`SpecialPoolRules`)** (comma-separated):

```text
iceriver=kas.f2pool.com:1430, ethproxy=etc.f2pool.com:8118
```

LinkProxy inspects the miner's initial handshake signature (User-Agent and RPC method) before dialing upstream and routes matching devices to their dedicated upstream pool automatically.

---

## 4. Difficulty Tuning & `AdvanceParams` Directive Reference

Expand **Low-Level Debug & Migration Parameters** at the bottom of the tab for expert overrides:

### 1. Difficulty Controls
- **Kaspa High-Hashrate Start Difficulty Guard (`d=8192`)**: Shown for `KAS` ports to dampen initial share floods on KS3/KS5 rigs; **uncheck when connecting low-hashrate units like IceRiver KS0**.
- **Suggested Worker Start Difficulty (`WorkerStartDiff`)**: Default `0` (follows upstream VarDiff); positive values suggest an initial difficulty (note: pools like Okminer that ignore `mining.suggest_difficulty` enforce pool-assigned VarDiff).
- **Main Pool Fixed Password Difficulty (`MainFixedDiff`)**: Leave blank by default; for pools expecting difficulty in the password field, specify e.g. `d=16384`.
- **Fee Pool Fixed Password Difficulty (`FeeFixedDiff`)**: Leave blank for automatic half-main-diff scaling (recommended), or set `auto` or a fixed value like `d=2048`.

### 2. Complete `AdvanceParams` Directives Table
`AdvanceParams` accepts both internal proxy directives and standard upstream pool passwords (e.g., merge-mining `c=BTC,mc=DOGE`); **all internal proxy directives are stripped before forwarding upstream so pool passwords are never polluted**:

| Directive Example | Scope & Meaning |
| :--- | :--- |
| `-feesec=30` (or `fee_sec=30`) | Customizes single fee-cycle window duration (`25 ~ 3600`s; defaults: 30s for BTC, 60s for PRL). |
| `-feedelay=90` (or `fee_delay=90`) | Warm-up grace period before newly connected miners enter fee scheduling (`0 ~ 43200`s; default `90`s). |
| `-kernel-fee-point=bmminer:1.5,whatsminer:1.0` | Sets per-firmware/kernel fee ratios (also compatible with `spa=...` syntax). |
| `-spfeepoint=1.0` | Sets a dedicated fee ratio for auto-detected special-handling ASIC models. |
| `-special=1` / `-special=0` / `-skip-special=kw1|kw2` | Forces on/off special-model native handshake ticket fee switching, or excludes firmware keywords (`|` separated). |
| `-bind-primary-secondary-port=G1,PrimaryPort,50` | Links primary and secondary ports (`G1,SecondaryPort,50` on the backup port) for automatic failover on primary hashrate collapse. |
| `-viabtc-map-worker` (or `viabtc_map_worker=1`) | Enables deterministic safe mapping for non-compliant ViaBTC worker names containing special characters. |
| `-reject-config-version` (or `reject_config_version=1`) | Strict enforcement: disconnects downstream miners requesting abnormal `config-version` extensions in `mining.configure` (default logs a warning without disconnecting). |

### 3. Bottom Debug & Cascade Switches
- **Cascade Front-End Pure Byte Pass-Through (`isFrontProxy`)**: Enable only on front-end relay nodes in a multi-hop topology;
- **Legacy FX 8-Byte XOR Edge Compatibility**: Enable only when cascading with legacy FX edge nodes;
- **Raw Stratum Packet Capture Log (`enableDetailedLog`)**: Writes raw frames and detailed share logs to `./data/logs/miners/` (auto-rotates past 1 GB); **enable temporarily for diagnostics only and leave off in normal production to reduce disk I/O**.
