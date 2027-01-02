# 04. Fee Routing, Multi-Wallet & Pool Mode

LinkProxy v2.5.0 provides a visual, low-latency, hardware-safe operational fee engine supporting multi-partner proportional splits, VIP zero-fee exemptions, live per-miner/per-wallet hot adjustments, and an independent Pool Mode for unified wallet/worker aggregation.

---

## Same-Pool Smooth vs Cross-Pool Fee Routing

Open a port's edit modal, switch to the **Fee Settings** tab, enable the top master toggle (turning it off runs pure proxy mode with 0% operational fee), and choose your fee routing mode:

1. **Same-Pool Smooth Fee (Recommended)**:
   - Routes fee shares over the same pool provider as the primary pool for minimal latency and ultra-low reject rates;
   - **Especially recommended for ViaBTC, Okminer, Poolin, and F2Pool farms**, avoiding cross-pool dialect differences and inter-region jitter.
2. **Cross-Pool Independent Fee**:
   - Routes fee shares to a separate third-party pool (for example, primary mining on Poolin/Okminer while aggregating fees into ViaBTC or F2Pool).
   - Includes a built-in **Cross-Pool Auto-Compatibility Engine (`[Auto-Compat]`)**: if a customized miner firmware rejects cross-pool shares twice consecutively due to protocol quirks, LinkProxy seamlessly downgrades that session to same-pool mode to protect hashrate.

### Three Built-In Smooth Transition Mechanisms (Zero Manual Tweaking)
- **Persistent Warm Fee Slot Pool (`FeeSlotPool`)**: Enabled globally by default. Reuses pre-warmed persistent upstream connections across fee cycles, **eliminating the repeated short-lived handshake storms that trigger ViaBTC IP bans in legacy proxies**.
- **Hardware-Safe Synchronization**: Standard ASICs use **10ms paced transitions** and never inject `clean_jobs: true` (preventing S19/S21 hashboard resets); for non-`extranonce.subscribe` firmwares such as Avalon (`cgminer/4.11.1`), LinkProxy automatically activates **Lossless Coinbase Prefix Splicing** when the fee pool's `en2Size >= en1_main + en2_main` (zero disconnect, zero `set_extranonce`); for locked-register ASICs such as Antminer L9, VolcMiner, Elphapex, SealMiner, IceRiver, Goldshell, and Innosilicon, LinkProxy automatically uses short native handshake tickets (`SpecialFeeTicket`).
- **Two Optional Smoothing Enhancers**:
  - **Staggered Smooth Curve for Shared Fee Workers**: Staggers transition windows when multiple miners share one fee worker name so the fee pool's hashrate chart stays flat;
  - **Wait for New Block Before Switching**: Aligns fee entry with upstream block notifications to further suppress transient stale shares.

---

## Visual Multi-Wallet Proportional Distribution

The console provides **visual multi-wallet tabs** (no manual JSON editing required):

1. Click **+ Add Wallet** to create tabs for multiple partners (`Wallet 1`, `Wallet 2`, ...); the header automatically computes **Total Fee Ratio** (e.g., Partner A `1.0%` + Partner B `0.5%` = `1.5%` total);
2. Configure each wallet tab:
   - **Fee Wallet / Sub-Account (`PayWallet`)**: Destination sub-account or wallet address for fee shares (required);
   - **Fee Pool Address (`PayPool`)**: Locked to the primary pool in Same-Pool mode; independently configurable per wallet in Cross-Pool mode with a **⚡ Ping** reachability check;
   - **Fee Ratio (%)**: Pick quick buttons (`0.5% / 1.0% / 1.5% / 2.0% / 3.0%`) or enter any custom decimal;
   - **Fee Worker Name (`Worker`)**: Defaults to `worker1`; leave **blank** or enter **`{worker}`** to pass through each miner's original worker name;
   - **Pool Password (`Password`)**: Defaults to `x`, or specify pool-specific password parameters.

---

## Whitelist Exemptions & Targeted Fee Rules

Expand **Advanced Filter & Targeted Rules** at the bottom of each wallet tab to configure 4 granular rules:

| Field | Format & Example | Effect |
| :--- | :--- | :--- |
| **Exempt Wallets (`FilterWallet`)** | Comma-separated: `vip_acc1,vip_acc2` | Matching client wallets receive **highest-priority 0% exemption** (100% hashrate stays with the client). |
| **Exempt Firmware / Kernels (`FilterKelName`)** | Comma-separated: `Antminer L9,Sealminer` | Matching firmware / User-Agent keywords are globally exempt from fees. |
| **Targeted Wallet / Full-Name Ratio (`SpecifiedMinerRatio`)** | `wallet_or_wallet.worker:ratio[:window_sec]`<br>Example: `vipWallet:1.0:45,accA.rig01:0` | Assigns custom fee ratio and optional single-cycle duration for specific wallets or `wallet.worker` identities (`0` = exempt). |
| **Targeted Worker Name Ratio (`SpecifiedWorkerRatio`)** | `worker:ratio[:window_sec]`<br>Example: `203:1.5:35,test01:0` | Assigns custom fee ratio by worker suffix. |

---

## Live Hot Fee Overrides (Per Miner & Per Wallet)

To adjust a client's or rig's rate on the fly **without editing port config, restarting the port, or disconnecting miners**:

1. Open **Port Overview → Port Details** or the **Global Miners** view;
2. Click the **fee percentage badge** on the target miner row to open the live override dialog;
3. Choose scope **This Miner Only** or **All Miners Under This Wallet**, enter a new ratio (`0` for immediate exemption) or reset to default, and save—changes take effect **immediately**.

> **Rule Precedence (Highest to Lowest)**:
> `FilterWallet / FilterKelName` hard exemption → Live hot override (`Single Miner > Single Wallet`) → Advanced kernel/special-model ratios (`-kernel-fee-point` / `-spfeepoint`) → `PayList` targeted ratio / default ratio.

---

## Pool Mode: Unified Aggregation & Hashrate Scaling

The third tab in the port modal (**Pool Mode**) provides 3 independent capabilities:

1. **Unified Wallet Name (`UnifyMinerName`)**: Leave empty to forward client wallets as-is; fill in to rewrite all miners on this port to one upstream sub-account/wallet for unified payout aggregation.
2. **Unified Worker Name (`UnifyWorkerName`)**: Leave empty to keep original worker names; fill in to normalize downstream worker naming.
   - Both fields support dynamic placeholders: **`#{WALLET}`** (original wallet) and **`#{DEVICE}`** (original worker name, defaulting to `default` when empty)—for example, setting Unified Worker to `#{WALLET}_#{DEVICE}` preserves clear client attribution inside one aggregated pool sub-account.
3. **Local Hashrate Display Scale (%) (`LocalHashRatePercentage`)**: Defaults to `100%` (adjustable `1% ~ 500%`), scaling console hashrate display and reported hashrate proportionally.

> **Orthogonality Note**: Filling `UnifyMinerName` or `UnifyWorkerName` activates rewriting automatically; the top "Pool Aggregation Mode" switch serves purely as an aggregation indicator and cross-tool migration flag and is **completely independent of Fee Settings—it never silently disables operational fees**.
