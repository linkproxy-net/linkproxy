# 08. Supported Coins & Miner Configuration Examples

The console's port modal includes **49 built-in coin presets** grouped by algorithm family, aligned 1:1 with the frontend `ConfigModal.vue` catalog. Unlisted coins can use `ANY_COIN` pass-through or any custom ticker matching `^[A-Z0-9_-]{2,16}$`.

- **Default Unit** below indicates the unit displayed by the console when hashrate is 0 or a miner is offline (matching backend `GetCoinDefaultUnit`); live hashrate auto-scales to appropriate magnitudes.
- All examples use `YOUR_PROXY_IP:<PORT>` as a placeholder—replace with your server's IP and listen port.

---

<a id="15-种主流支持币种列表"></a>

## Complete 49 Built-In Coin Presets

### Trending PoW Coins

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **PRL** | Perle | Pearlhash | GH/s | Native frame parsing & hashrate calculation |
| **QTC** | Quantus | Poseidon2 | KH/s | Completely separate chain from QUBIT (algorithm & unit isolated) |
| **QUBIT** | Qubitcoin | QHash | MH/s | Some miner firmwares label this K1-QTC; always configure as QUBIT |

### Mainstream SHA256 (ASIC)

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **BTC** | Bitcoin | SHA256d | TH/s | Antminer S19/S21, Whatsminer M30/M50, Avalon, etc. |
| **BCH** | Bitcoin Cash | SHA256d | TH/s | Universal SHA256 ASIC |
| **BSV** | Bitcoin SV | SHA256d | TH/s | Universal SHA256 ASIC |
| **FB** | Fractal Bitcoin | SHA256d | TH/s | Universal SHA256 ASIC |
| **QUAI-SHA256** | Quai (SHA256 ASIC) | SHA256d | TH/s | Dedicated Quai SHA256 port |
| **XEC** | eCash | SHA256d | TH/s | Universal SHA256 ASIC |
| **DGB** | DigiByte | SHA256d | TH/s | SHA256 ASIC ingestion |

### Scrypt / Kaspa / Zcash

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **LTC** | Litecoin (incl. DOGE / BEL) | Scrypt | GH/s | Merge mining; route DOGE, BEL, BELLS via LTC ports |
| **QUAI-SCRYPT** | Quai (Scrypt ASIC) | Scrypt | GH/s | Dedicated Quai Scrypt port |
| **KAS** | Kaspa | kHeavyHash | TH/s | Antminer KS series, IceRiver KS series |
| **ZEC** | Zcash | Equihash 200,9 | Sol/s | Antminer Z15 series; native ZIP-301 & 1-arg `set_extranonce` |

### Equihash / BeamHash (Sol/s)

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **BEAM** | Beam | BeamHash | Sol/s | GPU / ASIC |
| **ZEN** | Horizen | Equihash | Sol/s | Equihash ASIC (native ZIP-301) |
| **FLUX** | Flux | ZelHash | Sol/s | GPU (native ZIP-301) |
| **BTG** | Bitcoin Gold | Equihash (Zhash) | Sol/s | GPU (native ZIP-301) |

### Ethash / Etchash

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **ETC** | Ethereum Classic | Etchash | MH/s | GPUs & Etchash ASICs (Antminer E9, Jasminer, iPollo) |
| **ETHW** | EthereumPoW | Ethash | MH/s | GPUs & Ethash ASICs |
| **OCTA** | OctaSpace | Ethash | MH/s | GPU |

### GPU Algorithms

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **QUAI** | Quai (KawPow GPU) | KawPow | MH/s | Quai GPU KawPow port |
| **QUAI-KAWPOW** | Quai KawPow | KawPow | MH/s | Explicit KawPow ticker equivalent to QUAI |
| **RVN** | Ravencoin | KawPow | MH/s | GPU |
| **XEL** | Xelis | XelisHash | KH/s | GPU / CPU |
| **ERG** | Ergo | Autolykos2 | MH/s | GPU |
| **CFX** | Conflux | Octopus | MH/s | GPU (supports `mining.subscribe` first-param auth) |
| **ZANO** | Zano | ProgPowZ | MH/s | GPU |
| **NEB** | Neural Engine Byte | Native Protocol | GH/s | GPU |
| **PROX** | Proxima | Pass-Through | GH/s | Raw protocol forwarding |
| **NEXA** | Nexa | NexaPow | MH/s | GPU |
| **IRON** | Iron Fish | Iron Fish Native | TH/s | Supports IronFish body framing |
| **XNA** | Neurai | KawPow | MH/s | GPU |
| **KLS** | Karlsen | KarlsenHash | MH/s | GPU |
| **SDR** | Sedra | SedraHash | MH/s | GPU |
| **GRIN** | Grin | Cuckatoo | MH/s | GPU / ASIC |
| **AE** | Aeternity | Cuckoo Cycle | MH/s | GPU |

