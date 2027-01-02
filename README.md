<div align="center">
  <a href="https://github.com/linkproxy-net/linkproxy">
    <img src="images/logo.png" alt="LinkProxy Logo" width="128" height="128" />
  </a>

  <h1>LinkProxy</h1>

  <p>
    <strong>企业级高性能多币种 Stratum / EthProxy 网络分流与加密中转服务</strong>
  </p>

  <p>
    万台高并发 · 严格 1:1 会话 · 隐身 WSS 加密隧道 · 厂商级防封熔断 · 49 币种深度兼容 (BTC / LTC / KAS / ETC / ZEC / PRL / QTC)
  </p>

  <p align="center">
    <strong>简体中文</strong>
    ·
    <a href="README_EN.md">English</a>
    ·
    <a href="https://linkproxy-net.github.io/linkproxy/">在线手册 (中文)</a>
    ·
    <a href="https://linkproxy-net.github.io/linkproxy/en/">Online Manual (EN)</a>
    ·
    <a href="https://linkproxy-net.github.io/gpu-overclock-database/">⚡ 显卡超频数据库</a>
  </p>

  <p>
    <a href="https://github.com/linkproxy-net/linkproxy/releases/latest"><img src="https://img.shields.io/badge/Release-v2.5.0-blue.svg?style=flat-square" alt="Version"></a>
    <a href="https://linkproxy-net.github.io/linkproxy/"><img src="https://img.shields.io/badge/Docs-%E5%AE%98%E6%96%B9%E5%9C%A8%E7%BA%BF%E6%89%8B%E5%86%8C-brightgreen.svg?style=flat-square" alt="Docs"></a>
    <img src="https://img.shields.io/badge/Protocol-Stratum%20%7C%20EthProxy-success.svg?style=flat-square" alt="Protocol">
    <img src="https://img.shields.io/badge/Platform-Linux%20%7C%20Windows-lightgrey.svg?style=flat-square" alt="Platform">
    <img src="https://img.shields.io/badge/License-MIT-orange.svg?style=flat-square" alt="License">
    <a href="README_EN.md"><img src="https://img.shields.io/badge/Language-English-blue?style=flat-square" alt="English"></a>
  </p>
</div>

---

## 🚀 系统架构与核心特性

LinkProxy 针对 BTC、LTC、Kaspa、ETC、PRL、QTC 等主流 ASIC 算力芯片与 GPU/CPU 计算集群开发，深度对齐底层 Stratum 协议会话生命周期与硬件状态机，提供高并发网关服务、动态难度自适应、零算力损失平滑分流与 Web 可视化管理。

<div align="center">
  <img src="images/architecture.svg" alt="LinkProxy Architecture" width="100%"/>
</div>

### 核心优势

- **严格 1:1 Stratum 会话纪律**：每台矿机独享物理上游会话，彻底杜绝粗暴复用引发的任务空间冲突、芯片寄存器溢出与矿池拒绝率激增。
- **平滑切池与常驻预热抽水槽位池 (`FeeSlotPool`)**：默认内置预热抽水槽位池（单 IP 零重复握手）、10ms 步进同步、Coinbase 前缀无损拼接（阿瓦隆等锁寄存器机型免断连热切）及特殊机型原生握手票据双模式，切池期间 **0 算力板复位**。
- **厂商级双层出站防封与 ViaBTC 专项加固 (`OutboundGovernor`)**：自动聚合同一矿池厂商（如 ViaBTC 全域）进行 25 连接/秒平滑拨号整形，遇到 `<2.5s` 0 字节即时 FIN/RST 时自动指数退避熔断并禁止切向同厂商备池；内置 ViaBTC 只读保活与畸形帧本地预检，大幅缓解单公网 IP 集体重连触发封禁。
- **隐身 HTTPS/WebSocket (Stealth WSS) 抗 DPI 加密隧道**：基于标准 `TLS 1.2+` + `SPKI SHA-256` 指纹锁定 + RFC 5705 双向鉴权（主动探测回显标准 `nginx` 404 诱饵），支持 **Zstd（90%+ 压缩比）** 与 **Snappy** 双引擎切换；单文件免配置客户端原生兼容 **Linux 与 Win7~Win11（32/64 位）**，支持在线热下发端口映射与远程重启。
- **O(1) 重复份额预拦截 & 跨块陈旧包净化**：本地滑动窗口去重（`RecentShareTracker`）与跨父块陈旧废包智能净化，保护矿机免遭矿池风控惩罚。
- **全能企业级运维与多端面板**：内置 **49 个币种预设 + 自定义币种**、**多机群控**、**L4 纯转发与实时嗅探器**、**客户只读观察者看板**、**手机竖屏自适应控制台**，以及 **二级操作密码 + TOTP 双因素认证 + Web IP 白名单 (404 隐匿) + Prometheus `/metrics`**。

