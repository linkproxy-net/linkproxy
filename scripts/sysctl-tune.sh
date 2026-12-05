#!/usr/bin/env bash
# ==============================================================================
# LinkProxy 万台矿机高并发 Linux 内核与网络栈调优脚本
# 适用系统: Ubuntu 18.04+, Debian 10+, CentOS 7/8/9, Rocky Linux, AlmaLinux
# ==============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PLAIN='\033[0m'

echo -e "${BLUE}======================================================${PLAIN}"
echo -e "${BLUE}   LinkProxy 万台高并发 Linux 内核网络栈一键调优   ${PLAIN}"
echo -e "${BLUE}======================================================${PLAIN}"

if [ "$(id -u)" -ne 0 ]; then
    echo -e "${RED}[错误] 必须使用 root 权限运行此脚本 (例如: sudo bash $0)${PLAIN}"
    exit 1
fi

SYSCTL_CONF="/etc/sysctl.conf"
LIMITS_CONF="/etc/security/limits.conf"
BACKUP_DATE=$(date +%Y%m%d_%H%M%S)

echo -e "${YELLOW}[1/4] 备份当前系统配置...${PLAIN}"
[ -f "$SYSCTL_CONF" ] && cp "$SYSCTL_CONF" "${SYSCTL_CONF}.bak.${BACKUP_DATE}"
[ -f "$LIMITS_CONF" ] && cp "$LIMITS_CONF" "${LIMITS_CONF}.bak.${BACKUP_DATE}"

echo -e "${YELLOW}[2/4] 配置最大文件句柄 (1048576)...${PLAIN}"
if [ -f "$LIMITS_CONF" ]; then
    sed -i '/# ==== LinkProxy High Concurrency Limits ====/,/# ==== End LinkProxy High Concurrency Limits ====/d' "$LIMITS_CONF" 2>/dev/null || true
fi
cat << 'EOF' >> "$LIMITS_CONF"

# ==== LinkProxy High Concurrency Limits ====
* soft nofile 1048576
* hard nofile 1048576
* soft nproc 524288
* hard nproc 524288
root soft nofile 1048576
root hard nofile 1048576
root soft nproc 524288
root hard nproc 524288
# ==== End LinkProxy High Concurrency Limits ====
EOF

echo -e "${YELLOW}[3/4] 写入 TCP 高并发与低延迟内核参数...${PLAIN}"
if [ -f "$SYSCTL_CONF" ]; then
    sed -i '/# ==== LinkProxy Sysctl Tuning ====/,/# ==== End LinkProxy Sysctl Tuning ====/d' "$SYSCTL_CONF" 2>/dev/null || true
fi
cat << 'EOF' >> "$SYSCTL_CONF"

# ==== LinkProxy Sysctl Tuning ====
fs.file-max = 2097152
net.core.somaxconn = 65535
net.ipv4.tcp_max_syn_backlog = 65535
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 15
net.ipv4.ip_local_port_range = 32768 65535
net.ipv4.tcp_keepalive_time = 300
net.ipv4.tcp_keepalive_intvl = 15
net.ipv4.tcp_keepalive_probes = 5
net.core.rmem_default = 262144
net.core.wmem_default = 262144
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_rmem = 4096 87380 16777216
net.ipv4.tcp_wmem = 4096 65536 16777216
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
# ==== End LinkProxy Sysctl Tuning ====
EOF

# 仅当内核已加载 nf_conntrack 模块时动态调整连接跟踪上限，避免未加载模块时报 sysctl 错误
if [ -f /proc/sys/net/netfilter/nf_conntrack_max ]; then
    sysctl -w net.netfilter.nf_conntrack_max=1048576 >/dev/null 2>&1 || true
fi

echo -e "${YELLOW}[4/4] 重新加载内核参数...${PLAIN}"
sysctl -p >/dev/null 2>&1 || true

echo -e "\n${GREEN}======================================================${PLAIN}"
echo -e "${GREEN}   内核优化完成！当前系统已全面就绪万台高并发。   ${PLAIN}"
echo -e "${GREEN}======================================================${PLAIN}"
echo -e "当前文件描述符限制: $(ulimit -n) (重新登录终端后生效为 1048576)"
echo -e "当前拥塞控制算法:   $(sysctl -n net.ipv4.tcp_congestion_control 2>/dev/null || echo '未支持BBR')"
echo ""
