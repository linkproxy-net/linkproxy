# 03. Port Management, Protocols & Migration

In the LinkProxy console, a **Port** is the core operational unit controlling miner ingestion, protocol auto-detection, primary/backup failover, and fee routing. This chapter walks through port creation, downstream/upstream protocol selection, Pool Address Book testing, and config migration in v2.5.0.

---

## Creating a Business Port & Quick Templates

Open **Port Overview** and click **+ Add Port** (defaults to the **Port Settings** tab):

1. **Quick Scenario Templates (bottom-left `Quick Presets ▾`)**:
   - **Standard Fee Recommended**: Applies best-practice "Same-pool smooth + warm `FeeSlotPool` anti-ban" defaults in one click;
   - **Pure Direct Relay**: Zero operational fee + transparent wallet pass-through.
2. **Required Fields**:
   - **Coin Type (`CoinType`)**: Choose from **49 built-in coin presets** (or `ANY_COIN` pass-through), or enter a custom coin ticker matching `^[A-Z0-9_-]{2,16}$` (locked when editing an existing port to prevent cross-algorithm accidents);
   - **Port Name (`NickName`)**: Friendly operational label (e.g. `HK01-BTC`, `S21-Fleet`);
   - **Local Listen Port (`ListenPort`)**: TCP listen port on the proxy server, or click **Suggest** to auto-pick the next available port (remember to open this port in your cloud Security Group);
   - **Target Pool Address (`TargetPool`)**: Upstream pool `host:port` (or fill in one click from quick presets).

---

## Choosing a Downstream Miner Protocol

**Downstream Protocol** controls how miners or tunnel clients connect to this port. LinkProxy v2.5.0 provides 4 explicit modes:

| Protocol | Characteristics & Use Case | Recommendation |
| :--- | :--- | :--- |
| **`SSLMIX`** | **Auto-accepts Plaintext TCP / SSL / Stealth WSS Tunnel**. Intelligently detects plain Stratum TCP, TLS, and Stealth WSS tunnel clients on the same port—miners connect regardless of whether SSL is enabled. | ⭐⭐⭐⭐⭐ (Default Recommended) |
| **`TCP`** | Accepts plaintext Stratum TCP only (`ssl://` connections rejected). Best for isolated local LAN farms. | ⭐⭐⭐ |
| **`SSL`** (`SSL-STRICT`) | Enforces standard TLS encryption and blocks plaintext connections. Best for mandatory encrypted direct connections. | ⭐⭐⭐⭐ |
| **`ZSTD-TLS`** | **Dedicated Compressed Encrypted Tunnel Port**. Accepts only authenticated tunnel clients with valid `SPKI` pin & token while rejecting plaintext probes; also the only mode retaining backward compatibility with legacy `ZSDT` tunnel clients. | ⭐⭐⭐⭐⭐ (Cross-Border Dedicated) |

---

## Choosing an Upstream Pool Protocol

**Upstream Protocol** controls how LinkProxy dials upstream mining pools, with 6 specialized options:

| Protocol | Description & Use Case |
| :--- | :--- |
| **`AUTO`** | **Smart TCP / SSL Detection (Default Recommended)**. Automatically probes the upstream pool and caches protocol affinity so plaintext ports are never repeatedly probed with TLS ClientHello packets. |
| **`TCP`** | Forces plaintext TCP dialing (cleanest when the upstream port is known plaintext such as `:3333` / `:1314`). |
| **`SSL`** | Forces standard TLS dialing (e.g. `:1300` / `:443` / `:551` SSL pool endpoints). |
| **`SSL_NOSNI`** | **SNI-Less TLS Dialing (`sslip://`)**. Strips the TLS `ServerName` extension after TCP connect to bypass ISP SNI-based domain blocking. |
| **`DNS_TCP`** | Resolves the pool hostname via clean anti-poisoning DNS before dialing TCP, defeating ISP DNS hijacking. |
| **`DNS_SSL`** | Resolves via clean anti-poisoning DNS and dials over SSL/TLS for both anti-hijacking and transport encryption. |

---

## Pool Address Book, Live Ping & Primary/Backup Failback

1. **Pool Address Book (`+ Save Preset`)**: Save verified primary/backup pool + protocol pairs as reusable templates and fill future ports for the same coin in one click.
2. **Protocol-Level Ping Test (`⚡ Ping`)**: Click **Ping** next to the primary, backup, or fee pool field to verify TCP/Stratum handshake reachability and millisecond RTT immediately.
3. **Failover & Automatic Failback (`AutoSwitchBack`)**:
   - Enter a failover endpoint in **Backup Pool Address** and keep **`Auto switch back smoothly when primary recovers (AutoSwitchBack)`** enabled;
   - When the primary pool drops or fails health probes, traffic fails over in seconds; once the primary passes consecutive health checks, sessions return smoothly while the 3-minute offline cache preserves continuous hashrate graphs.
   - **Critical Anti-Ban Guidance**: When your primary pool is **ViaBTC** or another provider with strict per-IP rate limits, **always configure a different pool provider as the backup pool** (e.g., ViaBTC primary + F2Pool or AntPool backup). During a provider cooldown, LinkProxy deliberately refuses to route into another domain owned by the same provider so a brief throttle never escalates into a long IP ban.

---

## Star, Edit-Lock, Clone & Config Migration Import

Each port card in **Port Overview** provides quick operational controls (grouped under the right-hand `⋯` menu on mobile portrait screens):

- **Star Pin (`★`)**: Pins critical high-hashrate ports to the top of their coin group.
- **Edit-Protection Lock (`Lock / Unlock`)**: Blocks edits and deletion while locked to prevent accidental production changes.
- **One-Click Clone (`Copy`)**: Deep-copies primary/backup pools, multi-wallet fee tabs, filter lists, and advanced settings so you can spin up a new port by simply changing its name and listen port.
- **Cross-Tool Config Migration Import**: The toolbar supports config export and one-click migration import natively compatible with **FXMinerProxy**, **RustMinerSystem**, and **CSV batch templates** (with item-by-item preview and unmapped-field warnings before saving).
