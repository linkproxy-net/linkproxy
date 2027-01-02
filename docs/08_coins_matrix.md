# 08. 支持币种与矿机配置示例

控制台「新建/编辑端口」的币种下拉框内置 **49 个币种预设**，按算法家族分组，与前端 `ConfigModal.vue` 的币种目录逐项一致。未内置的币种可选择 `ANY_COIN` 通用直通，或直接填写自定义币种代号（`^[A-Z0-9_-]{2,16}$`）。

- 下表「默认算力单位」是该币种在算力为 0 或矿机离线时控制台显示的单位，与后端 `GetCoinDefaultUnit` 保持一致；有算力时会按数值自动换算到合适的量级。
- 本文示例统一使用占位符 `YOUR_PROXY_IP:<端口>`，实际部署请替换为您的代理服务器公网/内网 IP 及监听端口。

---

<a id="15-种主流支持币种列表"></a>

## 49 个内置币种预设总表

### 热门 PoW 新币

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **PRL** | 珍珠币 Perle | Pearlhash | GH/s | 原生协议帧解析与算力折算 |
| **QTC** | Quantus | Poseidon2 | KH/s | 与 QUBIT 是两条不同的链，算法与单位均独立 |
| **QUBIT** | Qubitcoin | QHash | MH/s | 部分矿机固件标注为 K1-QTC，请按 QUBIT 建端口 |

### 主流 SHA256 (ASIC)

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **BTC** | 比特币 Bitcoin | SHA256d | TH/s | 蚂蚁 S19/S21、神马 M30/M50、阿瓦隆等 |
| **BCH** | 比特现金 Bitcoin Cash | SHA256d | TH/s | SHA256 ASIC 通用 |
| **BSV** | Bitcoin SV | SHA256d | TH/s | SHA256 ASIC 通用 |
| **FB** | 分形比特币 Fractal Bitcoin | SHA256d | TH/s | SHA256 ASIC 通用 |
| **QUAI-SHA256** | Quai (SHA256 ASIC) | SHA256d | TH/s | Quai 的 SHA256 算法端口 |
| **XEC** | eCash 雪崩 | SHA256d | TH/s | SHA256 ASIC 通用 |
| **DGB** | 极比特 DigiByte | SHA256d | TH/s | 按 SHA256 ASIC 接入 |

### Scrypt / Kaspa / Zcash

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **LTC** | 莱特币 Litecoin（含 DOGE / BEL） | Scrypt | GH/s | 联合挖矿；DOGE、BEL、BELLS 按 LTC 端口接入 |
| **QUAI-SCRYPT** | Quai (Scrypt ASIC) | Scrypt | GH/s | Quai 的 Scrypt 算法端口 |
| **KAS** | Kaspa | kHeavyHash | TH/s | 蚂蚁 KS 系列、冰河系列 |
| **ZEC** | 大零币 Zcash | Equihash 200,9 | Sol/s | 蚂蚁 Z15 系列，原生兼容 ZIP-301 二元订阅与单参 `set_extranonce` |

### Equihash / BeamHash (Sol/s)

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **BEAM** | Beam | BeamHash | Sol/s | GPU / ASIC |
| **ZEN** | Horizen | Equihash | Sol/s | Equihash ASIC（原生兼容 ZIP-301） |
| **FLUX** | Flux | ZelHash | Sol/s | GPU（原生兼容 ZIP-301） |
| **BTG** | 比特黄金 Bitcoin Gold | Equihash (Zhash) | Sol/s | GPU（原生兼容 ZIP-301） |

### Ethash / Etchash

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **ETC** | 以太经典 Ethereum Classic | Etchash | MH/s | GPU 与 Etchash ASIC（蚂蚁 E9/茉莉/菠萝） |
| **ETHW** | 以太分叉 EthereumPoW | Ethash | MH/s | GPU 与 Ethash ASIC |
| **OCTA** | OctaSpace | Ethash | MH/s | GPU |

### 显卡 (GPU)

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **QUAI** | Quai (KawPow GPU) | KawPow | MH/s | Quai 的显卡算法端口 |
| **QUAI-KAWPOW** | Quai KawPow | KawPow | MH/s | 与 QUAI 相同算法的显式代号 |
| **RVN** | 乌鸦币 Ravencoin | KawPow | MH/s | GPU |
| **XEL** | Xelis | XelisHash | KH/s | GPU / CPU |
| **ERG** | 尔格 Ergo | Autolykos2 | MH/s | GPU |
| **CFX** | 树图 Conflux | Octopus | MH/s | GPU（兼容 `mining.subscribe` 首参鉴权） |
| **ZANO** | Zano | ProgPowZ | MH/s | GPU |
| **NEB** | Neural Engine Byte | 原生协议 | GH/s | GPU |
| **PROX** | Proxima | 直通 | GH/s | 协议原样转发 |
| **NEXA** | Nexa | NexaPow | MH/s | GPU |
| **IRON** | 铁鱼 Iron Fish | Iron Fish 原生协议 | TH/s | 支持 IronFish body 帧 |
| **XNA** | Neurai | KawPow | MH/s | GPU |
| **KLS** | Karlsen | KarlsenHash | MH/s | GPU |
| **SDR** | Sedra | SedraHash | MH/s | GPU |
| **GRIN** | Grin | Cuckatoo | MH/s | GPU / ASIC |
| **AE** | Aeternity | Cuckoo Cycle | MH/s | GPU |

