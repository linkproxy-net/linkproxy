# 09. 常见问题排错与运维急救手册

本章汇总 LinkProxy v2.5.0 日常生产中最常遇到的连通性、拒绝率、ViaBTC 防封以及管理员凭据急救方案。

---

## 矿机连不上代理端口四步自检

1. **检查云服务器安全组与系统防火墙（最常见原因）**：
   - 在云厂商（AWS / 阿里云 / 腾讯云 / 华为云）控制台的**安全组入方向规则**中放行对应 TCP 端口；
   - 如 Linux 启用了 `ufw` 或 `firewalld`，同步放行：`sudo ufw allow 10690/tcp`。
2. **确认服务正在监听该端口**：
   ```bash
   ss -tulpn | grep 10690
   ```
   若无输出，检查端口是否被系统内其他进程占用，或在控制台检查该端口右侧开关是否为 `◉ ON`。
3. **核对下游接入协议是否误配**：
   - 矿机直连请务必使用 **`SSLMIX`**（或 `TCP`），切勿将直连矿机指向仅接收加密隧道客户端的 **`ZSTD-TLS`** 端口，或将明文矿机指向强制加密的 **`SSL`** 端口。
4. **排查 NAT 矿场是否误设单 IP 限流**：
   - 若多台矿机通过同一公网宽带 IP 接入，检查端口 **「高级设置」** 中的 **「单源 IP 最大连接数 (`MaxConnectionsPerIp`)」** 与 **「单 IP 未认证上游拨号上限 (`MaxUnauthUpstreamPerIp`)」**，确保两者为 **`0`**（不限制）。

---

## 陈旧、主池拒绝与抽水拒绝精准排查

控制台矿机列表已将份额明确拆分为 **有效 / 陈旧 (`Stale`) / 拒绝 (`Invalid`)** 以及 **抽水有效 (`拒 N`)**。发现异常时，第一步请先点击该矿机右侧 **「日志」** 按钮，切换到 **「拒绝份额」** 与 **「抽水记录」** 查看矿池返回的原始报错码（如需长期落盘复盘，可临时在端口高级设置勾选「开启底层 Stratum 原始报文抓包日志」）：

1. **陈旧份额偏高（`[21, "Job not found"]` / `Stale`）**：
   - **查代理到矿池延迟**：在端口列表看矿池 Ping 延迟，超过 `150ms` 建议换就近机房节点；
   - **查矿场到代理的公网丢包与 TCP 重传**：在 Linux 服务器运行 `ss -etni | grep <端口号>`，若看到矿场 IP 对应连接存在持续 `Send-Q` 积压或 `timer:(on, ..., 2)` 超时重传，说明矿场本地宽带存在明显丢包，旧块 Share 在重传队列里延误 1~3 秒后才抵达代理并撞上新块切换。**最佳实践**：在矿场内网部署 `linkproxy-tunnel` 走隐身 WSS 压缩隧道专线，并在服务端开启 BBR 拥塞控制（`scripts/sysctl-tune.sh`）。
2. **主池拒绝（`Duplicate share` / `Low difficulty share` / `Bad user name`）**：
   - 核对矿机配置的币种算法与端口币种是否一致（例如 `QTC` 与 `QUBIT`、Quai 三算法严禁混用）；
   - 如连接 **ViaBTC** 时日志提示矿工名含非法分隔符或截断，可在端口 `AdvanceParams` 中添加 **`-viabtc-map-worker`** 自动做安全规范化映射；
   - 如连接 **F2Pool `SC` (Siacoin)** 提示用户名错误，请确认已改用 76 位纯钱包地址直挖。
3. **仅跨池抽水时出现「抽水拒绝」**：
   - 优先确认抽水池钱包/子账户已在目标抽水矿池正确注册生效；
   - 极少数冷门或魔改固件不响应 `mining.set_extranonce` 且无法走 Coinbase 前缀拼接：LinkProxy 在跨池连续拒绝 2 次后会自动触发 `[Auto-Compat]` 降级至同池保护算力；您也可以直接将端口抽水模式设为 **「同池平滑抽水」**，或在 `AdvanceParams` 中填入 **`-special=1`** 强制启用原生握手票据模式。

---

## 单公网 IP 连 ViaBTC 防封机制与上限说明