### 💡 为什么选择 LinkProxy？（对标传统代理）

针对传统矿机中转软件在实机运维中的历史硬伤，LinkProxy 进行了底层重构：

| 对比维度 | 传统中转软件 (minerProxy / 早期代理) | LinkProxy v2.5.0 企业级网关 |
| :--- | :--- | :--- |
| **会话复用** | 强行将多台矿机复用单条上游连接，易导致会话空间冲突与拒绝率飙升 | **严格 1:1 Stratum 独立会话**，每台矿机状态隔离，符合主流矿池规范 |
| **切池与抽水稳定性** | 每次切抽高频短建连、强刷任务队列，易引发芯片复位与 ViaBTC 风控 | **常驻预热槽位池 + 10ms 步进 + Coinbase 前缀无损拼接 + 特殊机型票据**，**0 芯片重启** |
| **防封与重复份额过滤** | 无出站限速且原样透传重复/畸形份额，集体重连极易触发封 IP | **厂商级出站拨号限流 + 0 字节 FIN 熔断 (`OutboundGovernor`) + O(1) 本地去重** |
| **网络闪断防抖** | 矿池或本地网络秒级断开即判定离线并重置数据，控制台频繁报警 | **3 分钟优雅离线防抖缓存 + 2 分钟告警防抖**，重连无缝保留累积份额与曲线 |
| **跨国抗干扰隧道** | 明文特征头易被 DPI 识别阻断，或需额外配置复杂第三方代理 | **隐身 HTTPS/WSS 隧道 + nginx 404 诱饵 + Zstd(90%+)/Snappy 双引擎**，单文件兼容 Win7~Win11 |
| **安全与托管运维** | 弱口令暴露，缺乏操作审计、二次校验与客户只读查看能力 | **随机强账密 + bcrypt + 二级密码 + TOTP + IP 白名单(404) + 客户观察者链接 + 多机群控** |
| **多币种与新算法** | 仅支持少数老币，同名币种易混算，新币难以解析分流 | 原生支持 **49 个内置币种预设 + 自定义代号**（PRL / QTC / QUBIT / KAS / ZEC ZIP-301 等） |

---

## 📚 深度技术文档与运维手册

