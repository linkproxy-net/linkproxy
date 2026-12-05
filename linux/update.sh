#!/usr/bin/env bash
# ==============================================================================
# LinkProxy Linux 独立更新与平滑升级脚本
# ==============================================================================

set -euo pipefail

WORK_DIR="/root/linkproxy"
SERVICE_NAME="linkproxy"
BINARY_NAME="linkproxy-linux-amd64"
GITHUB_REPO="linkproxy-net/linkproxy"

echo "======================================================"
echo "   LinkProxy 独立检查与一键升级"
echo "======================================================"

if [ "$(id -u)" -ne 0 ]; then
    echo "[错误] 请使用 root 权限执行此脚本。"
    exit 1
fi

ARCH=$(uname -m 2>/dev/null || echo "unknown")
if [ "$ARCH" != "x86_64" ] && [ "$ARCH" != "amd64" ]; then
    echo "[错误] 当前发行包仅支持 Linux x86_64/amd64 架构 (检测到: $ARCH)。"
    exit 1
fi

if [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ]; then
    CUSTOM_WD=$(grep -oP 'WorkingDirectory=\K.*' "/etc/systemd/system/${SERVICE_NAME}.service" 2>/dev/null | tr -d '\r' || true)
    [ -n "$CUSTOM_WD" ] && [ -d "$CUSTOM_WD" ] && WORK_DIR="$CUSTOM_WD"
fi

get_latest_release_tag() {
    curl -sI --connect-timeout 3 --max-time 5 "https://github.com/${GITHUB_REPO}/releases/latest" 2>/dev/null | grep -i '^location:' | sed 's/.*tag\///' | tr -d '\r\n' | cut -d'?' -f1
}

LATEST_TAG=$(get_latest_release_tag)
if [ -z "$LATEST_TAG" ]; then
    echo "[错误] 无法获取 GitHub 最新版本号，请检查网络。"
    exit 1
fi

echo "发现最新版本: $LATEST_TAG"
DOWNLOAD_URL="https://github.com/${GITHUB_REPO}/releases/download/${LATEST_TAG}/linkproxy-linux-amd64.tar.gz"
SUMS_URL="https://github.com/${GITHUB_REPO}/releases/download/${LATEST_TAG}/SHA256SUMS"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

echo "正在下载最新发布包..."
curl -fL -# -o "$TMP_DIR/linkproxy-linux-amd64.tar.gz" "$DOWNLOAD_URL"

if curl -fsSL --connect-timeout 3 --max-time 5 -o "$TMP_DIR/SHA256SUMS" "$SUMS_URL" 2>/dev/null; then
    EXPECTED_SHA=$(awk '$2 == "linkproxy-linux-amd64.tar.gz" || $2 == "*linkproxy-linux-amd64.tar.gz" { print tolower($1); exit }' "$TMP_DIR/SHA256SUMS")
    if [ -n "$EXPECTED_SHA" ] && command -v sha256sum >/dev/null 2>&1; then
        ACTUAL_SHA=$(sha256sum "$TMP_DIR/linkproxy-linux-amd64.tar.gz" | awk '{print tolower($1)}')
        if [ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]; then
            echo "[错误] SHA-256 完整性校验失败 (expected $EXPECTED_SHA, got $ACTUAL_SHA)！"
            exit 1
        fi
        echo "SHA-256 校验通过: $ACTUAL_SHA"
    fi
fi

echo "正在解压校验..."
tar --no-same-owner -zxvf "$TMP_DIR/linkproxy-linux-amd64.tar.gz" -C "$TMP_DIR"

if [ ! -f "$TMP_DIR/$BINARY_NAME" ]; then
    echo "[错误] 解压后未找到可执行文件 $BINARY_NAME"
    exit 1
fi

chmod 0755 "$TMP_DIR/$BINARY_NAME"
if ! "$TMP_DIR/$BINARY_NAME" -v >/dev/null 2>&1; then
    echo "[错误] 新版本可执行文件自检 (-v) 失败，已终止替换。"
    exit 1
fi

echo "备份当前版本与数据库..."
mkdir -p "$WORK_DIR/backup"
chmod 0700 "$WORK_DIR/backup"
BACKUP_TAG=$(date +%Y%m%d_%H%M%S)
[ -f "$WORK_DIR/$BINARY_NAME" ] && cp -af "$WORK_DIR/$BINARY_NAME" "$WORK_DIR/backup/${BINARY_NAME}.${BACKUP_TAG}"
if [ -f "$WORK_DIR/data/proxy.db" ]; then
    cp -af "$WORK_DIR/data/proxy.db" "$WORK_DIR/backup/proxy.db.${BACKUP_TAG}"
    chmod 0600 "$WORK_DIR/backup/proxy.db.${BACKUP_TAG}"
fi

echo "停止现有服务..."
systemctl stop "$SERVICE_NAME" 2>/dev/null || true

echo "替换最新二进制文件..."
[ -f "$WORK_DIR/$BINARY_NAME" ] && cp -af "$WORK_DIR/$BINARY_NAME" "$WORK_DIR/${BINARY_NAME}.old"
cp -f "$TMP_DIR/$BINARY_NAME" "$WORK_DIR/$BINARY_NAME"
chmod 0755 "$WORK_DIR/$BINARY_NAME"

echo "重新启动服务..."
systemctl start "$SERVICE_NAME"
sleep 2

if systemctl is-active --quiet "$SERVICE_NAME"; then
    echo "升级成功！当前版本已更新为: $LATEST_TAG"
    echo "服务状态: $(systemctl is-active "$SERVICE_NAME")"
else
    echo "[警告] 服务启动异常，正在自动回滚..."
    if [ -f "$WORK_DIR/backup/${BINARY_NAME}.${BACKUP_TAG}" ]; then
        cp -af "$WORK_DIR/backup/${BINARY_NAME}.${BACKUP_TAG}" "$WORK_DIR/$BINARY_NAME"
        chmod 0755 "$WORK_DIR/$BINARY_NAME"
    fi
    systemctl start "$SERVICE_NAME"
    echo "已回滚至先前版本。"
    exit 1
fi