### 1. LinkProxy v2.5.0 已内置解决的触发源（默认全量生效）
单公网出口 IP 汇聚矿机连 ViaBTC 触发阻断/封禁（典型表现：TCP 建连后 `<2.5s` 收到 0 字节 `FIN/RST`），历史上主要由重连风暴、切抽短建连与协议异常引发。v2.5.0 已默认内置全套防护：
- **厂商级双层出站拨号整形与即时 FIN 熔断 (`OutboundGovernor`)**：将同一厂商（如 ViaBTC 全域）聚合限速为默认 `25 连接/秒`（突发 `35`）；连续 5 次 0 字节即时 FIN 自动触发指数退避熔断（`5s → 10s → 20s → 40s → 60s`），冷却结束仅放行 1 个半开探针，且**冷却期绝不切向同厂商备用域名**；
- **常驻预热抽水槽位池 (`FeeSlotPool`)**：抽水复用常驻预热 TCP 连接，彻底消除每 30 秒建连/断连的风控特征；
- **协议亲和缓存 + 只读保活 + 畸形帧本地拦截**：上游 `AUTO` 自动记忆明文/SSL 亲和性；ViaBTC 保活改用只读 `mining.get_transactions` 不再发 `suggest_difficulty`；本地拦截会导致 ViaBTC 踢线的超长非零 `extranonce2` 与越界 `version_bits`，并自动将 `version-rolling` 置于 `mining.configure` 首位；
- **0 份额备池自动休眠**：避免矿机 Pool 2/3 空占三倍 TCP 连接配额。

### 2. 运维建议与物理单 IP 上限边界
- **备用矿池务必选异厂商**：主池用 ViaBTC 时，备用矿池请配 F2Pool / AntPool / 币印等其他厂商矿池；
- **频繁断电恢复的矿场可适当下调速率**：在 **「设置 → 基础设置」** 将 `OutboundRatePerSec` 从 `25/s` 调低至 `10 ~ 15/s` 更温和；
- **物理并发上限说明**：因 LinkProxy 严格执行 `1:1` 独立 Stratum 会话（1 台在线矿机 = 1 条上游 TCP 连接），如果**单台服务器单一公网 IP 直连 ViaBTC 主池的同时在线矿机总数超过矿池单 IP 硬连接上限（通常数百台量级）**，超出部分仍可能被矿池边缘防火墙限流。此类超大单池规模建议采用**多出口 IP** 或 **多节点 + 多机群控**分散挂载。

---

## 忘记密码、丢失 TOTP 或被白名单锁死应急恢复

LinkProxy 的管理员密码与二级密码均以 `bcrypt` 哈希保存在 `data/proxy.db` 中，支持**零数据丢失**的命令行一键急救恢复。

### Linux 环境

**方式一：交互式终端菜单（最简单）**
```bash
linkproxy
# 输入 9：可重置管理员密码、修改面板端口或一键关闭 Web IP 白名单
```

**方式二：全功能命令行一次性急救参数（按需只传您需要的参数即可）**
```bash
# 1. 先停止服务
sudo systemctl stop linkproxy

# 2. 按需执行一次性数据库修复（执行完即自动退出）
sudo /root/linkproxy/linkproxy-linux-amd64 -workdir /root/linkproxy \
  -reset-password "您的新强密码" \
  -reset-second-password \
  -reset-totp \
  -disable-whitelist \
  -spec_url "-" \
  -web-ui on

# 3. 重新启动服务
sudo systemctl start linkproxy
```

各参数说明：
- `-reset-password "<新密码>"`：重置管理员登录密码（可搭配 `-reset-account "<新账号>"` 同时改账号）；
- `-reset-second-password`：清除二级操作密码；
- `-reset-totp`：关闭 TOTP 双因素认证；
- `-disable-whitelist`：一次性关闭 Web IP 白名单（推荐！切勿将 `-close-whitelist` 长期留在 systemd 启动参数中）；
- `-spec_url "-"`：清除自定义安全路径前缀；
- `-web-ui on`（或 `local` / `off` / `status`）：恢复或切换 Web 控制台访问模式。

### Windows 环境
先停止正在运行的 LinkProxy 进程或后台服务，在程序目录打开 PowerShell 执行对应参数后再重新启动：
```powershell
.\linkproxy-windows-amd64.exe -reset-password "您的新强密码" -reset-second-password -reset-totp -disable-whitelist
```

---

## 在线热升级与整机迁移备份

**重要说明**：所有端口配置、抽水规则、安全设置与历史统计均保存在独立的 `data/proxy.db` 中，升级绝不会丢失配置。

- **方式一：Web 控制台一键热升级**：顶部状态条出现绿色 `● 有新版` 徽标时，直接点击即可自动完成下载、SHA-256 校验与平滑重启；
- **方式二：Linux 终端升级**：执行 `linkproxy` 选择菜单 **`[2]`**（若国内下载较慢，可先选菜单 **`[12]`** 切换国内加速线路或自定义镜像源）；
- **方式三：Windows 升级**：下载最新 `linkproxy-windows-amd64.zip` 解压覆盖旧版 `.exe` 后重启服务即可；
- **整机迁移备份**：在 **「设置 → 克隆备份」** 导出 `LinkProxy_Backup.json` 到新服务器导入，或停服后直接迁移 `data/proxy.db`。