| 章节 | 文档说明 | 重点关注内容 |
| :--- | :--- | :--- |
| **[00. 用户手册总览](docs/README.md)** | 产品全景与导航 | 7 大控制台模块总览、3 种推荐组网与按场景快捷入口 |
| **[01. 安装部署与快速上手](docs/01_quickstart.md)** | 安装部署与初始化 | 服务器与内存规划、Linux 一键安装、Windows 服务部署、首次登录 |
| **[02. 组网、群控与纯转发](docs/02_architecture.md)** | 生产组网与拓扑设计 | 直连代理、跨境隐身 WSS 隧道、L4 纯转发、多机群控与客户观察者看板 |
| **[03. 端口管理与矿池配置](docs/03_ports_and_pools.md)** | 端口与上下游协议 | `SSLMIX`/`ZSTD-TLS` 下游协议、6 种上游协议、地址簿、主备自动回切、FX/RMS/CSV 导入 |
| **[04. 抽水设置与矿池模式](docs/04_fee_mining.md)** | 抽水分账与归集 | 同池/跨池平滑抽水、多钱包标签、VIP 免抽与定向比例、在线热改抽水、统一归集 |
| **[05. 隐身加密中转隧道](docs/05_encrypted_tunnel.md)** | 跨境加密专线教程 | Stealth WSS 防探测、Zstd/Snappy 选择、一键脚本与 Win7~Win11 客户端、`-max-streams` |
| **[06. 高级设置与专家指令](docs/06_advanced_vardiff.md)** | 内核防封与准入控制 | 8 大默认内核能力、木马黑名单重定向、`SpecialPoolRules`、`AdvanceParams` 全表 |
| **[07. 安全加固与监控告警](docs/07_security_defense.md)** | 生产安全与诊断 | 二级密码、TOTP、IP 白名单/安全路径、观察者链接、Prometheus、多渠道告警与 5 维日志 |
| **[08. 币种矩阵与矿机配置](docs/08_coins_matrix.md)** | 49 币种配置实战 | 49 个内置币种总表、`QTC`/`QUBIT` 与 `QUAI` 隔离、主流 ASIC/GPU/CPU 配置示例 |
| **[09. 常见问题排错 FAQ](docs/09_faq_troubleshooting.md)** | 排错与应急急救 | 连不上自检、陈旧/拒绝/抽水拒绝诊断、ViaBTC 防拉黑说明、全套 CLI 急救参数 |