### Specialized ASICs

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **ALPH** | Alephium | Blake3 | TH/s | Dedicated ASIC (IceRiver AL0/AL1, Antminer AL3) |
| **RXD** | Radiant | SHA512/256d | GH/s | Dedicated ASIC / GPU |
| **SC** | Siacoin | Blake2b | TH/s | Dedicated ASIC (major pools now require raw 76-hex wallet addresses) |
| **DASH** | Dash | X11 | GH/s | Antminer D9 and X11 ASICs |
| **CKB** | Nervos CKB | Eaglesong | TH/s | Antminer K7, etc. |
| **HNS** | Handshake | Blake2b + SHA3 | MH/s | Dedicated ASIC |
| **KDA** | Kadena | Blake2s | MH/s | Dedicated ASIC |
| **ALEO** | Aleo | zkSNARK (PoSW) | P/s | Compatible with IceRiver and other Aleo ASIC frames |

### CPU Algorithms

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **TARI** | Tari | RandomX | KH/s | CPU |
| **XMR** | Monero | RandomX | KH/s | CPU, CryptoNote `login` protocol |
| **ZEPH** | Zephyr | RandomX | KH/s | CPU |

### Universal Pass-Through & Custom Coins

| Ticker | Name | Algorithm | Default Unit | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **ANY_COIN** | Universal Pass-Through | Unparsed | MH/s | Skips initial Stratum method validation; forwards non-JSON binary frames transparently |

---

## New Coin Native Support & Ticker Isolation Notes

- **PRL (Perle / Pearlhash) & QTC (Quantus / Poseidon2)**: Native frame decoding and accurate hashrate conversion (`GH/s` for PRL, `KH/s` for QTC).
- **Strict `QTC` vs `QUBIT` Isolation**: `QTC` is Quantus (Poseidon2, `KH/s`), whereas `QUBIT` is Qubitcoin (QHash, `MH/s`). If a miner firmware displays `K1-QTC`, it mines the QHash chain—always create a **`QUBIT`** port and never mix the two.
- **Separate Ports for Quai's Three Algorithms**: `QUAI` / `QUAI-KAWPOW` (GPU KawPow), `QUAI-SHA256` (SHA256 ASIC), and `QUAI-SCRYPT` (Scrypt ASIC) use incompatible difficulty scales and must run on separate ports.
- **Siacoin (`SC`) Wallet Mode**: Major pools such as F2Pool retired `SC` sub-accounts in favor of 76-character hex wallet addresses—use the full SC wallet address for both miners and fee wallets.

---

## Common Miner Configuration Examples

Point your ASIC web UI or mining software to your LinkProxy IP and listen port:

### 1. Bitcoin (Antminer S19/S21, Whatsminer M30/M50, Avalon)
- **URL**: `stratum+tcp://YOUR_PROXY_IP:10690` (`stratum+ssl://` also works when downstream protocol is `SSLMIX`)
- **Worker**: `YourSubaccount.worker01`
- **Password**: `x` or `123`

### 2. Litecoin / DOGE Merge Mining (Antminer L7 / L9)
- **URL**: `stratum+tcp://YOUR_PROXY_IP:10860`
- **Worker**: `YourLTCAccount.l9_01`
- **Password**: `x`
- **Tip**: Locked-`extranonce` ASICs (Antminer L9, VolcMiner, Elphapex) are auto-detected and use native handshake tickets seamlessly during fee cycles.

### 3. Kaspa (Antminer KS5 / IceRiver KS5L / KS0)
- **URL**: `stratum+tcp://YOUR_PROXY_IP:14300`
- **Worker**: `kaspa:your_wallet_address.ks5_01`
- **Tip**: Keep `Auto inject d=8192` enabled in Advanced Settings for high-hashrate KS3/KS5 rigs; **uncheck `d=8192` for low-hashrate IceRiver KS0 units** to prevent long intervals without valid shares.

### 4. ETC / ETHW (Antminer E9 Pro, Jasminer/iPollo ASIC & GPUs)
- Automatically supports both `EthProxy` and `EthereumStratum/1.0.0`, with 8-byte hex Nonce alignment enabled by default for Antminer E9 / E9 Pro. Use `SpecialPoolRules` (e.g. `ethproxy=etc.f2pool.com:8118`) when mixing both protocols on one port.

### 5. ZEC / ZEN Equihash (Antminer Z15, etc.)
- Native ZIP-301 two-tuple `subscribe` and single-argument `mining.set_extranonce` support with same-value suppression and length-mismatch protection.

### 6. GPU / CPU Mining Software (SRBMiner-MULTI / XMRig)
```bash
# ETC / PRL example (SRBMiner-MULTI)
SRBMiner-MULTI.exe --algorithm etchash --pool YOUR_PROXY_IP:10715 --wallet YourETCWallet.gpu01
SRBMiner-MULTI.exe --algorithm pearlhash --pool YOUR_PROXY_IP:10332 --wallet YourPRLAccount.worker01

# XMR / QTC CPU example (XMRig)
xmrig -o YOUR_PROXY_IP:14500 -u YourWallet.cpu01 -p x
```

### 7. Optional Security Directive: Strict `config-version` Blocking
A few anomalous firmwares send a `config-version` extension inside `mining.configure`. By default LinkProxy logs a warning without disconnecting; to enforce strict disconnection, add `-reject-config-version` in **Advanced Settings → Low-Level Debug → AdvanceParams** (stripped before forwarding to the pool).