### 专用 ASIC

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **ALPH** | Alephium | Blake3 | TH/s | 专用 ASIC（冰河 AL0/AL1、蚂蚁 AL3） |
| **RXD** | Radiant | SHA512/256d | GH/s | 专用 ASIC / GPU |
| **SC** | 云储币 Siacoin | Blake2b | TH/s | 专用 ASIC（主流矿池现已改为纯 76 位钱包地址直挖） |
| **DASH** | 达世币 Dash | X11 | GH/s | 蚂蚁 D9 等 X11 ASIC |
| **CKB** | Nervos CKB | Eaglesong | TH/s | 蚂蚁 K7 等 |
| **HNS** | 握手币 Handshake | Blake2b + SHA3 | MH/s | 专用 ASIC |
| **KDA** | Kadena 嘉丁拿 | Blake2s | MH/s | 专用 ASIC |
| **ALEO** | Aleo | zkSNARK (PoSW) | P/s | 兼容冰河 (IceRiver) 等 ASIC 帧格式 |

### 处理器 (CPU)

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **TARI** | Tari | RandomX | KH/s | CPU |
| **XMR** | 门罗币 Monero | RandomX | KH/s | CPU，支持 CryptoNote `login` 协议 |
| **ZEPH** | 西风币 Zephyr | RandomX | KH/s | CPU |

### 通用直通与自定义币种

| 币种代号 | 名称 | 核心算法 | 默认算力单位 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **ANY_COIN** | 任意币种直通 | 不解析 | MH/s | 首包不做 Stratum 方法校验，允许非 JSON 二进制帧原样转发 |

---

<a id="新币种原生支持-prl--qtc"></a>

## 新币种原生支持与同名币种隔离

- **PRL（Perle / Pearlhash）与 QTC（Quantus / Poseidon2）**：内置原生帧解析与精确算力折算（PRL 默认 `GH/s`，QTC 默认 `KH/s`）。
- **QTC 与 QUBIT 严格隔离**：`QTC` 是 Quantus（Poseidon2，`KH/s`），`QUBIT` 是 Qubitcoin（QHash，`MH/s`）。矿机固件若标注「K1-QTC」，实际为 QHash 链，请务必选择 **`QUBIT`** 建端口，切勿混用。
- **Quai 三算法独立建口**：`QUAI` / `QUAI-KAWPOW` 为显卡 KawPow，`QUAI-SHA256` 为 SHA256 ASIC，`QUAI-SCRYPT` 为 Scrypt ASIC，三者难度口径互不相通，须分别创建独立端口。
- **Siacoin (`SC`) 钱包模式提示**：鱼池等主流矿池已取消 `SC` 子账户模式，改用 76 位十六进制纯钱包地址直挖，配置矿机及分账钱包时请直接使用完整 SC 钱包地址。

---

## 常见矿机后台配置示例

在矿机后台或挖矿软件中将矿池地址指向代理服务器 IP 与监听端口即可：

### 1. BTC 比特币（蚂蚁 S19/S21、神马 M30/M50、阿瓦隆）
- **URL**：`stratum+tcp://YOUR_PROXY_IP:10690`（如端口为 `SSLMIX`，填 `stratum+ssl://` 同样可用）
- **Worker**：`YourSubaccount.worker01`
- **Password**：`x` 或 `123`

### 2. LTC 莱特币 / DOGE 联合挖矿（蚂蚁 L7 / L9）
- **URL**：`stratum+tcp://YOUR_PROXY_IP:10860`
- **Worker**：`YourLTCAccount.l9_01`
- **Password**：`x`
- **提示**：蚂蚁 L9 / VolcMiner / Elphapex 等锁 `extranonce` 特殊机型已被引擎自动识别，切抽时无缝走原生握手票据，无需手工折腾。

### 3. KAS Kaspa（蚂蚁 KS5 / 冰河 KS5L / KS0）
- **URL**：`stratum+tcp://YOUR_PROXY_IP:14300`
- **Worker**：`kaspa:your_wallet_address.ks5_01`
- **提示**：KS3/KS5 等高算力机建议保留高级设置中的 `自动注入 d=8192`；**接入冰河 KS0 等小算力机型请取消勾选 `d=8192`** 以免难度过高长时间无提交。

### 4. ETC / ETHW（蚂蚁 E9 Pro、茉莉/菠萝 ASIC 与 GPU）
- 代理自动兼容 `EthProxy` 与 `EthereumStratum/1.0.0`，并默认启用蚂蚁 E9 / E9 Pro 8 字节 Nonce 无损对齐；如同一端口混接两种协议可配置 `SpecialPoolRules`（如 `ethproxy=etc.f2pool.com:8118`）。

### 5. ZEC / ZEN Equihash（蚂蚁 Z15 等）
- 原生支持 ZIP-301 二元 `subscribe` 与单参 `mining.set_extranonce`，同值自动抑制、不等长自动跳过以防误断矿机。

### 6. GPU / CPU 挖矿软件（SRBMiner-MULTI / XMRig）
```bash
# ETC / PRL 示例 (SRBMiner-MULTI)
SRBMiner-MULTI.exe --algorithm etchash --pool YOUR_PROXY_IP:10715 --wallet YourETCWallet.gpu01
SRBMiner-MULTI.exe --algorithm pearlhash --pool YOUR_PROXY_IP:10332 --wallet YourPRLAccount.worker01

# XMR / QTC CPU 示例 (XMRig)
xmrig -o YOUR_PROXY_IP:14500 -u YourWallet.cpu01 -p x
```

### 7. 可选安全指令：`config-version` 严格拦截
少数异常矿机固件会在 `mining.configure` 中携带 `config-version` 扩展。代理默认仅告警、不断开；如需严格拦截断开，可在端口 **「高级设置 → 底层调试 → AdvanceParams」** 中填入 `-reject-config-version`（仅代理内部生效，不会透传给矿池）。