> 📖 **官方在线完整手册**：[https://linkproxy-net.github.io/linkproxy/](https://linkproxy-net.github.io/linkproxy/) · [目录索引](docs/SUMMARY.md)

---

## 📦 极速安装与部署

### 1. Linux 一键安装（推荐，支持 Ubuntu / Debian / CentOS / Rocky）

**国内服务器加速安装（自动探测最优节点）：**
```bash
curl -fsSL https://ghfast.top/https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo bash
```

**海外服务器 / 官方直连：**
```bash
curl -fsSL https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo bash
```

安装完成后，首次启动会自动生成随机高强度管理员账号与密码并在终端打印：
* **控制台入口**：`http://您的服务器IP:面板端口/ui/`
* **管理凭据维护**：任意终端输入 `linkproxy` 唤出交互式管理菜单（选项 `[9]` 支持重置密码、修改端口与应急关闭 IP 白名单）。

### 2. International English Installation (Unified Installer)

```bash
curl -fsSL https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo LP_LANG=en bash
```

### 3. Windows 64 位运行

前往 [Releases 页面](https://github.com/linkproxy-net/linkproxy/releases/latest) 下载 `linkproxy-windows-amd64.zip`：
1. 解压后双击 [windows/start.bat](windows/start.bat) 即可前台启动控制台。
2. 生产环境建议右键管理员执行 [windows/install-service.bat](windows/install-service.bat)，一键注册为后台静默开机自启服务。

---

## 🛠️ 仓库生态与实用工具导航

* **运维脚本库 (`scripts/`)**：
  * [scripts/sysctl-tune.sh](https://github.com/linkproxy-net/linkproxy/blob/main/scripts/sysctl-tune.sh) —— 一键配置万台矿机高并发 Linux 内核网络栈与 BBR 拥塞控制
  * [scripts/check-ports.sh](https://github.com/linkproxy-net/linkproxy/blob/main/scripts/check-ports.sh) —— 本地与远程矿池端口连通性及延迟自检
* **系统服务与运维 (`linux/`)**：
  * [linux/linkproxy.service](https://github.com/linkproxy-net/linkproxy/blob/main/linux/linkproxy.service) —— 标准生产级 Systemd 服务单元
  * [linux/update.sh](linux/update.sh) —— 独立平滑热升级与失败自动回滚脚本
* **Windows 支持套件 (`windows/`)**：
  * [windows/start.bat](windows/start.bat) —— 前台带日志启动脚本
  * [windows/install-service.bat](windows/install-service.bat) —— 计划任务后台自启安装工具
  * [windows/uninstall-service.bat](windows/uninstall-service.bat) —— 后台服务一键卸载清理

---

## ⚡ 矿机硬件与主流固件全面兼容验证

LinkProxy 针对主流硬件算力板状态机与第三方超频/降频固件进行了高强度实机长周期验证，无论是在线切池、平滑分流还是网络闪断恢复，均确保 **0 算力板复位、0 芯片重启、0 丢包**：

| 分类 | 品牌 / 固件 / 内核 | 重点支持型号与兼容特性 |
| :--- | :--- | :--- |
| **主流 ASIC 品牌** | **蚂蚁矿机 (Bitmain Antminer)** | • 支持 S21 / S21 XP / S21 Pro / S19 / S19 Pro / S19 XP / S19j Pro / T21 / T19<br>• 支持莱特/狗狗系列：L9 / L7 / L3+<br>• 支持 ETC/ETHW 专业机：E9 / E9 Pro (8字节 Nonce 严格对齐)<br>• 支持 Kaspa 系列：KS5 / KS5 Pro / KS3；Alephium 系列：AL3 |
| | **神马矿机 (MicroBT Whatsminer)** | • 支持 M50 / M50S / M50S++ / M30S / M30S+ / M30S++ / M20S 全系水冷/风冷机型<br>• 针对神马底层握手协议时序优化，杜绝握手超时与假死 |
| | **阿瓦隆矿机 (Canaan Avalon)** | • 支持 A1566 / A1466 / A1346 / A1246 系列<br>• 原生适配阿瓦隆严格的 `mining.authorize` 与下发难度时序编排 |
| | **冰河矿机 (IceRiver)** | • 支持 KS5L / KS3M / KS3 / KS2 / KS1 / KS0 Pro / KS0 (Kaspa 全系列)<br>• 支持 AL0 / AL1 (Alephium 系列) 极速微块低延迟分流 |
| | **茉莉 / 菠萝 / 芯动 / 金贝** | • **茉莉 (Jasminer)**：X16-Q / X16-P / X4 全系 Etchash 芯片高并发兼容<br>• **菠萝 (iPollo)**：V1 / V1 Mini 系列<br>• **芯动 (Innosilicon)**：A11 / A10 Pro / T3+ / T2T<br>• **金贝 (Goldshell)**：AL-BOX / KA-BOX / MINI-DOGE / E-XB |
| **第三方超频与集群固件** | **Vnish Firmware** | • 全球矿场装机量最高的 S19/S21 第三方超频固件，支持自动调频与欠压保护<br>• 100% 兼容 Vnish 智能调频与温度监控通道，切池零断开 |
| | **Braiins OS / Braiins OS+ (BOS)** | • 北美及欧洲大型机构标准开源固件，完美支持标准 Stratum V1 与快速响应 |
| | **Hiveon ASIC Firmware** | • HiveOS 矿场集群专用固件，状态机完全对齐，支持批量集群下发与热平滑分流 |
| | **MSKminer / Mara / LuxOS** | • 原生适配 MSKminer、Marathon (Mara) 及 LuxOS 等工业级固件的高频心跳与状态回传 |
| | **官方原厂固件** | • 100% 兼容 Bitmain 官方最新原厂固件、Whatsminer 官方原厂固件与 Canaan 官方固件 |
| **显卡 (GPU) 与 处理器 (CPU)** | **主流 GPU 算力内核** | • **SRBMiner-MULTI**：PRL (Pearlhash)、QTC (Quantus) 新币首发推荐内核<br>• **lolMiner / GMiner / T-Rex / TeamRedMiner / NBMiner / Rigel / BzMiner**：支持 ETC、RVN、Kaspa、ALPH、IRON 等全系显卡挖矿内核 |
| | **CPU 算力内核** | • **XMRig**：Monero (XMR)、Zephyr (ZEPH)、QTC CPU 算力节点 100% 极速直连 |

---

## 🌐 全主流矿池深度兼容与验证

LinkProxy 针对国内外顶级矿池的 Stratum 协议方言、VarDiff 动态难度下发与切块机制进行了全方位的实机长周期验证，全面保障 **0 漏报、0 丢包、0 算力抖动**：

| 矿池分类 | 支持矿池与生态 | 兼容特性与深度优化 |
| :--- | :--- | :--- |
| **主流综合大池** | **鱼池 (F2Pool)**、**微比特 (ViaBTC)**、**蚂蚁矿池 (AntPool)**、**币安矿池 (Binance Pool)**、**币印 (Poolin)** | • **ViaBTC**：深度解决矿机授权前下发难度的时序竞争，保障阿瓦隆与神马机型稳定握手<br>• **F2Pool**：全状态严格对齐，切池毫秒级同步，支持 Kaspa 可选高难度注入优化<br>• **AntPool / Binance**：完美兼容观察者模式与多级子账户切分分流 |
| **头矿与极速上新** | **Kryptex Pool**、**WoolyPooly**、**HeroMiners**、**2Miners**、**HummerPool (蜂鸟)** | • **Kryptex**：原生适配多区域高速接入点，极速跟进最新上线 PoW 币种<br>• **头矿矩阵**：首发支持 **PRL (Pearlhash)**、**QTC (Quantus)**、**Kaspa**、**ALPH** 等热门首发币<br>• **小币微缓冲**：为高频出块币种提供专用快速确认通道，拒绝率显著降低 |
| **海外及机构专区** | **Foundry USA**、**EMCD**、**NiceHash**、**MiningPoolHub**、**Pool-X** | • **NiceHash**：严格对齐 Stratum/SSL 规范与动态会话协商扩展协议<br>• **跨国容灾**：支持高延迟跨境链路自适应 KeepAlive 与 BBR 拥塞控制 |

---

## ⛏️ 支持币种与算法

| 分类 | 币种 | 协议类型 | 算法与特性 | 兼容设备 |
| :--- | :--- | :--- | :--- | :--- |
| **热门 PoW 新币** | **PRL (珍珠币)** | Stratum (JSON-RPC) | Pearlhash (高并发流式分流，算力零衰减) | RedPearl / SRBMiner 算力节点 |
| | **QTC (Quantus)** | Stratum | Poseidon2-Goldilocks (定制算法原生兼容) | Quantus GPU / CPU 算力节点 |
| **SHA-256 (ASIC)** | **BTC / BCH** | Stratum V1 | SHA-256 (ASIC 深度优化，芯片级零抖动) | 蚂蚁 S19/S21、神马 M30/M50、阿瓦隆 |
| | **BSV** | Stratum V1 | SHA-256 (大区块极速透传) | 全系列 SHA-256 矿机 |
| | **FB (Fractal Bitcoin)** | Stratum V1 | SHA-256 (分形网络原生适配) | 蚂蚁 S19/S21、神马系列 |
| | **QUAI-SHA256** | Stratum V1 | SHA-256 (Quai 矩阵原生支持) | SHA-256 ASIC 矿机 |
| | **XEC (eCash) / DGB** | Stratum V1 | SHA-256 (多链与雪崩协议支持) | 全系列 SHA-256 矿机 |
| **Scrypt & Kaspa** | **LTC** | Stratum V1 | Scrypt (含 DOGE/BELLS 联合挖矿) | 蚂蚁 L7/L9、金贝系列 |
| | **QUAI-SCRYPT** | Stratum V1 | Scrypt (Quai 矩阵原生支持) | Scrypt ASIC 矿机 |
| | **KAS (Kaspa)** | Stratum | kHeavyHash (超低延迟并行通道，高频微块优化) | 冰河 KS3/KS5、蚂蚁 KS3/KS5 |
| | **ZEC** | Stratum | Equihash (零知识证明 PoW 优化) | 蚂蚁 Z11/Z15 |
| **Ethash / Etchash** | **ETC** | EthProxy / Stratum | Etchash (全系列显卡与专业 ASIC 兼容) | GPU 显卡矿机、茉莉/菠萝 ASIC |
| | **ETHW / OCTA** | EthProxy / Stratum | Ethash (全系列显卡与专业 ASIC 兼容) | GPU 显卡矿机、主流 ASIC |
| **显卡 (GPU) 矩阵** | **QUAI-KAWPOW / RVN** | Stratum | KawPow (显卡集群高并发分流) | NVIDIA / AMD 显卡集群 |
| | **TARI-C29** | Stratum | Cuckaroo29 (高性能显卡计算支持) | 高显存 GPU 算力节点 |
| | **IRON (Iron Fish)** | Stratum | FishHash (隐私计算显卡优化) | 全系列 GPU 矿机 |
| | **XEL (Xelis)** | Stratum | XelisHash (抗 ASIC 算法深度适配) | 现代 GPU 显卡集群 |
| | **ERG (Ergo)** | Stratum | Autolykos2 (显存友好型 GPU 优化) | 全系列 GPU 矿机 |
| | **CFX (Conflux)** | Stratum | Octopus (树图共识高并发透传) | 全系列 GPU 矿机 |
| | **NEXA** | Stratum | NexaPow (高扩展 GPU 计算支持) | NVIDIA / AMD 显卡集群 |
| | **XNA / NEURAL** | Stratum | KawPow (显卡矩阵高并发分流) | 全系列 GPU 矿机 |
| **其他专用 ASIC** | **ALPH (Alephium)** | Stratum | Blake3 (高并发微块极速通道) | 冰河 AL0/AL1、蚂蚁 AL3 |
| | **TARI-SHA3X** | Stratum | SHA3X (ASIC 硬件深度兼容) | Tari ASIC 算力硬件 |
| **处理器 (CPU) 矩阵** | **XMR (Monero)** | Stratum | RandomX (CPU 隐私计算密集型优化) | AMD EPYC / Ryzen / Intel CPU |
| | **ZEPH (Zephyr)** | Stratum | RandomX (多线程算力平衡优化) | 全系列 CPU 算力节点 |
| | **TARI-RX** | Stratum | RandomX (处理器混合挖矿深度兼容) | 全系列 CPU 算力节点 |
| **经典主流代币** | **SC / DASH / CKB / ALEO** | Stratum | Blake2b / X11 / Eaglesong / ZKP 证明分流 | 蚂蚁 D7/D9/K7、GPU 集群 |
| **通用扩展** | **自定义代币** | 自适应 | 兼容主流 Stratum 变体与 JSON-RPC | 全系列矿机与算力软件 |

---

## 🛠️ 生态配套工具

* 🌐 **[显卡挖矿超频参数速查面板 (GPU Overclock Database)](https://linkproxy-net.github.io/gpu-overclock-database/)**
  * **币种与型号速查**：汇集主流显卡与币种（PRL / QTC / RVN / ETC / IRON / XEL 等）最佳超频预设。
  * **多平台参数换算**：自动换算 Windows 小飞机 (Afterburner) 显存偏移量（防止驱动挂起），一键生成并复制内核 `--cclock / --mclock / --pl` 启动参数。
  * **静态数据维护**：支持跨平台算力调优参数快速检索与离线导出。

---

## 💬 交流与社区支持

* **Telegram 官方交流群**：[点击加入 Telegram 群组](https://t.me/+fKG-u6OEDexlMDIx)
* **官方在线手册**：[https://linkproxy-net.github.io/linkproxy/](https://linkproxy-net.github.io/linkproxy/)
* **开源许可说明**：本仓库内的部署运维脚本与技术文档基于 [MIT License](https://github.com/linkproxy-net/linkproxy/blob/main/LICENSE) 授权发布。

* 点击链接加入群聊【珍珠币prl/kas/asic】：https://qm.qq.com/q/RXC3uypUs0
<div align="center">
  <img width="280" alt="加群二维码" src="https://github.com/user-attachments/assets/d5be5fbb-641f-467a-aeee-7ea5bd564411" />
  <p>扫一扫二维码，加入群聊</p>
</div>
